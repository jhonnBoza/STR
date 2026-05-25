import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/supabase_config.dart';
import '../../config/theme.dart';
import '../../models/personal.dart';
import '../../providers/app_providers.dart';
import '../../services/demo_data.dart';
import '../../utils/placa_utils.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/design_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _placaController = TextEditingController();
  RolPersonal _rol = RolPersonal.chofer;

  @override
  void initState() {
    super.initState();
    _placaController.text = DemoCuenta.placa;
  }

  @override
  void dispose() {
    _placaController.dispose();
    super.dispose();
  }

  Future<void> _enviarCodigo() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    auth.limpiarError();

    final ok = await auth.enviarOtpPorPlaca(
      placa: _placaController.text,
      rol: _rol,
    );

    if (!mounted) return;
    if (ok) {
      final telefono = auth.telefonoPendiente ?? '';
      context.push('/otp', extra: {
        'placa': _placaController.text,
        'telefono': telefono,
        'rol': _rol,
        'esRegistro': false,
      });
    } else if (auth.error != null) {
      _mostrarError(auth.error!);
    }
  }

  Future<void> _continuarRapido() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.loginRapido(placa: _placaController.text, rol: _rol);
    if (!mounted) return;
    if (ok) {
      context.go('/');
    } else {
      await _enviarCodigo();
    }
  }

  Future<void> _entrarDemo() async {
    final auth = context.read<AuthProvider>();
    auth.limpiarError();
    final ok = await auth.loginDemo(rol: _rol);
    if (!mounted) return;
    if (ok) {
      final sesion = auth.sesion!;
      context.read<ViajeProvider>().reset();
      await context.read<ViajeProvider>().cargarDatos(sesion.camion.id);
      await context.read<UnidadProvider>().cargarEstado(sesion.camion.id);
      if (mounted) context.go('/');
    } else if (auth.error != null) {
      _mostrarError(auth.error!);
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppTheme.errorRed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A237E), Color(0xFF3F51B5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LoadingOverlay(
            cargando: auth.cargando,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const AppLogo(light: true),
                  const SizedBox(height: 36),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Bienvenido',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Ingresa la placa de tu unidad asignada',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'PLACA DEL CAMIÓN',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _placaController,
                            inputFormatters: [PlacaInputFormatter()],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 6,
                            ),
                            textCapitalization: TextCapitalization.characters,
                            decoration: InputDecoration(
                              hintText: PlacaUtils.formatearDisplay(DemoCuenta.placa),
                              filled: true,
                              fillColor: const Color(0xFFF5F7FA),
                            ),
                            validator: PlacaUtils.validar,
                            onChanged: (_) => setState(() {}),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Solo 6 caracteres · mayúsculas automáticas',
                            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 24),
                          RolSelector(
                            rol: _rol,
                            onChanged: (r) => setState(() => _rol = r),
                          ),
                          const SizedBox(height: 28),
                          ElevatedButton(
                            onPressed: auth.cargando ? null : _continuarRapido,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Enviar código'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded, size: 20),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Se enviará un código a tu celular registrado',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary.withValues(alpha: 0.9)),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () => context.push('/registro'),
                            child: const Text('¿Primera vez? Registrarse'),
                          ),
                          if (SupabaseConfig.demoMode) ...[
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: auth.cargando ? null : _entrarDemo,
                              icon: const Icon(Icons.bolt_rounded),
                              label: Text('Entrar como ${DemoCuenta.nombreChofer} (demo)'),
                            ),
                            const _DemoInfo(),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoInfo extends StatelessWidget {
  const _DemoInfo();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.15)),
      ),
      child: Text(
        'Cuenta demo lista\n'
        'Placa: ${DemoCuenta.placa} · Rol: Chofer\n'
        '${DemoCuenta.nombreChofer} · OTP: ${DemoCuenta.otp}\n'
        'También: AXT700 (Juan Pérez)',
        style: const TextStyle(fontSize: 12, height: 1.5),
      ),
    );
  }
}
