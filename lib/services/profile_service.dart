// services/profile_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ProfileService {
  Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  Future<String?> _getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id'); // Cambié de getInt a getString
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      String? token = await _getToken();
      String? userId = await _getUserId();
      
      if (token == null || userId == null) {
        print("Token o userId no encontrado");
        return null;
      }

      print("Obteniendo perfil para usuario: $userId");

      // Primero intentar /me/, si falla usar método directo
      var response = await http.get(
        Uri.parse('${ApiConfig.users}me/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("getUserProfile /me/ - Código: ${response.statusCode}");

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        // Si /me/ falla, intentar método directo
        print("Endpoint /me/ falló, intentando método directo...");
        
        response = await http.get(
          Uri.parse('${ApiConfig.users}$userId/'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        print("getUserProfile directo - Código: ${response.statusCode}");
        print("getUserProfile directo - Respuesta: ${response.body}");

        if (response.statusCode == 200) {
          return json.decode(response.body);
        }
      }
      
      return null;
    } catch (e) {
      print("Error obteniendo perfil: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPropietarioData() async {
    try {
      String? token = await _getToken();
      String? userId = await _getUserId(); // Ahora es String
      
      if (token == null || userId == null) {
        print("Token o userId no encontrado para propietario");
        return null;
      }

      print("Buscando datos de propietario para usuario: $userId");

      // Obtener todos los propietarios y buscar el que coincida
      final response = await http.get(
        Uri.parse(ApiConfig.propietarios), // Sin filtro, obtener todos
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("getPropietarioData - Código: ${response.statusCode}");
      print("getPropietarioData - Respuesta: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> propietarios;
        
        // Manejar respuesta paginada o lista directa
        if (data is Map && data.containsKey('results')) {
          propietarios = data['results'];
        } else if (data is List) {
          propietarios = data;
        } else {
          print("Formato inesperado en propietarios: ${data.runtimeType}");
          return null;
        }

        print("Propietarios encontrados: ${propietarios.length}");

        // Buscar el propietario que corresponde al usuario actual
        for (var propietario in propietarios) {
          final propietarioUserId = propietario['usuario'];
          String propietarioUserIdStr;
          
          // Manejar si usuario es un ID directo o un objeto
          if (propietarioUserId is String) {
            propietarioUserIdStr = propietarioUserId;
          } else if (propietarioUserId is Map && propietarioUserId.containsKey('id')) {
            propietarioUserIdStr = propietarioUserId['id'].toString();
          } else {
            propietarioUserIdStr = propietarioUserId.toString();
          }
          
          print("Comparando usuario $userId con propietario $propietarioUserIdStr");
          
          if (propietarioUserIdStr == userId) {
            print("Propietario encontrado!");
            return propietario;
          }
        }
        
        print("No se encontró propietario para el usuario $userId");
        return null;
      }
      
      return null;
    } catch (e) {
      print("Error obteniendo datos propietario: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getInquilinoData() async {
    try {
      String? token = await _getToken();
      String? userId = await _getUserId();
      
      if (token == null || userId == null) {
        print("Token o userId no encontrado para inquilino");
        return null;
      }

      print("Buscando datos de inquilino para usuario: $userId");

      final response = await http.get(
        Uri.parse(ApiConfig.inquilinos), // Sin filtro, obtener todos
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print("getInquilinoData - Código: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List<dynamic> inquilinos;
        
        // Manejar respuesta paginada o lista directa
        if (data is Map && data.containsKey('results')) {
          inquilinos = data['results'];
        } else if (data is List) {
          inquilinos = data;
        } else {
          return null;
        }

        // Buscar el inquilino que corresponde al usuario actual
        for (var inquilino in inquilinos) {
          final inquilinoUserId = inquilino['usuario'];
          String inquilinoUserIdStr;
          
          if (inquilinoUserId is String) {
            inquilinoUserIdStr = inquilinoUserId;
          } else if (inquilinoUserId is Map && inquilinoUserId.containsKey('id')) {
            inquilinoUserIdStr = inquilinoUserId['id'].toString();
          } else {
            inquilinoUserIdStr = inquilinoUserId.toString();
          }
          
          if (inquilinoUserIdStr == userId) {
            return inquilino;
          }
        }
        
        return null;
      }
      
      return null;
    } catch (e) {
      print("Error obteniendo datos inquilino: $e");
      return null;
    }
  }
}