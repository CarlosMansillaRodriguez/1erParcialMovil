// services/registersactions.dart - CORREGIDO
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dart_ipify/dart_ipify.dart';
import 'api_config.dart';

Future<String?> obtenerUsuarioId() async { // CAMBIADO de int? a String?
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString('user_id'); // CAMBIADO de getInt a getString
}

Future<String> obtenerIP() async {
  final ipv4 = await Ipify.ipv4();
  return ipv4;
}

Future<void> registrarAccion(String accion, String detalles) async {
  String? usuarioId = await obtenerUsuarioId(); // CAMBIADO de int? a String?
  if (usuarioId == null) {
    print('No se pudo obtener el usuario_id');
    return;
  }

  String ip = await obtenerIP();

  final body = jsonEncode({
    'usuario_id': usuarioId, // Ahora es String
    'fechaHora': DateTime.now().toIso8601String(),
    'accion': accion,
    'detalles': detalles,
    'ip': ip,
  });

  print('Datos enviados: $body');

  try {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');

    final response = await http.post(
      Uri.parse(ApiConfig.bitacora),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print('Acción registrada');
    } else {
      print('Error al registrar acción: ${response.statusCode}');
      print('Respuesta: ${response.body}');
    }
  } catch (e) {
    print('Error: $e');
  }
}