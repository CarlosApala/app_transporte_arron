/* import 'package:app_transporte/presentation/component/dialog_utils.dart';
import 'package:app_transporte/services/location_service.dart';
import 'package:flutter/material.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  bool isSharingLocation = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil de Usuario')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: AssetImage(
                'assets/user.png',
              ), // reemplaza con NetworkImage si es dinámico
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  children: [
                    ProfileItem(
                      icon: Icons.person,
                      label: 'Nombre y Apellido',
                      value: 'Carlos Apala',
                    ),
                    const SizedBox(height: 16),
                    ProfileItem(
                      icon: Icons.phone,
                      label: 'Teléfono',
                      value: '+591 71234567',
                    ),
                    const SizedBox(height: 16),
                    ProfileItem(
                      icon: Icons.directions_car,
                      label: 'Matrícula Vehicular',
                      value: '1234-XYZ', // dejar en blanco si no aplica
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.location_on),
                            SizedBox(width: 8),
                            Text(
                              'Compartir ubicación',
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                        Switch(
                          value: isSharingLocation,
                          onChanged: (value) async {
                            if (value) {
                              final permitido =
                                  await LocationService.checkPermissions(
                                    context,
                                  );
                              if (permitido) {
                                setState(() {
                                  isSharingLocation = true;
                                });
                              } else {
                                DialogUtils.showCustomDialog(
                                  context: context,
                                  title: 'Permiso requerido',
                                  message:
                                      'Debes otorgar permiso de ubicación para compartir tu ubicación.',
                                  onConfirm: () {
                                    // Aquí podrías intentar reintentar o abrir ajustes si quieres.
                                  },
                                );
                              }
                            } else {
                              // Apagar el switch
                              setState(() {
                                isSharingLocation = false;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ProfileItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 14)),
              Text(
                value.isNotEmpty ? value : 'No disponible',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
 */