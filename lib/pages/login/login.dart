import 'dart:async';
import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:fluffychat/utils/dialog/twake_dialog.dart';
import 'package:fluffychat/utils/twake_snackbar.dart';
import 'package:fluffychat/utils/platform_infos.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/config/app_config.dart';
import 'login_view.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  LoginController createState() => LoginController();
}

class LoginController extends State<Login> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  
  String? usernameError;
  String? passwordError;
  bool loading = false;
  bool showPassword = false;

  void toggleShowPassword() =>
      setState(() => showPassword = !loading && !showPassword);

  /// Méthode principale de connexion
  void login() async {
    final matrix = Matrix.of(context);
    final loginClient = matrix.getLoginClient();

    // Validation basique des champs
    if (usernameController.text.isEmpty) {
      return setState(() => usernameError = L10n.of(context)!.pleaseEnterYourUsername);
    }
    if (passwordController.text.isEmpty) {
      return setState(() => passwordError = L10n.of(context)!.pleaseEnterYourPassword);
    }

    setState(() {
      loading = true;
      usernameError = null;
      passwordError = null;
    });

    try {
      // ✅ SÉCURITÉ : On force l'IP du serveur Fakarey avant la tentative
      loginClient.homeserver = Uri.parse(AppConfig.homeserver);

      final username = usernameController.text;
      AuthenticationIdentifier identifier;

      // Détection du type d'identifiant (Email ou Username)
      if (username.contains('@') && username.contains('.')) {
        identifier = AuthenticationThirdPartyIdentifier(
          medium: 'email',
          address: username,
        );
      } else {
        identifier = AuthenticationUserIdentifier(user: username);
      }

      matrix.loginType = LoginType.mLoginPassword;

      // Tentative de connexion au serveur Synapse
      await loginClient.login(
        LoginType.mLoginPassword,
        identifier: identifier,
        password: passwordController.text,
        initialDeviceDisplayName: PlatformInfos.clientName,
      );

      // Si réussi, MatrixState gère la redirection vers /rooms automatiquement
    } on MatrixException catch (e) {
      setState(() {
        loading = false;
        // Traduction des erreurs Matrix communes (ex: identifiants invalides)
        passwordError = e.errorMessage;
      });
    } catch (e) {
      setState(() {
        loading = false;
        passwordError = e.toString();
      });
    }
  }

  /// Gestion du mot de passe oublié (via l'email configuré sur le serveur)
  void passwordForgotten() async {
    // Note: Cela nécessite que ton serveur Synapse ait un SMTP configuré.
    TwakeSnackBar.show(context, "Veuillez contacter votre administrateur pour réinitialiser votre mot de passe.");
  }

  @override
  Widget build(BuildContext context) => LoginView(this);
}