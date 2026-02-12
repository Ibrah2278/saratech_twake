import 'package:fluffychat/data/model/federation_server/federation_server_information.dart';
import 'package:fluffychat/domain/model/app_twake_information.dart';
import 'package:fluffychat/domain/model/tom_server_information.dart';
import 'package:matrix/matrix.dart';

extension HomeserverSummaryExtensions on HomeserverSummary {
  /// Récupère les informations ToM (souvent utilisé pour les clusters)
  ToMServerInformation? get tomServer {
    final properties = discoveryInformation?.additionalProperties;
    if (properties == null) return null;

    final tomServerJson = properties[ToMServerInformation.tomServerKey];
    if (tomServerJson == null) return null;

    try {
      return ToMServerInformation.fromJson(tomServerJson);
    } catch (e) {
      // On log uniquement en mode debug pour ne pas polluer la console en prod
      Logs().v('ToMServer non trouvé ou format différent (optionnel pour Synapse)');
      return null;
    }
  }

  /// Récupère les configurations spécifiques à l'écosystème Twake/Fakarey
  AppTwakeInformation? get appTwakeInformation {
    final properties = discoveryInformation?.additionalProperties;
    if (properties == null) return null;

    final appTwakeJson = properties[AppTwakeInformation.appTwakeInformationKey];
    if (appTwakeJson == null) return null;

    try {
      return AppTwakeInformation.fromJson(appTwakeJson);
    } catch (e) {
      Logs().v('AppTwakeInformation non configuré sur ce serveur IP');
      return null;
    }
  }

  /// Gère les informations de fédération (si ton serveur IP communique avec d'autres)
  FederationServerInformation? get federationServer {
    final properties = discoveryInformation?.additionalProperties;
    if (properties == null) return null;

    final fedServerJson = properties[FederationServerInformation.fedServerKey];
    if (fedServerJson == null) return null;

    try {
      return FederationServerInformation.fromJson(fedServerJson);
    } catch (e) {
      Logs().v('Fédération non configurée ou format standard Matrix');
      return null;
    }
  }
}