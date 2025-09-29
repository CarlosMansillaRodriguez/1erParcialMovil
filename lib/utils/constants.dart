// utils/constants.dart
class AppConstants {
  static const String appName = 'Condominium Platinium';
  static const String version = '1.0.0';
  
  // Estados de reserva
  static const String reservaEstadoPendiente = 'pendiente';
  static const String reservaEstadoConfirmada = 'confirmada';
  static const String reservaEstadoCancelada = 'cancelada';
  
  // Estados de pago
  static const String pagoEstadoPendiente = 'pendiente';
  static const String pagoEstadoPagado = 'pagado';
  static const String pagoEstadoVencido = 'vencido';
  
  // Tipos de notificación
  static const String notifTipoGeneral = 'general';
  static const String notifTipoReserva = 'reserva';
  static const String notifTipoPago = 'pago';
  static const String notifTipoMantenimiento = 'mantenimiento';
}