// views/reservas.dart - Actualizada
import 'package:flutter/material.dart';
import 'package:condominnium/services/reserva_service.dart';
import 'package:condominnium/services/registersactions.dart';

class ReservaPage extends StatefulWidget {
  const ReservaPage({super.key});

  @override
  State<ReservaPage> createState() => _ReservaPageState();
}

class _ReservaPageState extends State<ReservaPage> {
  final ReservaService _reservaService = ReservaService();
  List<dynamic> areas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    try {
      final areasData = await _reservaService.getAreas();
      setState(() {
        areas = areasData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando áreas: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Opciones de Reserva"),
        backgroundColor: Colors.teal[900],
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : areas.isEmpty
              ? const Center(child: Text('No hay áreas disponibles'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: areas.length,
                  itemBuilder: (context, index) {
                    final area = areas[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.event),
                        title: Text(area['nombre'] ?? 'Área sin nombre'),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(area['descripcion'] ?? 'Sin descripción'),
                            Text('Capacidad: ${area['capacidad'] ?? 'N/A'}'),
                          ],
                        ),
                        onTap: () async {
                          await registrarAccion(
                            'Selección de área para reserva',
                            'Usuario seleccionó área: ${area['nombre']}',
                          );
                          
                          _showReservaDialog(area);
                        },
                      ),
                    );
                  },
                ),
    );
  }

  void _showReservaDialog(Map<String, dynamic> area) {
    final fechaController = TextEditingController();
    final horaInicioController = TextEditingController();
    final horaFinController = TextEditingController();
    final observacionesController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Reservar ${area['nombre']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: fechaController,
                  decoration: InputDecoration(
                    labelText: 'Fecha (YYYY-MM-DD)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: horaInicioController,
                  decoration: InputDecoration(
                    labelText: 'Hora inicio (HH:MM)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: horaFinController,
                  decoration: InputDecoration(
                    labelText: 'Hora fin (HH:MM)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: observacionesController,
                  decoration: InputDecoration(
                    labelText: 'Observaciones (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                final success = await _reservaService.crearReserva(
                  areaId: area['id'],
                  fechaReserva: fechaController.text,
                  horaInicio: horaInicioController.text,
                  horaFin: horaFinController.text,
                  observaciones: observacionesController.text.isNotEmpty 
                      ? observacionesController.text 
                      : null,
                );

                Navigator.of(context).pop();

                if (success) {
                  await registrarAccion(
                    'Reserva creada',
                    'Usuario creó reserva para área: ${area['nombre']}',
                  );
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reserva creada exitosamente')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error al crear la reserva')),
                  );
                }
              },
              child: Text('Reservar'),
            ),
          ],
        );
      },
    );
  }
}