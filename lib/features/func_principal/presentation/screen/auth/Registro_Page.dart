import 'package:app_transporte/features/func_principal/presentation/bloc/bloc/linea_id_bloc.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _nombreController = TextEditingController();
  final _matriculaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _colorController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user != null) {
        // ✅ Redirige con BLoC al registro exitoso
        await Supabase.instance.client.from('conductores').insert({
          'id': user.id,
          'nombre': _nombreController.text.trim(),
          'matricula': _matriculaController.text.trim(),
          'modelo': _modeloController.text.trim(),
          'color': _colorController.text.trim(),
          'activo': true,
        });

        context.read<LineaIdBloc>().add(NavigateToLineaMapEvent(11, context));
      } else {
        _mostrarError('No se pudo registrar. Intenta más tarde.');
      }
    } on AuthException catch (e) {
      _mostrarError(e.message);
    } catch (_) {
      _mostrarError('Ocurrió un error inesperado.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Registro')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_add_alt_1,
                  size: 80,
                  color: theme.iconTheme.color,
                ),
                const SizedBox(height: 24),
                Text('Crear Cuenta', style: theme.textTheme.titleLarge),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Ingrese su correo';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value))
                      return 'Correo inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed:
                          () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Ingrese una contraseña';
                    if (value.length < 6)
                      return 'Debe tener al menos 6 caracteres';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Confirmar contraseña',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed:
                          () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Confirme su contraseña';
                    if (value != _passwordController.text)
                      return 'Las contraseñas no coinciden';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del conductor',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingrese el nombre'
                              : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _matriculaController,
                  decoration: const InputDecoration(
                    labelText: 'Matrícula del vehículo',
                    prefixIcon: Icon(Icons.directions_car),
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingrese la matrícula'
                              : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _modeloController,
                  decoration: const InputDecoration(
                    labelText: 'Modelo del vehículo',
                    prefixIcon: Icon(Icons.car_repair),
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingrese el modelo'
                              : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _colorController,
                  decoration: const InputDecoration(
                    labelText: 'Color del vehículo',
                    prefixIcon: Icon(Icons.color_lens),
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingrese el color'
                              : null,
                ),

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading ? null : _registrar,
                  child:
                      _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Registrarse'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nombreController.dispose();
    _matriculaController.dispose();
    _modeloController.dispose();
    _colorController.dispose();
    super.dispose();
  }
}
