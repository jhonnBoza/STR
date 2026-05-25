import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/destino.dart';
import '../../providers/app_providers.dart';
import '../../services/destino_service.dart';
import '../../services/viaje_service.dart';
import '../../utils/viaje_utils.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/design_widgets.dart';

class NuevoViajeScreen extends StatefulWidget {
  const NuevoViajeScreen({super.key});

  @override
  State<NuevoViajeScreen> createState() => _NuevoViajeScreenState();
}

class _NuevoViajeScreenState extends State<NuevoViajeScreen> {
  final _destinoService = DestinoService();

  List<Destino> _destinos = [];
  Destino? _destinoSeleccionado;
  int? _numeroViaje;
  bool _cargandoDestinos = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarDatos());
  }

  Future<void> _cargarDatos() async {
    final sesion = context.read<AuthProvider>().sesion!;
    final viajeProvider = context.read<ViajeProvider>();
    await viajeProvider.cargarDatos(sesion.camion.id);
    final numero = viajeProvider.viajeActivo != null
        ? 0
        : await ViajeService().obtenerSiguienteNumeroViaje(
            sesion.camion.id,
            DateTime.now(),
          );
    final destinos = await _destinoService.obtenerPorItem(sesion.camion.item);
    if (mounted) {
      setState(() {
        _numeroViaje = numero;
        _destinos = destinos;
        _cargandoDestinos = false;
      });
    }
  }

  Future<void> _iniciarViaje() async {
    if (_destinoSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Seleccione un destino'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final viajes = context.read<ViajeProvider>();
    viajes.limpiarMensajes();

    final exito = await viajes.iniciarViaje(
      sesion: auth.sesion!,
      destino: _destinoSeleccionado!.nombre,
    );

    if (!mounted) return;
    if (exito) {
      context.go('/viaje-activo');
    } else if (viajes.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viajes.error!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<AuthProvider>().sesion!;
    final viajes = context.watch<ViajeProvider>();
    final ahora = DateTime.now();
    final fechaStr = DateFormat('dd/MM/yyyy').format(ahora);
    final horaStr = DateFormat('HH:mm').format(ahora);
    final origen = ViajeUtils.origenPorItem(sesion.camion.item);

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: LoadingOverlay(
        cargando: viajes.cargando || _cargandoDestinos,
        child: Column(
          children: [
            DesignHeader(
              title: 'Nuevo Viaje',
              subtitle: 'Completa los datos para iniciar el registro',
              color: AppTheme.accentOrange,
              showBack: true,
              onBack: () => context.go('/'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Número de Viaje',
                            style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7FA),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_numeroViaje ?? '...'}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Se genera automáticamente · se reinicia cada día',
                            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FormCard(
                            padding: const EdgeInsets.all(14),
                            child: _CampoCompacto(
                              label: 'Fecha',
                              valor: fechaStr,
                              icon: Icons.calendar_today_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FormCard(
                            padding: const EdgeInsets.all(14),
                            child: _CampoCompacto(
                              label: 'Hora Inicio',
                              valor: horaStr,
                              icon: Icons.schedule_outlined,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.circle, size: 10, color: AppTheme.successGreen),
                              const SizedBox(width: 6),
                              const Text('Origen', style: TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            origen,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Asignado según tu ítem',
                            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.circle, size: 10, color: AppTheme.errorRed),
                              const SizedBox(width: 6),
                              const Text('Destino', style: TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<Destino>(
                            value: _destinoSeleccionado,
                            decoration: const InputDecoration(
                              hintText: 'Seleccionar destino...',
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            isExpanded: true,
                            items: _destinos
                                .map((d) => DropdownMenuItem(value: d, child: Text(d.nombre)))
                                .toList(),
                            onChanged: (d) => setState(() => _destinoSeleccionado = d),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const InfoTipBox(
                      text:
                          'Podrás agregar fotos una vez iniciado el viaje. '
                          'Se requieren 2 fotos obligatorias para finalizar.',
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: viajes.cargando ? null : _iniciarViaje,
                      child: const Text('Iniciar Viaje'),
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

class _CampoCompacto extends StatelessWidget {
  const _CampoCompacto({
    required this.label,
    required this.valor,
    required this.icon,
  });

  final String label;
  final String valor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppTheme.textSecondary),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ],
        ),
        const SizedBox(height: 8),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ],
    );
  }
}
