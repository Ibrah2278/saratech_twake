import 'package:fluffychat/domain/model/app_grid/linagora_app.dart';

extension LinagoraAppExtension on LinagoraApp {
  String getDisplayAppName() {
    switch (appName) {
      case 'Saratech Mail':
        return 'Mail';
      case 'SaraTech Drive':
        return 'Drive';
      default:
        return appName;
    }
  }
}
