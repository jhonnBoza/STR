import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/personal.dart';
import '../../providers/app_providers.dart';
import '../../utils/placa_utils.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/design_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _placaController = TextEditingController();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  RolPersonal _rol = RolPersonal.chofer;

  @override
  void dispose() {
    _placaController.dispose();
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    auth.limpiarError();

    final ok = await auth.enviarOtpPorPlaca(
      placa: _placaController.text,
      telefonoRegistro: _telefonoController.text,
      rol: _rol,
      esRegistro: true,
    );

    if (!mounted) return;
    if (ok) {
      context.push('/otp', extra: {
        'placa': _placaController.text,
        'telefono': auth.telefonoPendiente ?? _telefonoController.text,
        'rol': _rol,
        'esRegistro': true,
        'nombre': _nombreController.text,
      });
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      backgroundColor: AppTheme.surfaceLight,
      body: LoadingOverlay(
        cargando: auth.cargando,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Registro de personal',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Cada placa tiene un chofer y un ayudante.',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _placaController,
                        inputFormatters: [PlacaInputFormatter()],
                        decoration: const InputDecoration(labelText: 'Placa asignada *'),
                        validator: PlacaUtils.validar,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(labelText: 'Nombre completo *'),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Ingrese su nombre' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _telefonoController,
                        decoration: const InputDecoration(
                          labelText: 'Celular *',
                          prefixText: '+51 ',
                        ),
                        keyboardType: TextInputType.phone,
                        maxLength: 9,
                        validator: TelefonoUtils.validar,
                      ),
                      const SizedBox(height: 20),
                      RolSelector(
                        rol: _rol,
                        onChanged: (r) => setState(() => _rol = r),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: auth.cargando ? null : _registrar,
                        child: const Text('Enviar código'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
