import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/personal.dart';
import '../../models/unidad.dart';
import '../../models/viaje.dart';
import '../../providers/app_providers.dart';
import '../../utils/viaje_utils.dart';
import '../../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final sesion = context.read<AuthProvider>().sesion;
    if (sesion == null) return;
    await context.read<ViajeProvider>().cargarDatos(sesion.camion.id);
    await context.read<UnidadProvider>().cargarEstado(sesion.camion.id);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final viajes = context.watch<ViajeProvider>();
    final unidad = context.watch<UnidadProvider>();
    final sesion = auth.sesion!;
    final hoy = DateFormat('d MMM. yyyy', 'es_PE').format(DateTime.now());

    final completados = viajes.historial.where((v) => v.estado == EstadoViaje.completado).length;
    final fotosTotal = viajes.historial.fold<int>(0, (s, v) => s + v.cantidadFotos);

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: RefreshIndicator(
        onRefresh: _cargar,
        child: LoadingOverlay(
          cargando: viajes.cargando && viajes.historial.isEmpty,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _HomeHeader(
                  sesion: sesion,
                  fecha: hoy,
                  estadoUnidad: unidad.estado,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (viajes.viajeActivo != null)
                      _ViajeActivoCard(viaje: viajes.viajeActivo!)
                    else
                      _SinViajeCard(onNuevo: () => context.go('/nuevo-viaje')),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            valor: '$completados',
                            label: 'Completados',
                            icon: Icons.check_circle_outline,
                            color: AppTheme.successGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            valor: '${viajes.viajesHoy.length}',
                            label: 'Hoy',
                            icon: Icons.show_chart_rounded,
                            color: AppTheme.errorRed,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            valor: '$fotosTotal',
                            label: 'Fotos',
                            icon: Icons.photo_camera_outlined,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text(
                          'Viajes Recientes',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => context.go('/historial'),
                          child: const Text('Ver todos →'),
                        ),
                      ],
                    ),
                    if (viajes.historial.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Aún no hay viajes registrados',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      ...viajes.historial.take(3).map(
                            (v) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _ViajeRecienteCard(
                                viaje: v,
                                onTap: () => context.go('/viaje-detalle/${v.id}'),
                              ),
                            ),
                          ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.sesion,
    required this.fecha,
    required this.estadoUnidad,
  });

  final SesionUsuario sesion;
  final String fecha;
  final EstadoUnidad estadoUnidad;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenido de nuevo',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          sesion.personal.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${sesion.personal.rol.label} · $fecha',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  AvatarIniciales(nombre: sesion.personal.nombre, size: 52),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'UNIDAD ASIGNADA',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.local_shipping_outlined, color: Colors.white, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                '${sesion.camion.placa} · Ítem ${sesion.camion.item}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: AppTheme.successGreen.withValues(alpha: 0.9)),
                        const SizedBox(width: 6),
                        Text(
                          estadoUnidad == EstadoUnidad.operativo ? 'En línea' : estadoUnidad.label,
                          style: const TextStyle(
                            color: AppTheme.successGreen,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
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
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.valor,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String valor;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            valor,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
          ),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _SinViajeCard extends StatelessWidget {
  const _SinViajeCard({required this.onNuevo});

  final VoidCallback onNuevo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.local_shipping_outlined, size: 40, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 16),
          const Text(
            'No hay viajes activos',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onNuevo,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Iniciar Nuevo Viaje'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViajeActivoCard extends StatelessWidget {
  const _ViajeActivoCard({required this.viaje});

  final Viaje viaje;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/viaje-activo'),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.accentOrange.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.navigation_rounded, color: AppTheme.accentOrange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text('${viaje.origen} → ${viaje.destino}'),
                ],
              ),
            ),
            const EstadoBadge(estado: 'En ruta'),
          ],
        ),
      ),
    );
  }
}

class _ViajeRecienteCard extends StatelessWidget {
  const _ViajeRecienteCard({required this.viaje, required this.onTap});

  final Viaje viaje;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('d/M').format(viaje.fecha);
    final horaInicio = DateFormat('HH:mm').format(viaje.horaInicio);
    final horaFin = viaje.horaFin != null ? DateFormat('HH:mm').format(viaje.horaFin!) : '--:--';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha)} · $fecha',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const Spacer(),
                EstadoBadge(estado: viaje.estado.label),
              ],
            ),
            const SizedBox(height: 10),
            RutaPuntos(origen: viaje.origen, destino: viaje.destino),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  '$horaInicio – $horaFin',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const Spacer(),
                Icon(Icons.photo_camera_outlined, size: 14, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text('${viaje.cantidadFotos}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
