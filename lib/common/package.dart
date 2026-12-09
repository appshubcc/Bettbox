import 'package:package_info_plus/package_info_plus.dart';

extension PackageInfoExtension on PackageInfo {
  String get ua => ['Bettbox/v$version', 'clash.meta', 'ClashMetaForAndroid/2.11.33'].join(' ');
}
