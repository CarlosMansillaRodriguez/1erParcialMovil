// models/reserva.dart
class Reserva {
  final int id;
  final int areaId;
  final String? areaNombre;
  final DateTime fechaReserva;
  final String horaInicio;
  final String horaFin;
  final String estado;
  final String? observaciones;
  final DateTime fechaCreacion;

  Reserva({
    required this.id,
    required this.areaId,
    this.areaNombre,
    required this.fechaReserva,
    required this.horaInicio,
    required this.horaFin,
    required this.estado,
    this.observaciones,
    required this.fechaCreacion,
  });

  factory Reserva.fromJson(Map<String, dynamic> json) {
    return Reserva(
      id: json['id'],
      areaId: json['area'] is Map ? json['area']['id'] : json['area'],
      areaNombre: json['area'] is Map ? json['area']['nombre'] : null,
      fechaReserva: DateTime.parse(json['fecha_reserva']),
      horaInicio: json['hora_inicio'],
      horaFin: json['hora_fin'],
      estado: json['estado'] ?? 'pendiente',
      observaciones: json['observaciones'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'area': areaId,
      'fecha_reserva': fechaReserva.toIso8601String().split('T')[0],
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'estado': estado,
      'observaciones': observaciones,
    };
  }
}