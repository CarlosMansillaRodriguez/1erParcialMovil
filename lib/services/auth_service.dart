// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';

  // Códigos de respuesta
  static const int SUCCESS = 0;
  static const int INVALID_CREDENTIALS = 1;
  static const int EMPTY_FIELDS = 2;
  static const int SERVER_ERROR = 3;
  static const int USER_ROLE_ERROR = 4;
  static const int UNAUTHORIZED_ROLE = 5;

  static Future<int> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return EMPTY_FIELDS;
      }

      print('Intentando login con: $email');
      
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': email,
          'password': password,
        }),
      );

      print('Código de estado: ${response.statusCode}');
      print('Respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Guardar tokens
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_accessTokenKey, data['access']);
        await prefs.setString(_refreshTokenKey, data['refresh']);
        
        // Decodificar el token para obtener user_id
        final accessToken = data['access'];
        final payload = _decodeJWTPayload(accessToken);
        final userId = payload['user_id'];
        await prefs.setString(_userIdKey, userId);

        print('Tokens guardados exitosamente');
        print('User ID: $userId');

        // Obtener información del usuario y rol
        try {
          final userInfo = await getUserInfo();
          if (userInfo != null) {
            final userRole = userInfo['role'] ?? 0;
            await prefs.setInt(_userRoleKey, userRole);
            
            print('Rol del usuario: $userRole');
            
            // Verificar si el rol está autorizado (solo inquilinos=2 y propietarios=3)
            if (userRole == 2 || userRole == 3) {
              return SUCCESS;
            } else {
              print('Rol no autorizado: $userRole');
              await logout(); // Limpiar tokens si el rol no está autorizado
              return UNAUTHORIZED_ROLE;
            }
          } else {
            print('No se pudo obtener información del usuario');
            return USER_ROLE_ERROR;
          }
        } catch (e) {
          print('Error al obtener rol del usuario: $e');
          return USER_ROLE_ERROR;
        }
      } else if (response.statusCode == 401) {
        print('Credenciales inválidas');
        return INVALID_CREDENTIALS;
      } else {
        print('Error del servidor: ${response.statusCode}');
        return SERVER_ERROR;
      }
    } catch (e) {
      print('Excepción: $e');
      return SERVER_ERROR;
    }
  }

  // Decodificar payload del JWT (sin verificar firma)
  static Map<String, dynamic> _decodeJWTPayload(String token) {
    final parts = token.split('.');
    if (parts.length != 3) {
      throw Exception('Token JWT inválido');
    }
    
    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    return jsonDecode(decoded);
  }

  static Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final token = await getAccessToken();
      if (token == null) return null;

      // Primero intentamos obtener la info del usuario actual
      final response = await http.get(
        Uri.parse('${ApiConfig.users}me/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('getUserInfo - Código: ${response.statusCode}');
      print('getUserInfo - Respuesta: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 404) {
        // Si /me/ no existe, intentamos obtener el user_id del token y hacer una consulta directa
        print('Endpoint /me/ no encontrado, intentando método alternativo...');
        return await _getUserInfoAlternative();
      } else {
        print('Error al obtener información del usuario: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Excepción al obtener información del usuario: $e');
      // Intentar método alternativo si hay excepción
      return await _getUserInfoAlternative();
    }
  }

  // Método alternativo para obtener info del usuario
  static Future<Map<String, dynamic>?> _getUserInfoAlternative() async {
    try {
      final token = await getAccessToken();
      final userId = await getUserId();
      
      if (token == null || userId == null) return null;

      // Intentar obtener el usuario específico
      final response = await http.get(
        Uri.parse('${ApiConfig.users}$userId/'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('getUserInfoAlternative - Código: ${response.statusCode}');
      print('getUserInfoAlternative - Respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        
        // Si no tiene rol definido, intentar determinar desde propietarios/inquilinos
        if (!userData.containsKey('role') || userData['role'] == 0) {
          final role = await _determineUserRole(userId, token);
          userData['role'] = role;
          userData['role_name'] = _getRoleName(role);
        }
        
        return userData;
      } else {
        // Como último recurso, crear un objeto básico del usuario
        return await _createBasicUserInfo();
      }
    } catch (e) {
      print('Error en método alternativo: $e');
      return await _createBasicUserInfo();
    }
  }

  // Determinar rol del usuario consultando propietarios e inquilinos
static Future<int> _determineUserRole(String userId, String token) async {
  try {
    print('Determinando rol para usuario: $userId');
    
    // Verificar si es propietario
    final propietarioResponse = await http.get(
      Uri.parse(ApiConfig.propietarios), // Sin filtro
      headers: {'Authorization': 'Bearer $token'},
    );
    
    print('Propietarios response: ${propietarioResponse.statusCode}');
    if (propietarioResponse.statusCode == 200) {
      final propietariosData = jsonDecode(propietarioResponse.body);
      List<dynamic> propietarios;
      
      // Manejar respuesta paginada o lista directa
      if (propietariosData is Map && propietariosData.containsKey('results')) {
        propietarios = propietariosData['results'];
      } else if (propietariosData is List) {
        propietarios = propietariosData;
      } else {
        propietarios = [];
      }
      
      print('Propietarios encontrados: ${propietarios.length}');
      
      // Buscar el usuario en la lista de propietarios
      for (var propietario in propietarios) {
        final propietarioUserId = propietario['usuario'];
        // Puede ser un ID directo o un objeto
        String propietarioUserIdStr = propietarioUserId is String 
            ? propietarioUserId 
            : propietarioUserId['id']?.toString() ?? propietarioUserId.toString();
        
        print('Comparando: $userId con $propietarioUserIdStr');
        if (propietarioUserIdStr == userId) {
          print('Usuario encontrado como propietario');
          return 3; // Propietario
        }
      }
    }

    // Verificar si es inquilino
    final inquilinoResponse = await http.get(
      Uri.parse(ApiConfig.inquilinos), // Sin filtro
      headers: {'Authorization': 'Bearer $token'},
    );
    
    print('Inquilinos response: ${inquilinoResponse.statusCode}');
    if (inquilinoResponse.statusCode == 200) {
      final inquilinosData = jsonDecode(inquilinoResponse.body);
      List<dynamic> inquilinos;
      
      // Manejar respuesta paginada o lista directa
      if (inquilinosData is Map && inquilinosData.containsKey('results')) {
        inquilinos = inquilinosData['results'];
      } else if (inquilinosData is List) {
        inquilinos = inquilinosData;
      } else {
        inquilinos = [];
      }
      
      print('Inquilinos encontrados: ${inquilinos.length}');
      
      // Buscar el usuario en la lista de inquilinos
      for (var inquilino in inquilinos) {
        final inquilinoUserId = inquilino['usuario'];
        // Puede ser un ID directo o un objeto
        String inquilinoUserIdStr = inquilinoUserId is String 
            ? inquilinoUserId 
            : inquilinoUserId['id']?.toString() ?? inquilinoUserId.toString();
        
        print('Comparando: $userId con $inquilinoUserIdStr');
        if (inquilinoUserIdStr == userId) {
          print('Usuario encontrado como inquilino');
          return 2; // Inquilino
        }
      }
    }

    print('Usuario no encontrado en propietarios ni inquilinos');
    return 0; // Rol desconocido
  } catch (e) {
    print('Error determinando rol: $e');
    return 0;
  }
}

  static String _getRoleName(int role) {
    switch (role) {
      case 1: return 'Administrador';
      case 2: return 'Inquilino';
      case 3: return 'Propietario';
      case 4: return 'Personal';
      default: return 'Desconocido';
    }
  }

  /// Crear información básica del usuario desde el token
static Future<Map<String, dynamic>?> _createBasicUserInfo() async {
  try {
    final userId = await getUserId();
    
    if (userId == null) return null;

    return {
      'id': userId,
      'username': 'usuario',
      'email': 'usuario@email.com',
      'first_name': '',
      'last_name': '',
      'role': 0, // Cambié a 0 para que no asuma un rol
      'role_name': 'Desconocido',
    };
  } catch (e) {
    print('Error creando info básica: $e');
    return null;
  }
}
  static Future<int> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userRoleKey) ?? 0;
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshTokenKey);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    if (token == null) return false;
    
    // Verificar si el token ha expirado
    try {
      final payload = _decodeJWTPayload(token);
      final exp = payload['exp'] as int;
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      if (exp <= now) {
        print('Token expirado');
        return false;
      }
      
      // Verificar que el rol esté guardado y sea válido
      final userRole = await getUserRole();
      if (userRole == 0) {
        print('Rol no válido o no encontrado');
        return false;
      }
      
      return true;
    } catch (e) {
      print('Error verificando token: $e');
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userRoleKey);
    print('Logout completado');
  }

  static Future<bool> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) return false;

      final response = await http.post(
        Uri.parse(ApiConfig.refresh),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_accessTokenKey, data['access']);
        return true;
      }
      return false;
    } catch (e) {
      print('Error al renovar token: $e');
      return false;
    }
  }
}