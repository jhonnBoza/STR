import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/app_providers.dart';
import '../../services/viaje_service.dart';
import '../../utils/viaje_utils.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/viaje_widgets.dart';

class ViajeActivoScreen extends StatefulWidget {
  const ViajeActivoScreen({super.key});

  @override
  State<ViajeActivoScreen> createState() => _ViajeActivoScreenState();
}

class _ViajeActivoScreenState extends State<ViajeActivoScreen> {
  final _picker = ImagePicker();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sesion = context.read<AuthProvider>().sesion;
      if (sesion != null) {
        context.read<ViajeProvider>().cargarDatos(sesion.camion.id);
      }
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _capturarFoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galería'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    final viaje = context.read<ViajeProvider>().viajeActivo;
    if (viaje == null) return;

    final tipo = !viaje.tieneFotoLlenado
        ? TipoEvidencia.llenado
        : TipoEvidencia.conformidad;

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    final viajes = context.read<ViajeProvider>();
    final exito = await viajes.subirEvidencia(
      archivo: File(picked.path),
      tipo: tipo,
    );
    if (!mounted) return;
    if (exito) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viajes.mensajeExito ?? 'Foto registrada'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
    }
  }

  Future<void> _finalizar() async {
    final viajes = context.read<ViajeProvider>();
    final viaje = viajes.viajeActivo;
    if (viaje == null || !viaje.puedeFinalizar) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complete las 2 fotos obligatorias antes de finalizar'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Finalizar viaje'),
        content: Text('¿Finalizar ${ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Finalizar')),
        ],
      ),
    );

    if (confirm != true || !mounted) return;
    final exito = await viajes.finalizarViaje();
    if (!mounted) return;
    if (exito) {
      context.go('/');
    } else if (viajes.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viajes.error!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  String _duracion(ViajeProvider viajes) {
    final viaje = viajes.viajeActivo;
    if (viaje == null) return '00:00:00';
    final diff = DateTime.now().difference(viaje.horaInicio);
    final h = diff.inHours.toString().padLeft(2, '0');
    final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final viajes = context.watch<ViajeProvider>();
    final viaje = viajes.viajeActivo;

    if (viaje == null) {
      return ColoredBox(
        color: AppTheme.surfaceLight,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('No hay viaje activo'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/nuevo-viaje'),
                child: const Text('Iniciar nuevo viaje'),
              ),
            ],
          ),
        ),
      );
    }

    final hora = DateFormat('HH:mm').format(viaje.horaInicio);
    final codigo = ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha);

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: LoadingOverlay(
        cargando: viajes.cargando,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        MapaViajeWidget(
                          origen: viaje.origen,
                          destino: viaje.destino,
                        ),
                        Positioned(
                          top: 16,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle, size: 8, color: AppTheme.successGreen),
                                  SizedBox(width: 6),
                                  Text(
                                    'En ruta',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              codigo,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${viaje.origen} → ${viaje.destino}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _InfoStat(label: 'Inicio', value: hora),
                              _InfoStat(label: 'Timer', value: _duracion(viajes)),
                              _InfoStat(label: 'Fotos', value: '${viaje.cantidadFotos}'),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Evidencias (${viaje.cantidadFotos})',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _capturarFoto,
                                  icon: const Icon(Icons.photo_camera_outlined),
                                  label: const Text('Tomar foto'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: viaje.puedeFinalizar ? _finalizar : _finalizar,
                                  icon: const Icon(Icons.stop_rounded),
                                  label: const Text('Finalizar viaje'),
                                ),
                              ),
                            ],
                          ),
                        ],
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

class _InfoStat extends StatelessWidget {
  const _InfoStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        ],
      ),
    );
  }
}
