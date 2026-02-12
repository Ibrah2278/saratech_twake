import 'dart:async';
import 'dart:io';

import 'package:fluffychat/config/app_constants.dart';
import 'package:fluffychat/config/config_saas/config_saas.dart';
import 'package:fluffychat/di/global/get_it_initializer.dart';
import 'package:fluffychat/utils/responsive/responsive_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:matrix/matrix.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

abstract class AppConfig {
  static ResponsiveUtils responsive = getIt.get<ResponsiveUtils>();

  static Completer<bool> initConfigCompleter = Completer<bool>();

  static int retryCompleterCount = 0;

  static bool get hasReachedMaxRetries => retryCompleterCount == 3;

  // --- NOM DE L'APPLICATION ---
  static String _applicationName = 'Fakarey'; 

  static String get applicationName => _applicationName;
  static String? _applicationWelcomeMessage = 'Bienvenue sur votre espace sécurisé';

  static String? get applicationWelcomeMessage => _applicationWelcomeMessage;
  static const bool useTwakeLogin = false;
  
  // --- CONFIGURATION SERVEUR ---
  static String _defaultHomeserver = 'http://174.138.180.10';

  static String get defaultHomeserver => _defaultHomeserver;
  static double bubbleSizeFactor = 1;
  static double fontSizeFactor = 1;

  static const double messagePadding = 16.0;

  static const double defaultMaxWidthReactionsView = 400;

  static const double defaultMaxHeightReactionsView = 400;

  static String sampleValue = 'http://174.138.180.10';

  static String registrationUrl = sampleValue;

  static String twakeWorkplaceHomeserver = sampleValue;

  static String homeserver = sampleValue;

  static String appParameter = 'pro_chat';

  static String? platform;

  // --- URLS GÉNÉRIQUES (Nettoyées de Twake) ---
  static String _appPolicy = 'http://174.138.180.10/policy';

  static String appTermsOfUse = 'http://174.138.180.10/terms';

  static String qrCodeDownloadUrl = 'http://174.138.180.10/download';

  static String twakeChatAppleStore = '';

  static String twakeChatGooglePlay = '';

  static double toolbarHeight(BuildContext context) =>
      responsive.isMobile(context) ? 48 : 56;
      
  // --- THÈME COULEURS (BLEU ET BLANC) ---
  static const Color chatColor = primaryColor;
  static Color colorSchemeSeed = primaryColor;
  static const double messageFontSize = 17.0;
  static const bool allowOtherHomeservers = true;
  static const bool enableRegistration = true;
  
  // Code couleur Bleu Entreprise
  static const Color primaryColor = Color(0xFF0052CC); 
  static const Color primaryColorLight = Color(0xFFE6F0FF);
  static const Color secondaryColor = Colors.white;

  static const List<String> emojisDefault = [
    '🤝',
    '👍',
    '✅',
    '😂',
    '😮',
    '😊',
  ];

  static String get privacyUrl => _appPolicy;
  static const String enablePushTutorial =
      'https://gitlab.com/famedly/fluffychat/-/wikis/Push-Notifications-without-Google-Services';
  static const String encryptionTutorial =
      'https://gitlab.com/famedly/fluffychat/-/wikis/How-to-use-end-to-end-encryption-in-FluffyChat';
      
  static const String appOpenUrlScheme = 'pro.chat';
  static String _webBaseUrl = 'http://174.138.180.10/web';

  static String get webBaseUrl => _webBaseUrl;
  static const String sourceCodeUrl = '';
  static String supportUrl = 'http://174.138.180.10/support';
  static String cozyExternalBridgeVersion = '0.16.1';
  static bool renderHtml = true;
  static bool hideRedactedEvents = false;
  static bool hideUnknownEvents = true;
  static bool hideUnimportantStateEvents = true;
  static bool showDirectChatsInSpaces = true;
  static bool separateChatTypes = false;
  static bool autoplayImages = true;
  
  // --- ACTIVATION DES APPELS ---
  static bool experimentalVoip = true; 
  
  static bool appGridDashboardAvailable = false;
  static bool enableRightAndLeftMessageAlignmentOnWeb = false;
  static const bool hideTypingUsernames = false;
  static const bool hideAllStateEvents = false;
  static const String inviteLinkPrefix = 'https://matrix.to/#/';
  static const String deepLinkPrefix = 'prochat://chat/';
  static const String httpAppLinkUniversalLinkPrefix =
      'http://${AppConstants.appLinkUniversalLinkDomain}/';
  static const String httpsAppLinkUniversalLinkPrefix =
      'https://${AppConstants.appLinkUniversalLinkDomain}/';
  static const String schemePrefix = 'matrix:';
  static const String pushNotificationsChannelId = 'pro_push';
  static const String pushNotificationsChannelName = 'Pro Chat Notifications';
  static const String pushNotificationsChannelDescription =
      'Notifications de messagerie professionnelle';
  static String pushNotificationsAppId = "com.entreprise.chat";

  static const String _pushNotificationsGatewayUrlEnv = String.fromEnvironment(
    'PUSH_NOTIFICATIONS_GATEWAY_URL',
    defaultValue: 'https://push.twake.app/_matrix/push/v1/notify',
  );

  static String pushNotificationsGatewayUrl = _pushNotificationsGatewayUrlEnv;
  static const String pushNotificationsPusherFormat = 'event_id_only';
  static const String emojiFontName = 'Noto Emoji';
  static const String emojiFontUrl =
      'https://github.com/googlefonts/noto-emoji/';
  static const double borderRadius = 20.0;
  static const double columnWidth = 360.0;
  static const int maxFetchContacts = 100000;
  static const int chatRoomSearchKeywordMin = 2;
  static const bool chatRoomSearchWordStrategy = false;
  static const String defaultImageBlurHash = 'LEHV6nWB2yk8pyo0adR*.7kCMdnj';
  static const String defaultVideoBlurHash = 'L5H2EC=PM+yV0g-mq.wG9c010J}I';
  static const int thumbnailQuality = 70;
  static const int blurHashSize = 32;
  static const int imageQuality = 50;
  static const String iOSKeychainSharingId = 'KUT463DS29.pro.ios.chat';
  static const String iOSKeychainSharingAccount = 'pro.ios.chat.sessions';
  static const int maxFilesSendPerDialog = 6;
  static const bool supportMultipleAccountsInTheSameHomeserver = false;
  static const imageCompressFormmat = CompressFormat.jpeg;
  static const videoThumbnailFormat = ImageFormat.JPEG;

  static const List<String> allowedExtensionsSupportedAvatar = [
    'png',
    'jpg',
    'jpeg',
    'jfif',
  ];

  static String? issueId;

  static int defaultMaxUploadAvtarSizeInBytes = 10000000;

  static bool devMode = false;

  static const int maxRecentReactionsSize = 12;

  static const String appGridConfigurationPath =
      "configurations/app_dashboard.json";

  static const String _platformEnv = String.fromEnvironment(
    'PLATFORM',
    defaultValue: 'local',
  );

  static const String _twakeWorkplaceHomeserverEnv = String.fromEnvironment(
    'TWAKE_WORKPLACE_HOMESERVER',
    defaultValue: 'http://174.138.180.10',
  );

  static const String _registrationUrlEnv = String.fromEnvironment(
    'REGISTRATION_URL',
    defaultValue: 'http://174.138.180.10',
  );

  static const String _homeserverEnv = String.fromEnvironment(
    'HOME_SERVER',
    defaultValue: 'http://174.138.180.10',
  );

    static void loadEnvironment() {
      twakeWorkplaceHomeserver = _twakeWorkplaceHomeserverEnv;
      registrationUrl = _registrationUrlEnv;
      platform = _platformEnv;
      homeserver = _homeserverEnv;
    }

  static bool get isSaasPlatForm => _platformEnv == 'saas';

  static void loadFromJson(Map<String, dynamic> json) {
    if (json['homeserver'] != null && json['homeserver'] is String) {
      if (json['homeserver'] != '') {
        homeserver = json['homeserver'];
      }
    }

    if (json['registration_url'] != null &&
        json['registration_url'] is String) {
      if (json['registration_url'] != '') {
        registrationUrl = json['registration_url'];
      }
    }

    if (json['twake_workplace_homeserver'] != null &&
        json['twake_workplace_homeserver'] is String) {
      if (json['twake_workplace_homeserver'] != '') {
        twakeWorkplaceHomeserver = json['twake_workplace_homeserver'];
      }
    }

    if (json['chat_color'] != null) {
      try {
        colorSchemeSeed = Color(json['chat_color']);
      } catch (e) {
        Logs().w(
          'Invalid color in config.json!',
          e,
        );
      }
    }
    if (json['application_name'] is String) {
      _applicationName = json['application_name'];
    }
    if (json['application_welcome_message'] is String) {
      _applicationWelcomeMessage = json['application_welcome_message'];
    }
    if (json['default_homeserver'] is String) {
      _defaultHomeserver = json['default_homeserver'];
    }
  }
}