import 'package:package_info_plus/package_info_plus.dart';
import '../data/repositories/config_repository.dart';

class VersionCheckService {
  final ConfigRepository _configRepository;

  VersionCheckService(this._configRepository);

  Future<VersionStatus> checkVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      final configs = await _configRepository.getAllConfigs();
      final minRequiredVersion = configs['min_required_version'] as String?;
      final latestVersion = configs['latest_version'] as String?;

      if (minRequiredVersion != null &&
          _isVersionLower(currentVersion, minRequiredVersion)) {
        return VersionStatus.updateRequired;
      }

      if (latestVersion != null &&
          _isVersionLower(currentVersion, latestVersion)) {
        return VersionStatus.updateAvailable;
      }

      return VersionStatus.upToDate;
    } catch (e) {
      return VersionStatus.error;
    }
  }

  bool _isVersionLower(String current, String target) {
    try {
      final currentParts = current.split('.').map(int.parse).toList();
      final targetParts = target.split('.').map(int.parse).toList();

      for (var i = 0; i < 3; i++) {
        final c = i < currentParts.length ? currentParts[i] : 0;
        final t = i < targetParts.length ? targetParts[i] : 0;
        if (c < t) return true;
        if (c > t) return false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}

enum VersionStatus { upToDate, updateAvailable, updateRequired, error }
