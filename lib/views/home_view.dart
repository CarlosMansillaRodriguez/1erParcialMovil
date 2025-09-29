import 'package:condominnium/views/login.dart';
import 'package:flutter/material.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // CAMBIO 1: Lista con tus paths locales (reemplaza con tus nombres exactos)
  final List<String> images = [
    'assets/images/condominio1.jpg',
    'assets/images/condominio2.jpg',
    'assets/images/condominio3.jpg',
    'assets/images/condominio4.jpg',
    'assets/images/condominio5.jpg',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Slider con Image.asset (full-screen)
          PageView.builder(
            controller: _pageController,
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              // CAMBIO 2: Image.asset en lugar de Image.network
              return Image.asset(
                images[index],
                fit: BoxFit.cover, // Cubre toda la pantalla
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  // Debug: Imprime error en consola si falla
                  print('Error cargando ${images[index]}: $error');
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.grey[300],
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 50, color: Colors.red),
                          Text('No se carga imagen'),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),

          Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ), // espacio alrededor del texto
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(
                  0.5,
                ), // color de fondo semitransparente
                borderRadius: BorderRadius.circular(12), // esquinas redondeadas
                border: Border.all(
                  color: Colors.white, // borde opcional
                  width: 2,
                ),
              ),
              child: Text(
                'Bienvenido a Condominium Platinium',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Dots indicadores (sin cambios)
          if (images.length > 1)
            Positioned(
              bottom: 100.0,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 12 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: _currentIndex == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                    ),
                  );
                }),
              ),
            ),

          // Botón Login flotante (sin cambios)
          Positioned(
            top: 40.0,
            right: 20.0,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
