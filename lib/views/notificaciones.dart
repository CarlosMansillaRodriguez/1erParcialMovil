// views/notificaciones.dart - Actualizada
import 'package:condominnium/services/notificacion_service.dart';
import 'package:flutter/material.dart';
import 'package:condominnium/services/notificacion_service.dart';
import 'package:condominnium/services/registersactions.dart';

class NotificacionesPage extends StatefulWidget {
  const NotificacionesPage({super.key});

  @override
  State<NotificacionesPage> createState() => _NotificacionesPageState();
}

class _NotificacionesPageState extends State<NotificacionesPage> {
  final NotificationService _notificationService = NotificationService();
  List<dynamic> notificaciones = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      await registrarAccion('Consulta notificaciones', 'Usuario consultó sus notificaciones');
      final notificationsData = await _notificationService.getNotifications();
      setState(() {
        notificaciones = notificationsData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando notificaciones: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const Center(child: CircularProgressIndicator())
        : notificaciones.isEmpty
            ? const Center(
                child: Text(
                  'No tienes notificaciones',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadNotifications,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notificaciones.length,
                  itemBuilder: (context, index) {
                    final notificacion = notificaciones[index];
                    final isRead = notificacion['leida'] ?? false;
                    
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: isRead ? 1 : 3,
                      child: ListTile(
                        leading: Icon(
                          Icons.notifications,
                          color: isRead ? Colors.grey : Colors.orange,
                        ),
                        title: Text(
                          notificacion['titulo'] ?? 'Sin título',
                          style: TextStyle(
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(notificacion['mensaje'] ?? 'Sin mensaje'),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(notificacion['fecha_creacion']),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        onTap: () async {
                          if (!isRead) {
                            final success = await _notificationService.markAsRead(notificacion['id']);
                            if (success) {
                              setState(() {
                                notificacion['leida'] = true;
                              });
                              await registrarAccion(
                                'Notificación leída',
                                'Usuario marcó como leída: ${notificacion['titulo']}',
                              );
                            }
                          }
                        },
                      ),
                    );
                  },
                ),
              );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }
}