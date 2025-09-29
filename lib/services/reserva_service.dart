// services/reserva_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ReservaService {
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<List<dynamic>> getAreas() async {
    try {
      String? token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(ApiConfig.areas),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Error obteniendo áreas: $e");
      return [];
    }
  }

  Future<List<dynamic>> getReservas() async {
    try {
      String? token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(ApiConfig.reservas),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return [];
    } catch (e) {
      print("Error obteniendo reservas: $e");
      return [];
    }
  }

  Future<bool> crearReserva({
    required int areaId,
    required String fechaReserva,
    required String horaInicio,
    required String horaFin,
    String? observaciones,
  }) async {
    try {
      String? token = await _getToken();
      if (token == null) return false;

      final response = await http.post(
        Uri.parse(ApiConfig.reservas),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'area': areaId,
          'fecha_reserva': fechaReserva,
          'hora_inicio': horaInicio,
          'hora_fin': horaFin,
          'observaciones': observaciones,
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      print("Error creando reserva: $e");
      return false;
    }
  }
}