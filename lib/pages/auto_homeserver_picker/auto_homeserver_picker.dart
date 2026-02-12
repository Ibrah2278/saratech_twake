import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/pages/auto_homeserver_picker/auto_homeserver_picker_state.dart';
import 'package:fluffychat/pages/auto_homeserver_picker/auto_homeserver_picker_view.dart';
import 'package:fluffychat/presentation/mixins/connect_page_mixin.dart';
import 'package:fluffychat/presentation/mixins/init_config_mixin.dart';
import 'package:fluffychat/utils/dialog/twake_dialog.dart';
import 'package:fluffychat/utils/exception/homeserver_exception.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:fluffychat/generated/l10n/app_localizations.dart';

class AutoHomeserverPicker extends StatefulWidget {
  final bool? loggedOut;

  const AutoHomeserverPicker({
    super.key,
    this.loggedOut,
  });

  @override
  State<AutoHomeserverPicker> createState() => AutoHomeserverPickerController();
}

class AutoHomeserverPickerController extends State<AutoHomeserverPicker>
    with ConnectPageMixin, InitConfigMixin {
  static const Duration autoHomeserverPickerTimeout = Duration(seconds: 30);

  final autoHomeserverPickerUIState = ValueNotifier<AutoHomeServerPickerState>(
    AutoHomeServerPickerInitialState(),
  );

  MatrixState get matrix => Matrix.of(context);

  /// Procédure de connexion automatique au serveur privé
  void _autoConnectHomeserver() async {
    try {
      final loginClient = matrix.getLoginClient();
      
      // ✅ ÉTAPE 1 : Forcer l'URL de ton serveur immédiatement
      final serverUri = Uri.parse(AppConfig.homeserver);
      loginClient.homeserver = serverUri;

      // ✅ ÉTAPE 2 : Vérification du serveur (Homeserver Discovery)
      matrix.loginHomeserverSummary = await loginClient
          .checkHomeserver(serverUri)
          .timeout(
        autoHomeserverPickerTimeout,
        onTimeout: () => throw CheckHomeserverTimeoutException(),
      );

      final flows = matrix.loginHomeserverSummary!.loginFlows;
      final ssoSupported = flows.any((flow) => flow.type == 'm.login.sso');

      // ✅ ÉTAPE 3 : Vérification du support de l'inscription
      try {
        await loginClient.register().timeout(
          const Duration(seconds: 5),
          onTimeout: () => throw Exception(),
        );
        matrix.loginRegistrationSupported = true;
      } on MatrixException catch (e) {
        matrix.loginRegistrationSupported = e.requireAdditionalAuthentication;
      } catch (_) {
        matrix.loginRegistrationSupported = false;
      }

      // ✅ ÉTAPE 4 : LOGIQUE DE REDIRECTION (FIX NULL SAFETY)
      // On compare explicitement à true pour transformer le bool? en bool
      final bool registrationIsActive = matrix.loginRegistrationSupported == true;

      if (!ssoSupported && !registrationIsActive) {
        // Serveur privé classique : seulement login / mot de passe
        if (mounted) context.push('/login');
        return;
      }

      if (ssoSupported) {
        // Si ton serveur propose du SSO (ex: Keycloak), on récupère les détails
        final rawLoginTypes = await loginClient.request(
          RequestType.GET,
          '/client/r0/login',
        ).timeout(autoHomeserverPickerTimeout);

        final providers = identityProviders(rawLoginTypes: rawLoginTypes);
        
        if (supportsSso(context) && providers?.length == 1) {
          ssoLoginAction(context: context, id: providers!.single.id!);
          return;
        }
      }

      // Par défaut (si plusieurs choix possibles), redirection vers la page Connect
      if (mounted) context.push('/connect');

    } catch (e) {
      Logs().e("AutoHomeserverPicker Error: $e");
      autoHomeserverPickerUIState.value = AutoHomeServerPickerFailureState();
    }
  }

  void retryCheckHomeserver() {
    autoHomeserverPickerUIState.value = AutoHomeServerPickerLoadingState();
    _autoConnectHomeserver();
  }

  /// Initialisation de l'écran au démarrage
  Future<void> _setupAutoHomeserverPicker() async {
    autoHomeserverPickerUIState.value = AutoHomeServerPickerLoadingState();
    
    if (widget.loggedOut == null) {
      // Attente de l'initialisation de la config globale (AppConfig)
      final isConfigured = await AppConfig.initConfigCompleter.future;
      if (!isConfigured && !AppConfig.hasReachedMaxRetries) {
          return _setupAutoHomeserverPicker();
      }

      // Gestion d'un éventuel Login par Token (Deep Links)
      final loginToken = getQueryParameter('loginToken');
      if (loginToken != null && loginToken.isNotEmpty) {
        _handleTokenLogin(loginToken);
        return;
      }

      // Lancement de la connexion automatique
      _autoConnectHomeserver();
    } else {
      if (widget.loggedOut == true) {
        autoHomeserverPickerUIState.value = AutoHomeServerPickerInitialState();
      }
    }
  }

  /// Gestion du login via Token (ex: invitation mail)
  void _handleTokenLogin(String token) async {
    try {
      final loginClient = matrix.getLoginClient();
      loginClient.homeserver = Uri.parse(AppConfig.homeserver);

      matrix.loginType = LoginType.mLoginToken;
      matrix.loginHomeserverSummary = await loginClient.checkHomeserver(loginClient.homeserver!);
      
      final result = await TwakeDialog.showFutureLoadingDialogFullScreen(
        future: () => loginClient.login(
          LoginType.mLoginToken,
          token: token,
          initialDeviceDisplayName: PlatformInfos.clientName,
        ),
      );

      if (result.error != null) {
        autoHomeserverPickerUIState.value = AutoHomeServerPickerFailureState(
          error: L10n.of(context)!.invalidLoginToken,
        );
        resetLocationPathWithLoginToken(route: 'home');
      } else {
        resetLocationPathWithLoginToken();
      }
    } catch (e) {
      autoHomeserverPickerUIState.value = AutoHomeServerPickerFailureState();
    }
  }

  @override
  void initState() {
    super.initState();
    _setupAutoHomeserverPicker();
  }

  @override
  void dispose() {
    autoHomeserverPickerUIState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AutoHomeserverPickerView(
      controller: this,
    );
  }
}