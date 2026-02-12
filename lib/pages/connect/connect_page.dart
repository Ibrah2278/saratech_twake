import 'package:fluffychat/presentation/mixins/connect_page_mixin.dart';
import 'package:flutter/material.dart';
import 'package:matrix/matrix.dart';
import 'package:fluffychat/pages/connect/connect_page_view.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/config/app_config.dart';

class ConnectPage extends StatefulWidget {
  const ConnectPage({super.key});

  @override
  State<ConnectPage> createState() => ConnectPageController();
}

class ConnectPageController extends State<ConnectPage> with ConnectPageMixin {
  final TextEditingController usernameController = TextEditingController();

  Map<String, dynamic>? rawLoginTypes;

  @override
  void initState() {
    super.initState();
    _loadLoginTypes();
  }

  void _loadLoginTypes() async {
    if (!supportsSso(context)) return;

    final loginClient = Matrix.of(context).getLoginClient();
    
    // ✅ On s'assure que le client sait où taper (ton IP)
    if (loginClient.homeserver == null) {
      loginClient.homeserver = Uri.parse(AppConfig.homeserver);
    }

    try {
      final loginTypes = await loginClient.request(
        RequestType.GET,
        '/client/v3/login', // v3 est la norme actuelle
      );

      if (mounted) {
        setState(() {
          rawLoginTypes = loginTypes;
        });
      }
    } catch (e) {
      Logs().e("Erreur lors de la récupération des types de connexion: $e");
      // En cas d'erreur, on initialise avec un map vide pour stopper le chargement
      if (mounted) {
        setState(() {
          rawLoginTypes = {};
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ConnectPageView(this);
}

class IdentityProvider {
  final String? id;
  final String? name;
  final String? icon;
  final String? brand;

  IdentityProvider({this.id, this.name, this.icon, this.brand});

  factory IdentityProvider.fromJson(Map<String, dynamic> json) =>
      IdentityProvider(
        id: json['id'],
        name: json['name'],
        icon: json['icon'],
        brand: json['brand'],
      );
}