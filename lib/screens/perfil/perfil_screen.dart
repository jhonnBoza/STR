import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/unidad.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/design_widgets.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final unidad = context.watch<UnidadProvider>();
    final viajes = context.watch<ViajeProvider>();
    final sesion = auth.sesion!;

    final totalViajes = viajes.historial.length;
    final totalFotos = viajes.historial.fold<int>(0, (s, v) => s + v.cantidadFotos);
    const diasActivo = 12;

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: Column(
        children: [
          DesignHeader(
            title: 'Mi Perfil',
            subtitle: AppConstants.empresaNombre,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Transform.translate(
                    offset: const Offset(0, -8),
                    child: FormCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          AvatarIniciales(nombre: sesion.personal.nombre, size: 56),
                          const SizedBox(height: 12),
                          Text(
                            sesion.personal.nombre,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                          Text(
                            '${sesion.personal.rol.label} · Ítem ${sesion.camion.item}',
                            style: const TextStyle(color: AppTheme.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.local_shipping_outlined, size: 16, color: AppTheme.primaryBlue),
                                const SizedBox(width: 6),
                                Text(
                                  sesion.camion.placa,
                                  style: const TextStyle(
                                    color: AppTheme.primaryBlue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              _StatCol(valor: '$totalViajes', label: 'Viajes'),
                              _StatCol(valor: '$totalFotos', label: 'Fotos'),
                              _StatCol(valor: '$diasActivo', label: 'Días'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  FormCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estado de la cisterna',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Se actualiza al inicio del turno',
                          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _EstadoToggle(
                                label: 'Operativo',
                                icon: Icons.check_circle_outline,
                                selected: unidad.estado == EstadoUnidad.operativo,
                                color: AppTheme.successGreen,
                                onTap: unidad.cargando
                                    ? null
                                    : () => context
                                        .read<UnidadProvider>()
                                        .actualizarEstado(sesion.camion.id, EstadoUnidad.operativo),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _EstadoToggle(
                                label: 'Detenido / Falla',
                                icon: Icons.build_outlined,
                                selected: unidad.estado != EstadoUnidad.operativo,
                                color: AppTheme.textSecondary,
                                onTap: unidad.cargando
                                    ? null
                                    : () => context
                                        .read<UnidadProvider>()
                                        .actualizarEstado(sesion.camion.id, EstadoUnidad.falla),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FormCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _MenuTile(icon: Icons.settings_outlined, color: Colors.purple, label: 'Permisos de la app'),
                        const Divider(height: 1),
                        _MenuTile(icon: Icons.notifications_outlined, color: Colors.amber, label: 'Notificaciones'),
                        const Divider(height: 1),
                        _MenuTile(icon: Icons.shield_outlined, color: AppTheme.successGreen, label: 'Privacidad y seguridad'),
                        const Divider(height: 1),
                        _MenuTile(icon: Icons.help_outline, color: AppTheme.primaryBlue, label: 'Ayuda y soporte'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Cerrar sesión'),
                            content: const Text('¿Desea cerrar sesión en este dispositivo?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                              ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cerrar sesión')),
                            ],
                          ),
                        );
                        if (confirm == true && context.mounted) {
                          context.read<ViajeProvider>().reset();
                          await auth.logout();
                          if (context.mounted) context.go('/login');
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
                      child: const Text('Cerrar sesión'),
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

class _StatCol extends StatelessWidget {
  const _StatCol({required this.valor, required this.label});

  final String valor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(valor, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _EstadoToggle extends StatelessWidget {
  const _EstadoToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppTheme.cardBorder,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : AppTheme.textSecondary, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: selected ? color : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.color, required this.label});

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
      onTap: () {},
    );
  }
}
