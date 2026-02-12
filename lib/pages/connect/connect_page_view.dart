import 'package:fluffychat/config/app_config.dart'; // Import pour la couleur primaire
import 'package:fluffychat/pages/connect/connect_page_view_style.dart';
import 'package:flutter/material.dart';

import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/pages/connect/connect_page.dart';
import 'package:fluffychat/widgets/layouts/login_scaffold.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'sso_button.dart';

class ConnectPageView extends StatelessWidget {
  final ConnectPageController controller;

  const ConnectPageView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final loginClient = Matrix.of(context).getLoginClient();
    final identityProviders = controller.identityProviders(rawLoginTypes: controller.rawLoginTypes);
    
    // On récupère le nom du serveur ou l'IP proprement
    final String serverName = loginClient.homeserver?.host ?? 'Fakarey';

    return LoginScaffold(
      appBar: AppBar(
        leading: const BackButton(),
        centerTitle: true,
        title: Text(
          serverName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: _buildBody(context, identityProviders, loginClient),
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<IdentityProvider>? providers, Client loginClient) {
    // 1. État de chargement
    if (providers == null) {
      return CircularProgressIndicator.adaptive(
        valueColor: AlwaysStoppedAnimation<Color>(AppConfig.primaryColor),
      );
    }

    // 2. Un seul fournisseur SSO (ex: Keycloak uniquement)
    if (providers.length == 1) {
      final provider = providers.single;
      return Container(
        width: double.infinity,
        padding: ConnectPageViewStyle.padding,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConfig.primaryColor, // Ton bleu Fakarey
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: _buildProviderIcon(context, provider, loginClient),
          onPressed: () => controller.ssoLoginAction(
            context: context,
            id: provider.id!,
          ),
          label: Text(
            provider.name ?? provider.brand ?? L10n.of(context)!.loginWithOneClick,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    // 3. Plusieurs fournisseurs SSO
    return Padding(
      padding: ConnectPageViewStyle.padding,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: providers.map((provider) {
          return SsoButton(
            onPressed: () => controller.ssoLoginAction(
              context: context,
              id: provider.id!,
            ),
            identityProvider: provider,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProviderIcon(BuildContext context, IdentityProvider provider, Client loginClient) {
    if (provider.icon == null) {
      return const Icon(Icons.login_rounded, size: 20);
    }

    return Image.network(
      Uri.parse(provider.icon!).getDownloadLink(loginClient).toString(),
      width: ConnectPageViewStyle.iconSize,
      height: ConnectPageViewStyle.iconSize,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.web_outlined, size: 20),
    );
  }
}