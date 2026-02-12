import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:matrix/matrix.dart';

// Imports Fakarey / FluffyChat
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/utils/custom_http_client.dart';
import 'package:fluffychat/utils/custom_image_resizer.dart';
import 'package:fluffychat/utils/matrix_sdk_extensions/flutter_hive_collections_database.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:flutter_vodozemac/flutter_vodozemac.dart' as vod;

import 'famedlysdk_store.dart';

class ClientManager {
  ClientManager._();

  static const String clientNamespace = 'im.fakarey.store.clients';
  // On utilise l'IP configurée dans AppConfig
  static String get defaultHomeserver => AppConfig.defaultHomeserver;

  static final List<Client> _clients = [];

  static NativeImplementations get nativeImplementations => kIsWeb
      ? const NativeImplementationsDummy()
      : NativeImplementationsIsolate(
          compute,
          vodozemacInit: () => vod.init(),
        );

  static Client get client {
    if (_clients.isEmpty) {
      throw Exception('Fakarey ClientManager non initialisé');
    }
    return _clients.first;
  }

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
      Logs().w('Store Fakarey corrompu', e, s);
      await Store().deleteItem(clientNamespace);
    }

    if (clientNames.isEmpty) {
      clientNames.add("Fakarey_User");
      await Store().setItem(clientNamespace, jsonEncode(clientNames.toList()));
    }

    for (var name in clientNames) {
      _clients.add(createClient(name));
    }

    if (initialize) {
      await Future.wait(
        _clients.map((client) async {
          try {
            // Injection systématique du homeserver avant l'init
            client.homeserver = Uri.parse(defaultHomeserver);
            
            await client.init(
              waitForFirstSync: false,
              waitUntilLoadCompletedLoaded: false,
            );
          } catch (e, s) {
            Logs().e('Échec init Fakarey client ${client.clientName}', e, s);
          }
        }),
      );
    }

    return _clients;
  }

  static Client createClient(String clientName) {
    // Utilisation du client HTTP custom qui intercepte les URLs relatives
    final dynamic dioInstance = CustomHttpClient.createHTTPClient();

    if (dioInstance is Dio) {
      _configureDioInstance(dioInstance);
    }

    final client = Client(
      clientName,
      httpClient: dioInstance, 
      databaseBuilder: FlutterHiveCollectionsDatabase.databaseBuilder,
      nativeImplementations: nativeImplementations,
      logLevel: kReleaseMode ? Level.warning : Level.verbose,
      customImageResizer: PlatformInfos.isMobile ? customImageResizer : null,
      supportedLoginTypes: {
        AuthenticationTypes.password,
      },
    );

    // Initialisation forcée sur ton serveur
    client.homeserver = Uri.parse(defaultHomeserver);

    return client;
  }

  static void _configureDioInstance(Dio dio) {
    dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..sendTimeout = const Duration(seconds: 30)
      ..headers = {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestHeader: true,
        error: true,
        responseBody: false,
      ));
    }
  }

  static Future<void> addClientNameToStore(String clientName) async {
    final raw = await Store().getItem(clientNamespace);
    final list = raw != null ? (jsonDecode(raw) as List).cast<String>() : <String>[];
    if (!list.contains(clientName)) {
      list.add(clientName);
      await Store().setItem(clientNamespace, jsonEncode(list));
    }
  }

  static Future<void> dispose() async {
    for (var c in _clients) {
      await c.dispose();
    }
    _clients.clear();
  }

  static Future<void> removeClientNameFromStore(String clientName) async {}
}