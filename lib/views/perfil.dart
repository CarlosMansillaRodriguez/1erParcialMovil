// views/perfil.dart - Actualizada
import 'package:flutter/material.dart';
import 'package:condominnium/services/profile_service.dart';
import 'package:condominnium/services/registersactions.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final ProfileService _profileService = ProfileService();
  Map<String, dynamic>? userProfile;
  Map<String, dynamic>? propietarioData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      await registrarAccion('Consulta perfil', 'Usuario consultó su perfil');
      
      final [profile, propietario] = await Future.wait([
        _profileService.getUserProfile(),
        _profileService.getPropietarioData(),
      ]);

      setState(() {
        userProfile = profile;
        propietarioData = propietario;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando perfil: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (userProfile == null) {
      return const Center(
        child: Text('Error cargando datos del perfil'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProfileData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Avatar y nombre
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.teal[900],
                    child: Text(
                      _getInitials(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getFullName(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    userProfile!['email'] ?? '',
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Información del usuario
          Card(
            child: Column(
              children: [
                const ListTile(
                  title: Text(
                    'Información Personal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  leading: Icon(Icons.person),
                ),
                const Divider(),
                _buildInfoTile('Email', userProfile!['email']),
                _buildInfoTile('Usuario', userProfile!['username']),
                _buildInfoTile('Nombre', userProfile!['first_name']),
                _buildInfoTile('Apellido', userProfile!['last_name']),
                _buildInfoTile('Estado', userProfile!['is_active'] == true ? 'Activo' : 'Inactivo'),
              ],
            ),
          ),

          if (propietarioData != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Column(
                children: [
                  const ListTile(
                    title: Text(
                      'Información de Propietario',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    leading: Icon(Icons.home),
                  ),
                  const Divider(),
                  _buildInfoTile('Teléfono', propietarioData!['telefono']),
                  _buildInfoTile('CI', propietarioData!['ci']),
                  _buildInfoTile('Fecha Registro', _formatDate(propietarioData!['fecha_registro'])),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Botones de acción
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit),
                  title: const Text('Editar Perfil'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    await registrarAccion('Acceso editar perfil', 'Usuario accedió a editar perfil');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Funcionalidad en desarrollo'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.lock),
                  title: const Text('Cambiar Contraseña'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    await registrarAccion('Acceso cambiar contraseña', 'Usuario accedió a cambiar contraseña');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Funcionalidad en desarrollo'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, dynamic value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value?.toString() ?? 'N/A'),
      dense: true,
    );
  }

  String _getFullName() {
    final firstName = userProfile!['first_name'] ?? '';
    final lastName = userProfile!['last_name'] ?? '';
    if (firstName.isEmpty && lastName.isEmpty) {
      return userProfile!['username'] ?? 'Usuario';
    }
    return '$firstName $lastName'.trim();
  }

  String _getInitials() {
    final firstName = userProfile!['first_name'] ?? '';
    final lastName = userProfile!['last_name'] ?? '';
    final username = userProfile!['username'] ?? 'U';
    
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    } else if (firstName.isNotEmpty) {
      return firstName.substring(0, 2).toUpperCase();
    } else {
      return username.substring(0, 1).toUpperCase();
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
  }