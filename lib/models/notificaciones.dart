// models/notificacion.dart
class Notificacion {
  final int id;
  final String titulo;
  final String mensaje;
  final bool leida;
  final DateTime fechaCreacion;
  final String tipo;

  Notificacion({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    required this.fechaCreacion,
    required this.tipo,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      id: json['id'],
      titulo: json['titulo'],
      mensaje: json['mensaje'],
      leida: json['leida'] ?? false,
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      tipo: json['tipo'] ?? 'general',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': leida,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'tipo': tipo,
    };
  }
}
