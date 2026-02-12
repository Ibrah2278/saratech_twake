import 'dart:async';

import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/presentation/mixins/connect_page_mixin.dart';
import 'package:fluffychat/presentation/model/client_login_state_event.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/layouts/agruments/logged_in_body_args.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:flutter/material.dart';

class OnAuthRedirect extends StatefulWidget {
  const OnAuthRedirect({super.key});

  @override
  State<OnAuthRedirect> createState() => _OnAuthRedirectState();
}

class _OnAuthRedirectState extends State<OnAuthRedirect> with ConnectPageMixin {
  Client? _clientFirstLoggedIn;
  StreamSubscription? _clientLoginStateChangedSubscription;

  @override
  void initState() {
    super.initState();
    // Écoute les changements d'état de connexion pour rediriger dès que le login réussit
    _clientLoginStateChangedSubscription =
        Matrix.of(context).onClientLoginStateChanged.stream.listen(
              _listenClientLoginStateChanged,
            );

    // Tente de récupérer le token SSO/Login dans l'URL après le rendu du premier frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      tryLoggingUsingToken(context: context);
    });
  }

  @override
  void dispose() {
    _clientLoginStateChangedSubscription?.cancel();
    super.dispose();
  }

  void _listenClientLoginStateChanged(ClientLoginStateEvent event) {
    Logs().i(
      'OnAuthRedirect::_listenClientLoginStateChanged - ${event.multipleAccountLoginType}',
    );
    // Si c'est le premier compte qui vient de se connecter (cas classique du login)
    if (event.multipleAccountLoginType == MultipleAccountLoginType.firstLoggedIn) {
      _clientFirstLoggedIn = event.client;
      _handleLoginSuccess();
    }
  }

  void _handleLoginSuccess() {
    Logs().i('OnAuthRedirect::_handleLoginSuccess');
    if (_clientFirstLoggedIn != null) {
      // Redirection vers la liste des salons
      context.go(
        '/rooms',
        extra: LoggedInBodyArgs(
          newActiveClient: _clientFirstLoggedIn,
        ),
      );
    } else {
      context.go('/home');
    }
  }

  void _handleLoginError(Object? error) {
    Logs().e('OnAuthRedirect::_handleLoginError - $error');
    // En cas d'échec (token expiré, etc.), on renvoie vers l'accueil/login
    context.go('/home');
  }

  /// Tente de connecter l'utilisateur si un "loginToken" est présent dans l'URL (SSO)
  Future<void> tryLoggingUsingToken({
    required BuildContext context,
  }) async {
    try {
      // 1. On attend que la configuration soit prête
      final isConfigured = await AppConfig.initConfigCompleter.future;
      if (!isConfigured) {
        if (!AppConfig.hasReachedMaxRetries) {
          return tryLoggingUsingToken(context: context);
        } else {
          throw Exception('tryLoggingUsingToken(): Config not found');
        }
      }

      // 2. On récupère l'URL de ton serveur Fakarey
      final homeserver = AppConfig.homeserver;
      if (homeserver.isEmpty) {
        throw Exception('tryLoggingUsingToken(): Missing homeserver URL');
      }

      // 3. On extrait le token de l'URL (Query Parameter)
      final loginToken = getQueryParameter('loginToken');
      if (loginToken == null || loginToken.isEmpty) {
        // Si pas de token, ce n'est pas un SSO, on ignore simplement
        return;
      }

      Logs().i('tryLoggingUsingToken::loginToken detected, proceeding...');
      
      final matrix = Matrix.of(context);
      final loginClient = matrix.getLoginClient();

      // ✅ FIX : On force l'URL du serveur sur le client avant toute action
      loginClient.homeserver = Uri.parse(homeserver);
      matrix.loginType = LoginType.mLoginToken;

      // Vérification du serveur
      matrix.loginHomeserverSummary = await loginClient.checkHomeserver(loginClient.homeserver!);

      // Authentification finale auprès du serveur Synapse avec le Token
      await loginClient.login(
        LoginType.mLoginToken,
        token: loginToken,
        initialDeviceDisplayName: PlatformInfos.clientName,
      );
      
    } catch (e) {
      _handleLoginError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ignore: prefer_const_constructors
            CupertinoActivityIndicator(
              animating: true,
              radius: 15,
              // ✅ Utilisation de ta couleur primaire Fakarey au lieu de Linagora
              color: AppConfig.primaryColor, 
            ),
            const SizedBox(height: 16),
            Text(
              "Authentification en cours...",
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}