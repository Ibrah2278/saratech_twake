import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/pages/twake_welcome/twake_welcome.dart';
import 'package:fluffychat/pages/twake_welcome/twake_welcome_view_style.dart';
import 'package:fluffychat/resource/image_paths.dart';
import 'package:fluffychat/widgets/twake_components/twake_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:linagora_design_flutter/linagora_design_flutter.dart';

class TwakeWelcomeView extends StatelessWidget {
  final TwakeWelcomeController controller;

  const TwakeWelcomeView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Fond blanc pur
      appBar: controller.widget.arg?.isAddAnotherAccount == true
          ? AppBar(
              backgroundColor: Colors.transparent,
              leading: TwakeIconButton(
                icon: Icons.arrow_back_ios,
                iconColor: AppConfig.primaryColor,
                onTap: () => context.pop(),
                tooltip: L10n.of(context)!.back,
              ),
              elevation: 0,
            )
          : null,
      body: TwakeWelcomeScreen(
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        highlightColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        
        // On affiche le bouton de connexion classique car on est sur un serveur privé
        signInTitle: "Se connecter à Fakarey", 
        
        // Texte de description adapté
        description: "Votre plateforme de communication sécurisée Fakarey.",
        
        createTwakeIdTitle: null, // On cache la création d'ID externe
        useCompanyServerTitle: "Paramètres du serveur",
        
        onUseCompanyServerOnTap: controller.goToHomeserverPicker,
        onSignInOnTap: controller.onClickSignIn, // Redirigé vers la logique Fakarey
        
        privacyPolicy: "Mentions légales",
        descriptionPrivacyPolicy: "En continuant, vous acceptez les conditions de Fakarey.",
        onPrivacyPolicyOnTap: controller.onClickPrivacyPolicy,
        
        onCreateTwakeIdOnTap: null,
        
        // Le logo Fakarey (Assure-toi d'avoir remplacé l'image dans assets)
        logo: SvgPicture.asset(
          ImagePaths.logoTwakeWelcome,
          width: TwakeWelcomeViewStyle.logoWidth,
          height: TwakeWelcomeViewStyle.logoHeight,
          // ignore: deprecated_member_use
          color: AppConfig.primaryColor, // Force le logo en bleu si c'est un SVG
        ),
      ),
    );
  }
}