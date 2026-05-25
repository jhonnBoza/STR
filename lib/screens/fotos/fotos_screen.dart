import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/viaje.dart';
import '../../providers/app_providers.dart';

class FotosScreen extends StatefulWidget {
  const FotosScreen({super.key});

  @override
  State<FotosScreen> createState() => _FotosScreenState();
}

class _FotosScreenState extends State<FotosScreen> {
  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<AuthProvider>().sesion!;
    final fotos = context.watch<ViajeProvider>().fotosCamion(sesion.camion.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis fotos')),
      backgroundColor: AppTheme.surfaceLight,
      body: fotos.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_library_outlined, size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 12),
                  Text('Aún no hay fotos registradas'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: fotos.length,
              itemBuilder: (context, index) => _FotoViajeCard(viaje: fotos[index]),
            ),
    );
  }
}

class _FotoViajeCard extends StatelessWidget {
  const _FotoViajeCard({required this.viaje});

  final Viaje viaje;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(viaje.etiqueta, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(viaje.destino, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            if (viaje.tieneFotoLlenado)
              _FotoItem(
                icon: Icons.water_drop,
                label: 'Llenado del tanque',
                path: viaje.fotoLlenadoUrl!,
              ),
            if (viaje.tieneFotoConformidad)
              _FotoItem(
                icon: Icons.description,
                label: 'Conformidad',
                path: viaje.fotoConformidadUrl!,
              ),
          ],
        ),
      ),
    );
  }
}

class _FotoItem extends StatelessWidget {
  const _FotoItem({
    required this.icon,
    required this.label,
    required this.path,
  });

  final IconData icon;
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryBlue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(
                  path,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AppTheme.successGreen, size: 20),
        ],
      ),
    );
  }
}
