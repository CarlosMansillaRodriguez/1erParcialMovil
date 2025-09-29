// lib/services/api_config.dart
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Auth endpoints
  static const String login = '$baseUrl/auth/login/';
  static const String logout = '$baseUrl/auth/logout/';
  static const String refresh = '$baseUrl/auth/refresh/';

  // Users endpoints
  static const String users = '$baseUrl/users/';

  // Reservas endpoints
  static const String areas = '$baseUrl/areas/';
  static const String reservas = '$baseUrl/reservas/';

  // Notificaciones endpoints
  static const String notificaciones = '$baseUrl/notificaciones/';

  // Facturas y pagos endpoints
  static const String facturas = '$baseUrl/facturas/';
  static const String pagos = '$baseUrl/pagos/';

  // Bitácora endpoint
  static const String bitacora = '$baseUrl/bitacora/';

  // Propietarios e inquilinos endpoints (URLs corregidas)
  static const String propietarios = '$baseUrl/propietarios/';
  static const String inquilinos = '$baseUrl/inquilinos/';

  // Configuración avanzada (opcional)
  static const bool isProduction = false;
  
  static String get currentBaseUrl {
    if (isProduction) {
      return 'http://34.68.199.122/api';
    } else {
      // Para emulador Android
      return 'http://10.0.2.2:8000/api';
      // Para dispositivo físico, cambiar por tu IP local:
      // return 'http://192.168.X.X:8000/api';
    }
  }
}