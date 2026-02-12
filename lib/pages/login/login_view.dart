import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/widgets/context_menu_builder_ios_paste_without_permission.dart';
import 'package:flutter/material.dart';
import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:fluffychat/widgets/layouts/login_scaffold.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'login.dart';

class LoginView extends StatelessWidget {
  final LoginController controller;

  const LoginView(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoginScaffold(
      appBar: AppBar(
        leading: controller.loading ? null : const BackButton(),
        centerTitle: true,
        title: const Text("Connexion Fakarey"),
      ),
      body: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          children: <Widget>[
            const SizedBox(height: 40),
            
            // Logo ou Icône de bienvenue
            Icon(Icons.lock_person_rounded, size: 80, color: AppConfig.primaryColor),
            const SizedBox(height: 24),
            
            Text(
              "Accédez à votre espace sécurisé",
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Champ Identifiant
            TextField(
              controller: controller.usernameController,
              readOnly: controller.loading,
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person_outline),
                labelText: L10n.of(context)!.emailOrUsername,
                errorText: controller.usernameError,
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),

            // Champ Mot de passe
            TextField(
              controller: controller.passwordController,
              readOnly: controller.loading,
              obscureText: !controller.showPassword,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline),
                labelText: L10n.of(context)!.password,
                errorText: controller.passwordError,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: controller.toggleShowPassword,
                  icon: Icon(
                    controller.showPassword ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
              onSubmitted: (_) => controller.login(),
            ),
            const SizedBox(height: 32),

            // Bouton de connexion
            SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConfig.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: controller.loading ? null : controller.login,
                child: controller.loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        L10n.of(context)!.login.toUpperCase(),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            
            const SizedBox(height: 40),

            // Section Information Admin (Puisque pas d'auto-inscription)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                children: [
                  Text(
                    "Vous n'avez pas encore de compte ?",
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "L'inscription est réservée aux membres autorisés. Veuillez contacter votre administrateur système pour obtenir vos accès.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // Mot de passe oublié (optionnel)
            TextButton(
              onPressed: controller.loading ? null : controller.passwordForgotten,
              child: Text(
                L10n.of(context)!.passwordForgotten,
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}