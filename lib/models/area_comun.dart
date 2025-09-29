// models/area_comun.dart
class AreaComun {
  final int id;
  final String nombre;
  final String? descripcion;
  final int? capacidad;
  final bool disponible;
  final String? horarioInicio;
  final String? horarioFin;

  AreaComun({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.capacidad,
    required this.disponible,
    this.horarioInicio,
    this.horarioFin,
  });

  factory AreaComun.fromJson(Map<String, dynamic> json) {
    return AreaComun(
      id: json['id'],
      nombre: json['nombre'],
      descripcion: json['descripcion'],
      capacidad: json['capacidad'],
      disponible: json['disponible'] ?? true,
      horarioInicio: json['horario_inicio'],
      horarioFin: json['horario_fin'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'capacidad': capacidad,
      'disponible': disponible,
      'horario_inicio': horarioInicio,
      'horario_fin': horarioFin,
    };
  }
}