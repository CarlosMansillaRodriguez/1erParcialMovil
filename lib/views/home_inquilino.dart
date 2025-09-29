// lib/views/home_inquilino.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:condominnium/views/inicio.dart';
import 'package:condominnium/views/notificaciones.dart';
import 'package:condominnium/views/perfil.dart';
import 'package:condominnium/views/reservas.dart';
import 'package:condominnium/views/home_view.dart';
import 'package:condominnium/services/auth_service.dart';

class HomeInquilinoPage extends StatefulWidget {
  const HomeInquilinoPage({Key? key}) : super(key: key);

  @override
  _HomeInquilinoPageState createState() => _HomeInquilinoPageState();
}

class _HomeInquilinoPageState extends State<HomeInquilinoPage> {
  int _selectedIndex = 0;
  bool _isLoggingOut = false;
  bool _showInfoBanner = true; // Variable para controlar si se muestra el banner
  Timer? _bannerTimer; // Timer para el auto-dismiss
  
  final List<Widget> _widgetOptions = <Widget>[
    const InicioPage(),
    const ReservaPage(),
    const NotificacionesPage(),
    const PerfilPage(),
  ];

  final List<String> _titles = [
    'Inicio',
    'Reservas',
    'Notificaciones',
    'Perfil',
  ];

  @override
  void initState() {
    super.initState();
    // Iniciar el timer para ocultar el banner después de 30 segundos
    _startBannerTimer();
  }

  @override
  void dispose() {
    _bannerTimer?.cancel(); // Cancelar el timer al destruir el widget
    super.dispose();
  }

  void _startBannerTimer() {
    _bannerTimer = Timer(const Duration(seconds: 30), () {
      if (mounted) {
        setState(() {
          _showInfoBanner = false;
        });
      }
    });
  }

  void _dismissBanner() {
    _bannerTimer?.cancel(); // Cancelar el timer automático
    setState(() {
      _showInfoBanner = false;
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _logout() async {
    if (_isLoggingOut) return; // Prevenir múltiples clicks

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text('¿Está seguro que desea cerrar sesión?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red[600]),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      setState(() {
        _isLoggingOut = true;
      });

      try {
        await AuthService.logout();
        
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeView()),
            (Route<dynamic> route) => false,
          );
        }
      } catch (e) {
        print('Error durante logout: $e');
        if (mounted) {
          setState(() {
            _isLoggingOut = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error al cerrar sesión: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${_titles[_selectedIndex]} - Inquilino'),
        backgroundColor: Colors.teal[900],
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: _isLoggingOut 
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.logout),
            onPressed: _isLoggingOut ? null : _logout,
            tooltip: 'Cerrar Sesión',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal[50]!,
              Colors.teal[100]!,
            ],
          ),
        ),
        child: Column(
          children: [
            // Banner informativo para inquilinos con auto-dismiss
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: _showInfoBanner ? null : 0,
              child: AnimatedOpacity(
                opacity: _showInfoBanner ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: _showInfoBanner ? Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info, color: Colors.blue[700]),
                              const SizedBox(width: 8),
                              Text(
                                'Información para Inquilinos',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[900],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: _dismissBanner,
                            child: Icon(
                              Icons.close,
                              color: Colors.blue[700],
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Como inquilino, puede reservar áreas comunes, recibir notificaciones y actualizar su perfil. Para consultas sobre pagos, contacte al propietario de la unidad.',
                        style: TextStyle(color: Colors.blue[700]),
                      ),
                    ],
                  ),
                ) : const SizedBox.shrink(),
              ),
            ),
            
            // Contenido principal
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _widgetOptions,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Reservas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notificaciones',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.teal[900],
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}