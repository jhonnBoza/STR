import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/supabase_config.dart';
import '../../config/theme.dart';
import '../../models/personal.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/design_widgets.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.params});

  final Map<String, dynamic> params;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  Timer? _timer;
  int _segundosRestantes = 270;

  String get placa => widget.params['placa'] as String;
  String get telefono => widget.params['telefono'] as String;
  RolPersonal get rol => widget.params['rol'] as RolPersonal;
  bool get esRegistro => widget.params['esRegistro'] as bool? ?? false;
  String? get nombre => widget.params['nombre'] as String?;

  String get _telefonoEnmascarado {
    if (telefono.length < 3) return '+51 $telefono';
    final visible = telefono.substring(telefono.length - 3);
    return '+51 9** *** $visible';
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_segundosRestantes > 0) {
        setState(() => _segundosRestantes--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  String get _timerText {
    final m = _segundosRestantes ~/ 60;
    final s = _segundosRestantes % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Future<void> _verificar() async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingrese el código de 6 dígitos'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.verificarOtp(
      placa: placa,
      telefono: telefono,
      otp: _otpController.text,
      rol: rol,
      nombre: nombre,
      esRegistro: esRegistro,
    );

    if (!mounted) return;
    if (ok) {
      context.read<ViajeProvider>().reset();
      final sesion = auth.sesion!;
      await context.read<ViajeProvider>().cargarDatos(sesion.camion.id);
      await context.read<UnidadProvider>().cargarEstado(sesion.camion.id);
      if (mounted) context.go('/');
    } else if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  Future<void> _reenviar() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.enviarOtpPorPlaca(
      placa: placa,
      rol: rol,
      esRegistro: esRegistro,
      telefonoRegistro: esRegistro ? telefono : null,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _segundosRestantes = 270);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Código reenviado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: LoadingOverlay(
        cargando: auth.cargando,
        child: Column(
          children: [
            DesignHeader(
              title: 'Verificación',
              subtitle: 'Ingresa el código enviado a tu celular',
              showBack: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.phone_android, color: AppTheme.primaryBlue, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _telefonoEnmascarado,
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _timerText,
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.accentOrange,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'El código expira en 5 minutos',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(
                        counterText: '',
                        hintText: '• • • • • •',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    if (SupabaseConfig.demoMode)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Demo OTP: ${auth.otpDemo ?? '123456'}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                      ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _segundosRestantes == 0 ? _reenviar : null,
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                          children: [
                            const TextSpan(text: '¿No llegó el código? '),
                            TextSpan(
                              text: 'Reenviar',
                              style: TextStyle(
                                color: _segundosRestantes == 0
                                    ? AppTheme.primaryBlue
                                    : AppTheme.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: auth.cargando ? null : _verificar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7986CB),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('Verificar e ingresar'),
                          ],
                        ),
                      ),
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
