import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

import 'storage_service.dart';

/// Invitation à mettre à jour, affichée par Google Play lui-même.
/// Ne fonctionne que pour une app installée depuis le Play Store ; partout
/// ailleurs (web, APK de test, hors ligne) il ne se passe rien.
class UpdateService {
  /// Propose la mise à jour disponible, une seule fois par version, puis la
  /// télécharge en arrière-plan. Renvoie true quand elle est prête à installer.
  static Future<bool> offerUpdate() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) return true;

      final version = info.availableVersionCode;
      if (info.updateAvailability != UpdateAvailability.updateAvailable ||
          !info.flexibleUpdateAllowed ||
          version == null ||
          version == await StorageService.getOfferedUpdate()) {
        return false;
      }
      await StorageService.saveOfferedUpdate(version);
      return await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;
    } catch (e) {
      log('UpdateService.offerUpdate failed: $e');
      return false;
    }
  }

  /// Installe la mise à jour téléchargée ; l'app redémarre.
  static Future<void> install() async {
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (e) {
      log('UpdateService.install failed: $e');
    }
  }
}
