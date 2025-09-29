// services/payment_service.dart - CORREGIDO
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class PaymentService {
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<List<dynamic>> getFacturas() async {
    try {
      String? token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(ApiConfig.facturas),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("Facturas response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Manejar respuesta paginada o lista directa
        if (data is Map && data.containsKey('results')) {
          return data['results'] as List<dynamic>;
        } else if (data is List) {
          return data;
        } else {
          return [];
        }
      }
      return [];
    } catch (e) {
      print("Error obteniendo facturas: $e");
      return [];
    }
  }

  Future<List<dynamic>> getPagos() async {
    try {
      String? token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(ApiConfig.pagos),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("Pagos response: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Manejar respuesta paginada o lista directa
        if (data is Map && data.containsKey('results')) {
          return data['results'] as List<dynamic>;
        } else if (data is List) {
          return data;
        } else {
          return [];
        }
      }
      return [];
    } catch (e) {
      print("Error obteniendo pagos: $e");
      return [];
    }
  }
}