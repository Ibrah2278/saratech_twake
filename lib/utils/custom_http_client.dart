import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/config/isrg_x1.dart';

class CustomHttpClient {
  // Centralisation de l'URL via AppConfig pour Fakarey
  static String get baseUrl => AppConfig.defaultHomeserver;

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
        // Certificat déjà présent
      } else {
        rethrow;
      }
    }

    final client = HttpClient(context: context);
    client.connectionTimeout = const Duration(seconds: 30);
    
    // Nécessaire pour tester en HTTP local sans erreurs de certificat
    client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
    
    return client;
  }

  /// Crée le client HTTP avec l'intercepteur de Host pour Fakarey
  static http.Client createHTTPClient() {
    final innerClient = customHttpClient(ISRG_X1);
    return _HostInterceptorClient(IOClient(innerClient));
  }
}

/// Intercepteur : Transforme les URLs relatives en URLs absolues Fakarey
class _HostInterceptorClient extends http.BaseClient {
  final http.Client _inner;
  _HostInterceptorClient(this._inner);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    // Si l'URL n.a pas de domaine (ex: /_matrix/media/v3/upload)
    if (!request.url.hasAuthority) {
      final newUri = Uri.parse(
        '${CustomHttpClient.baseUrl}${request.url.path}${request.url.hasQuery ? '?' + request.url.query : ''}'
      );
      
      // On reconstruit la requête avec le bon Host Fakarey
      if (request is http.Request) {
        final newRequest = http.Request(request.method, newUri)
          ..headers.addAll(request.headers)
          ..bodyBytes = request.bodyBytes
          ..followRedirects = request.followRedirects
          ..maxRedirects = request.maxRedirects
          ..persistentConnection = request.persistentConnection;
        return _inner.send(newRequest);
      }
      
      // Pour les requêtes de type StreamedRequest (Upload de gros fichiers/vidéos)
      final newStreamedRequest = http.StreamedRequest(request.method, newUri)
        ..headers.addAll(request.headers)
        ..contentLength = request.contentLength
        ..followRedirects = request.followRedirects
        ..maxRedirects = request.maxRedirects
        ..persistentConnection = request.persistentConnection;
        
      // On ne peut pas facilement copier le stream, donc on tente l'envoi direct si possible
      return _inner.send(request); 
    }
    
    return _inner.send(request);
  }
}