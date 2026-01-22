import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import 'package:fluffychat/config/isrg_x1.dart';

class CustomHttpClient {
  // L'URL de ton serveur pour éviter les erreurs "No host specified"
  static const String baseUrl = 'http://192.168.13.202';

  static HttpClient customHttpClient(String? cert) {
    final context = SecurityContext.defaultContext;

    try {
      if (cert != null) {
        final bytes = utf8.encode(cert);
        context.setTrustedCertificatesBytes(bytes);
      }
    } on TlsException catch (e) {
      if (e.osError != null &&
          e.osError!.message.contains('CERT_ALREADY_IN_HASH_TABLE')) {
        // Certificat déjà présent, on ignore
      } else {
        rethrow;
      }
    }

    final client = HttpClient(context: context);
    
    // Augmentation du timeout pour éviter les coupures pendant le sync
    client.connectionTimeout = const Duration(seconds: 30);
    
    return client;
  }

  /// Crée un client HTTP qui intercepte les requêtes sans Host
  static http.Client createHTTPClient() {
    final innerClient = customHttpClient(ISRG_X1);
    return _HostInterceptorClient(IOClient(innerClient));
  }
}

/// Cette classe intercepte les requêtes. Si une URL commence par "/", 
/// elle ajoute automatiquement le domaine du serveur.
class _HostInterceptorClient extends http.BaseClient {
  final http.Client _inner;
  _HostInterceptorClient(this._inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // Si l'URL n'a pas de host ou commence par un chemin relatif
    if (!request.url.hasAuthority) {
      final newUri = Uri.parse('${CustomHttpClient.baseUrl}${request.url.path}${request.url.hasQuery ? '?' + request.url.query : ''}');
      
      // On recrée une requête avec la nouvelle URI
      if (request is http.Request) {
        final newRequest = http.Request(request.method, newUri)
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes
          ..followRedirects = request.followRedirects
          ..maxRedirects = request.maxRedirects
          ..persistentConnection = request.persistentConnection;
        return _inner.send(newRequest);
      }
      // Pour les requêtes Multipart, etc.
      return _inner.send(request); 
    }
    
    return _inner.send(request);
  }
}