// services/notification_service.dart - CORREGIDO
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class NotificationService {
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<List<dynamic>> getNotifications() async {
    try {
      String? token = await _getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse(ApiConfig.notificaciones),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("Notificaciones response: ${response.statusCode}");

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
      print("Error obteniendo notificaciones: $e");
      return [];
    }
  }

  Future<bool> markAsRead(int notificationId) async {
    try {
      String? token = await _getToken();
      if (token == null) return false;

      final response = await http.patch(
        Uri.parse('${ApiConfig.notificaciones}$notificationId/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'leida': true,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Error marcando notificación como leída: $e");
      return false;
    }
  }
}