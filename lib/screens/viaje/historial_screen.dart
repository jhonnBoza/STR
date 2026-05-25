import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/viaje.dart';
import '../../providers/app_providers.dart';
import '../../utils/viaje_utils.dart';
import '../../widgets/common_widgets.dart';

class HistorialScreen extends StatefulWidget {
  const HistorialScreen({super.key});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  FiltroPeriodo _periodo = FiltroPeriodo.todos;
  final _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final sesion = context.read<AuthProvider>().sesion;
    if (sesion != null) {
      await context.read<ViajeProvider>().cargarDatos(sesion.camion.id);
    }
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viajes = context.watch<ViajeProvider>();
    final lista = viajes.filtrarHistorial(
      periodo: _periodo,
      busqueda: _busquedaController.text,
    );
    final completados =
        viajes.historial.where((v) => v.estado == EstadoViaje.completado).length;

    return ColoredBox(
      color: AppTheme.surfaceLight,
      child: Column(
        children: [
          Container(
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
                    const Text(
                      'Historial de Viajes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$completados viajes completados',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _busquedaController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Buscar por número de viaje...',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: FiltroPeriodo.values.map((p) {
                final selected = _periodo == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(p.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _periodo = p),
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.primaryBlue,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    showCheckmark: false,
                    side: BorderSide(color: selected ? AppTheme.primaryBlue : AppTheme.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: viajes.cargando
                ? const Center(child: CircularProgressIndicator())
                : lista.isEmpty
                    ? Center(
                        child: Text(
                          'No hay viajes para ${_periodo.label.toLowerCase()}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargar,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: lista.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ViajeHistorialCard(
                              viaje: lista[index],
                              onTap: () => context.go('/viaje-detalle/${lista[index].id}'),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _ViajeHistorialCard extends StatelessWidget {
  const _ViajeHistorialCard({required this.viaje, required this.onTap});

  final Viaje viaje;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fecha = DateFormat('EEE, d MMM. yyyy', 'es_PE').format(viaje.fecha);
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
                  ViajeUtils.codigoViaje(viaje.numeroViaje, viaje.fecha),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const Spacer(),
                EstadoBadge(estado: viaje.estado.label),
              ],
            ),
            const SizedBox(height: 4),
            Text(fecha, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 10),
            RutaPuntos(origen: viaje.origen, destino: viaje.destino),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.schedule, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '$horaInicio – $horaFin',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
                const Spacer(),
                const Icon(Icons.photo_camera_outlined, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text('${viaje.cantidadFotos}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
