import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/app_providers.dart';
import '../../utils/viaje_utils.dart';
import '../../widgets/design_widgets.dart';

class DetalleViajeScreen extends StatelessWidget {
  const DetalleViajeScreen({super.key, required this.viajeId});

  final String viajeId;

  @override
  Widget build(BuildContext context) {
    final viajes = context.watch<ViajeProvider>();
    final matches = viajes.historial.where((v) => v.id == viajeId);
    final viaje = matches.isEmpty ? null : matches.first;

    if (viaje == null) {
      return ColoredBox(
        color: AppTheme.surfaceLight,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Viaje no encontrado'),
              const SizedBox(height: 12),
              TextButton(onPressed: () => context.go('/historial'), child: const Text('Volver')),
            ],
          ),
        ),
      );
    }

    final codigo = ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha);
    final fecha = DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es_PE').format(viaje.fecha);
    final horaInicio = DateFormat('HH:mm').format(viaje.horaInicio);
    final horaFin = viaje.horaFin != null ? DateFormat('HH:mm').format(viaje.horaFin!) : '--:--';

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: Column(
        children: [
          DesignHeader(
            title: codigo,
            subtitle: 'Detalles del viaje',
            showBack: true,
            onBack: () => context.go('/historial'),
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
                          'Información General',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        _InfoRow(icon: Icons.calendar_today_outlined, label: 'Fecha', value: fecha),
                        _InfoRow(
                          icon: Icons.circle,
                          iconColor: AppTheme.successGreen,
                          label: 'Origen',
                          value: viaje.origen,
                        ),
                        _InfoRow(
                          icon: Icons.circle,
                          iconColor: AppTheme.errorRed,
                          label: 'Destino',
                          value: viaje.destino,
                        ),
                        _InfoRow(
                          icon: Icons.schedule_outlined,
                          label: 'Horario',
                          value: '$horaInicio – $horaFin',
                          subtitle: 'Duración total del viaje',
                        ),
                        _InfoRow(icon: Icons.person_outline, label: 'Chofer', value: viaje.choferNombre),
                        if (viaje.ayudanteNombre != null)
                          _InfoRow(
                            icon: Icons.engineering_outlined,
                            label: 'Ayudante',
                            value: viaje.ayudanteNombre!,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FormCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Evidencias Fotográficas',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${viaje.cantidadFotos} fotos',
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _EvidenciaThumb(
                                label: 'Llenado',
                                ok: viaje.tieneFotoLlenado,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _EvidenciaThumb(
                                label: 'Conformidad',
                                ok: viaje.tieneFotoConformidad,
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.subtitle,
  });

  final IconData icon;
  final Color? iconColor;
  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor ?? AppTheme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EvidenciaThumb extends StatelessWidget {
  const _EvidenciaThumb({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: Container(
            decoration: BoxDecoration(
              color: ok ? AppTheme.primaryBlue.withValues(alpha: 0.08) : AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            child: Icon(
              ok ? Icons.image_outlined : Icons.photo_camera_outlined,
              size: 36,
              color: ok ? AppTheme.primaryBlue : AppTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
