import 'package:fluffychat/config/app_constants.dart';
import 'package:fluffychat/presentation/mixins/go_to_direct_chat_mixin.dart';
import 'package:fluffychat/presentation/model/search/presentation_search.dart';
import 'package:fluffychat/utils/dialog/twake_dialog.dart';
import 'package:fluffychat/utils/twake_snackbar.dart';
import 'package:flutter/material.dart';

import 'package:adaptive_dialog/adaptive_dialog.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:fluffychat/generated/l10n/app_localizations.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix/matrix.dart';
import 'package:punycode/punycode.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:fluffychat/config/app_config.dart';
import 'package:fluffychat/utils/adaptive_bottom_sheet.dart';
import 'package:fluffychat/widgets/matrix.dart';
import 'package:fluffychat/widgets/profile_bottom_sheet.dart';
import 'package:fluffychat/widgets/public_room_bottom_sheet.dart';
import 'platform_infos.dart';

class UrlLauncher with GoToDraftChatMixin {
  final String? url;
  final BuildContext context;
  final Room? room;

  UrlLauncher(this.context, {this.url, this.room});

  final ChromeSafariBrowser? browser =
      PlatformInfos.isMobile ? ChromeSafariBrowser() : null;

  void launchUrl() {
    if (url == null || url!.isEmpty) return;

    // --- LOGIQUE FAKAREY : Forcer l'IP pour les chemins relatifs ---
    String finalUrl = url!;
    if (finalUrl.startsWith('/') && !finalUrl.startsWith('//')) {
      finalUrl = '${AppConfig.defaultHomeserver}$finalUrl';
    }

    if (finalUrl.toLowerCase().startsWith(AppConfig.deepLinkPrefix) ||
        finalUrl.toLowerCase().startsWith(AppConfig.inviteLinkPrefix) ||
        {'#', '@', '!', '+', '\$'}.contains(finalUrl[0]) ||
        finalUrl.toLowerCase().startsWith(AppConfig.schemePrefix)) {
      return openMatrixToUrl(finalUrl);
    }

    final uri = Uri.tryParse(finalUrl);
    if (uri == null) {
      TwakeSnackBar.show(context, L10n.of(context)!.cantOpenUri(finalUrl));
      return;
    }

    if (uri.host == AppConstants.appLinkUniversalLinkDomain || uri.host.isEmpty) {
      final inviteUri = Uri.parse(AppConfig.inviteLinkPrefix);
      final matrixToUri = uri.replace(
        scheme: inviteUri.scheme,
        host: inviteUri.host,
        path: uri.path.replaceFirst('/chat', ''),
      );
      return openMatrixToUrl(matrixToUri.toString());
    }

    if (!{'https', 'http'}.contains(uri.scheme)) {
      _handleSpecialSchemes(uri);
      return;
    }

    // Encodage Punycode pour les domaines spéciaux
    final newHost = uri.host.split('.').map((hostPartEncoded) {
      final hostPart = Uri.decodeComponent(hostPartEncoded);
      final hostPartPunycode = punycodeEncode(hostPart);
      return hostPartPunycode != '$hostPart-' ? 'xn--$hostPartPunycode' : hostPart;
    }).join('.');

    launchUrlString(
      uri.replace(host: newHost).toString(),
      mode: LaunchMode.externalApplication,
    );
  }

  void _handleSpecialSchemes(Uri uri) {
    if ((!PlatformInfos.isMobile || PlatformInfos.isIOS) && uri.scheme == 'geo') {
      final latlong = uri.path.split(';').first.split(',').map((s) => double.tryParse(s)).toList();
      if (latlong.length == 2 && latlong.first != null && latlong.last != null) {
        final ll = '${latlong.first},${latlong.last}';
        if (PlatformInfos.isIOS) {
          launchUrlString('https://maps.apple.com/?q=$ll&sll=$ll');
        } else {
          launchUrlString(
            'https://www.openstreetmap.org/?mlat=${latlong.first}&mlon=${latlong.last}#map=16/${latlong.first}/${latlong.last}',
          );
        }
        return;
      }
    }
    launchUrlString(uri.toString());
  }

  void openMatrixToUrl([String? customUrl]) async {
    final matrix = Matrix.of(context);
    
    // Sécurité Fakarey : on s'assure que le serveur est bien défini
    if (matrix.client.homeserver == null) {
      matrix.client.homeserver = Uri.parse(AppConfig.defaultHomeserver);
    }

    final String targetUrl = (customUrl ?? this.url!).replaceFirst(
      AppConfig.deepLinkPrefix,
      AppConfig.inviteLinkPrefix,
    );

    // FIX : Utilisation de final pour éviter l'erreur de classe non définie
    final identityParts = targetUrl.parseIdentifierIntoParts() ??
        Uri.tryParse(targetUrl)?.host.parseIdentifierIntoParts();

    if (identityParts == null) return;

    if (identityParts.primaryIdentifier.sigil == '#' || identityParts.primaryIdentifier.sigil == '!') {
      _handleRoomNavigation(matrix, identityParts);
    } else if (identityParts.primaryIdentifier.sigil == '@') {
      _handleUserNavigation(matrix, identityParts);
    }
  }

  // FIX : Remplacement du type IdentifierParts par dynamic
  Future<void> _handleRoomNavigation(MatrixState matrix, dynamic identityParts) async {
    final roomIdOrAlias = identityParts.primaryIdentifier;
    var room = matrix.client.getRoomByAlias(roomIdOrAlias) ?? matrix.client.getRoomById(roomIdOrAlias);

    if (room != null) {
      if (room.isSpace) {
        context.go('/rooms');
      } else {
        context.go('/rooms/${room.id}');
      }
    } else {
      await showAdaptiveBottomSheet(
        context: context,
        builder: (c) => PublicRoomBottomSheet(
          roomAlias: identityParts.primaryIdentifier,
          outerContext: context,
        ),
      );
    }
  }

  // FIX : Remplacement du type IdentifierParts par dynamic
  void _handleUserNavigation(MatrixState matrix, dynamic identityParts) {
    onContactTap(
      context: context,
      path: 'rooms',
      contactPresentationSearch: ContactPresentationSearch(
        matrixId: identityParts.primaryIdentifier,
        displayName: identityParts.primaryIdentifier,
      ),
    );
  }

  void openUrlInAppBrowser() async {
    if (url != null) {
      String finalUrl = url!;
      if (finalUrl.startsWith('/')) {
        finalUrl = '${AppConfig.defaultHomeserver}$finalUrl';
      }
      
      if (PlatformInfos.isMobile) {
        await browser?.open(
          url: WebUri(finalUrl),
          settings: ChromeSafariBrowserSettings(
            shareState: CustomTabsShareState.SHARE_STATE_ON,
            barCollapsingEnabled: true,
          ),
        );
      } else {
        launchUrlString(finalUrl);
      }
    }
  }
}