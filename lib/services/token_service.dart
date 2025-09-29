// services/token_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class TokenService {
  static Future<String?> getValidToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? accessToken = prefs.getString('access_token');
    String? refreshToken = prefs.getString('refresh_token');

    if (accessToken == null || refreshToken == null) {
      return null;
    }

    // Verificar si el token es válido
    final response = await http.post(
      Uri.parse(ApiConfig.refresh),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'token': accessToken,
      }),
    );

    if (response.statusCode == 200) {
      return accessToken; // Token válido
    } else {
      // Token expirado, intentar refrescar
      return await _refreshToken(refreshToken);
    }
  }

  static Future<String?> _refreshToken(String refreshToken) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.refresh),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh': refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        String newAccessToken = data['access'];

        // Guardar el nuevo token
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', newAccessToken);

        return newAccessToken;
      } else {
        // Refresh token también expirado
        await _clearTokens();
        return null;
      }
    } catch (e) {
      print("Error refreshing token: $e");
      return null;
    }
  }

  static Future<void> _clearTokens() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user_id');
    await prefs.remove('email');
  }
}
