import 'dart:async';

import 'package:fluffychat/config/app_config.dart';
import 'package:equatable/equatable.dart';
import 'package:fluffychat/presentation/mixins/connect_page_mixin.dart';
import 'package:fluffychat/pages/twake_welcome/twake_welcome_view.dart';
import 'package:fluffychat/utils/client_manager.dart';
import 'package:fluffychat/utils/dialog/twake_dialog.dart';
import 'package:fluffychat/utils/twake_snackbar.dart';
import 'package:fluffychat/utils/url_launcher.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:flutter/material.dart';
import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';

enum TwakeWelcomeType {
  firstAccount,
  otherAccounts,
}

class TwakeWelcomeArg extends Equatable {
  final TwakeWelcomeType twakeIdType;

  const TwakeWelcomeArg({
    this.twakeIdType = TwakeWelcomeType.firstAccount,
  });

  bool get isAddAnotherAccount => twakeIdType == TwakeWelcomeType.otherAccounts;

  @override
  List<Object?> get props => [twakeIdType];
}

class TwakeWelcome extends StatefulWidget {
  final TwakeWelcomeArg? arg;

  const TwakeWelcome({super.key, this.arg});

  @override
  State<TwakeWelcome> createState() => TwakeWelcomeController();
}

class TwakeWelcomeController extends State<TwakeWelcome> with ConnectPageMixin {
  
  // Envoie vers le choix du serveur (pré-rempli avec ton IP dans AppConfig)
  void goToHomeserverPicker() {
    if (widget.arg != null && widget.arg?.isAddAnotherAccount == true) {
      context.push('/rooms/addaccount/homeserverpicker');
    } else {
      context.push('/home/homeserverpicker');
    }
  }

  MatrixState get matrix => Matrix.of(context);

  // Pour Fakarey, on simplifie : le clic sur "Sign In" va directement vers le login du serveur
  void onClickSignIn() {
    goToHomeserverPicker();
  }

  // Cette méthode est conservée pour la compatibilité mais redirige vers le serveur Fakarey
  void _redirectRegistrationUrl(String url) async {
    try {
      TwakeDialog.showLoadingTwakeWelcomeDialog(context);
      
      // On vérifie si le serveur Fakarey répond
      matrix.loginHomeserverSummary = await matrix.getLoginClient().checkHomeserver(
            Uri.parse(AppConfig.defaultHomeserver),
          );
          
      TwakeDialog.hideLoadingDialog(context);
      
      // On lance le flux de connexion standard
      goToHomeserverPicker();
      
    } catch (e) {
      Logs().e("FakareyController::Erreur connexion serveur: $e");
      TwakeDialog.hideLoadingDialog(context);
      TwakeSnackBar.show(context, "Impossible de joindre le serveur Fakarey");
    }
  }

  void onClickCreateTwakeId() {
    // Désactivé pour Fakarey (serveur privé)
    TwakeSnackBar.show(context, "La création de compte est gérée par votre administrateur.");
  }

  Future<bool> _homeserverExisted() async {
    if (widget.arg != null && widget.arg?.isAddAnotherAccount == false) {
      return false;
    }
    try {
      final allHomeserverLoggedIn = (await ClientManager.getClients())
          .where((client) => client.homeserver != null)
          .map((client) => client.homeserver.toString())
          .toList();
          
      final homeserverExists = allHomeserverLoggedIn.any(
        (homeserver) => "$homeserver/".contains(AppConfig.homeserver),
      );

      if (homeserverExists &&
          !AppConfig.supportMultipleAccountsInTheSameHomeserver) {
        TwakeSnackBar.show(
          context,
          L10n.of(context)!.isSingleAccountOnHomeserver,
        );
        return true;
      }
    } catch (e) {
      Logs().e('FakareyController::_homeserverExisted: $e');
      return false;
    }
    return false;
  }

  void onClickPrivacyPolicy() {
    UrlLauncher(
      context,
      url: AppConfig.privacyUrl,
    ).openUrlInAppBrowser();
  }

  @override
  Widget build(BuildContext context) {
    return TwakeWelcomeView(
      controller: this,
    );
  }
}