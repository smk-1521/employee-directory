/// Where the app finds the Laravel backend.
///
/// The default reaches `php artisan serve` on your computer from the
/// Android emulator (10.0.2.2 is the emulator's name for the host machine).
/// Override at build time:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000
class AppConfig {
  AppConfig._();

  static const String _fromEnvironment = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    final url = _fromEnvironment.isNotEmpty
        ? _fromEnvironment
        : 'http://10.0.2.2:8000';
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }
}
