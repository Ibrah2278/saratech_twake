import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:matrix/matrix.dart';

// Imports FluffyChat / Twake
import 'package:fluffychat/utils/custom_http_client.dart';
import 'package:fluffychat/utils/custom_image_resizer.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/flutter_hive_collections_database.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:flutter_vodozemac/flutter_vodozemac.dart' as vod;

import 'famedlysdk_store.dart';

class ClientManager {
  ClientManager._();

  static const String clientNamespace = 'im.fluffychat.store.clients';
  static const String defaultHomeserver = 'http://192.168.13.202';

  static final List<Client> _clients = [];

  /// Getter public requis pour la génération de miniatures (Settings)
  static NativeImplementations get nativeImplementations => kIsWeb
      ? const NativeImplementationsDummy()
      : NativeImplementationsIsolate(
          compute,
          vodozemacInit: () => vod.init(),
        );

  /// Accès au client actif
  static Client get client {
    if (_clients.isEmpty) {
      throw Exception('ClientManager non initialisé');
    }
    return _clients.first;
  }

  /// Initialisation des sessions au démarrage
  static Future<List<Client>> getClients({bool initialize = true}) async {
    if (_clients.isNotEmpty) return _clients;

    final clientNames = <String>{};
    try {
      final rawClientNames = await Store().getItem(clientNamespace);
      if (rawClientNames != null) {
        final clientNamesList = (jsonDecode(rawClientNames) as List).cast<String>();
        clientNames.addAll(clientNamesList);
      }
    } catch (e, s) {
      Logs().w('Store clients corrompu', e, s);
      await Store().deleteItem(clientNamespace);
    }

    if (clientNames.isEmpty) {
      clientNames.add(PlatformInfos.clientName);
      await Store().setItem(clientNamespace, jsonEncode(clientNames.toList()));
    }

    for (var name in clientNames) {
      _clients.add(createClient(name));
    }

    if (initialize) {
      await Future.wait(
        _clients.map((client) async {
          try {
            // ✅ RÈGLE D'OR : Toujours définir le homeserver AVANT init()
            if (!client.isLogged()) {
              client.homeserver = Uri.parse(defaultHomeserver);
            }
            await client.init(
              waitForFirstSync: false,
              waitUntilLoadCompletedLoaded: false,
            );
          } catch (e, s) {
            Logs().e('Échec init client ${client.clientName}', e, s);
          }
        }),
      );
    }

    return _clients;
  }

  /// CRÉATION DU CLIENT (L'ORDRE EST SACRÉ)
  static Client createClient(String clientName) {
    // 1. On récupère l'instance HTTP (Dio)
    final dynamic dioInstance = CustomHttpClient.createHTTPClient();

    // 2. Configuration Dio SIMPLE (Pas de baseUrl, pas d'interceptor d'URL)
    if (dioInstance is Dio) {
      _configureDioInstance(dioInstance);
    }

    // 3. Instanciation du client Matrix
    final client = Client(
      clientName,
      httpClient: dioInstance, 
      databaseBuilder: FlutterHiveCollectionsDatabase.databaseBuilder,
      nativeImplementations: nativeImplementations,
      logLevel: kReleaseMode ? Level.warning : Level.verbose,
      customImageResizer: PlatformInfos.isMobile ? customImageResizer : null,
      supportedLoginTypes: {
        AuthenticationTypes.password,
        if (PlatformInfos.isMobile || PlatformInfos.isWeb || PlatformInfos.isMacOS)
          AuthenticationTypes.sso,
      },
    );

    // 4. ✅ FIX CRUCIAL : Définition du homeserver complet ici
    // Cela permet au SDK de construire ses URI Twake avec le host déjà inclus
    client.homeserver = Uri.parse(defaultHomeserver);

    return client;
  }

  /// Configuration technique standard de Dio
  static void _configureDioInstance(Dio dio) {
    dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30)
      ..headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

    // On garde uniquement le log pour débugger si besoin
    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestHeader: true,
        error: true,
      ));
    }
  }

  // --- Méthodes Store ---

  static Future<void> addClientNameToStore(String clientName) async {
    final raw = await Store().getItem(clientNamespace);
    final list = raw != null ? (jsonDecode(raw) as List).cast<String>() : <String>[];
    if (!list.contains(clientName)) {
      list.add(clientName);
      await Store().setItem(clientNamespace, jsonEncode(list));
    }
  }

  static Future<void> removeClientNameFromStore(String clientName) async {
    final raw = await Store().getItem(clientNamespace);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<String>();
      list.remove(clientName);
      await Store().setItem(clientNamespace, jsonEncode(list));
    }
  }

  static Future<void> dispose() async {
    for (var c in _clients) {
      await c.dispose();
    }
    _clients.clear();
  }
}