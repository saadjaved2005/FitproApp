class BuildInfo {
  static const String appName = 'Fitpro';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;
  static const String packageName = 'com.fitpro.app';

  static String getBuildInfo() {
    return '''
    App: $appName
    Version: $appVersion
    Build: $buildNumber
    Package: $packageName
    ''';
  }

  static String getFullVersionString() {
    return '$appVersion+$buildNumber';
  }

  static bool isProduction() {
    return const String.fromEnvironment('ENV', defaultValue: 'dev') == 'prod';
  }
}