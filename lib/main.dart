// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:condominnium/views/home_view.dart';
import 'package:condominnium/views/home.dart';
import 'package:condominnium/views/home_inquilino.dart';
import 'package:condominnium/services/auth_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Condominium App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal.shade900,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.teal[900],
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal[900],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.teal.shade900, width: 2),
          ),
        ),
      ),
      home: const AuthChecker(),
    );
  }
}

class AuthChecker extends StatefulWidget {
  const AuthChecker({Key? key}) : super(key: key);

  @override
  _AuthCheckerState createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      // Esperar un momento para mostrar splash
      await Future.delayed(const Duration(seconds: 2));

      // Verificar si el usuario está logueado y si el token es válido
      final isLoggedIn = await AuthService.isLoggedIn();
      
      if (mounted) {
        if (isLoggedIn) {
          // Verificar el rol del usuario para navegar a la vista correcta
          final userRole = await AuthService.getUserRole();
          
          print('Usuario logueado con rol: $userRole');
          
          if (userRole == 3) {
            // Propietario
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          } else if (userRole == 2) {
            // Inquilino
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeInquilinoPage()),
            );
          } else {
            // Rol no válido, limpiar sesión y ir a bienvenida
            print('Rol inválido ($userRole), limpiando sesión...');
            await AuthService.logout();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeView()),
            );
          }
        } else {
          // No está logueado o token expirado
          print('Usuario no logueado o token expirado');
          await AuthService.logout(); // Limpiar cualquier token inválido
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeView()),
          );
        }
      }
    } catch (e) {
      print('Error en AuthChecker: $e');
      if (mounted) {
        // En caso de error, ir a la pantalla de bienvenida
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeView()),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal[50],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.teal[900],
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.apartment,
                size: 60,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 30),
            
            Text(
              'Condominium App',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.teal[900],
              ),
            ),
            
            const SizedBox(height: 10),
            
            Text(
              'Cargando...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.teal[700],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Indicador de carga
            CircularProgressIndicator(
              color: Colors.teal[900],
            ),
          ],
        ),
      ),
    );
  }
}