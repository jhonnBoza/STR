import 'package:flutter/material.dart';

import '../config/theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 72,
    this.light = false,
    this.showSubtitle = true,
  });

  final double size;
  final bool light;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final titleColor = light ? Colors.white : AppTheme.textPrimary;
    final subtitleColor = light ? Colors.white70 : AppTheme.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: light ? Colors.white.withValues(alpha: 0.15) : AppTheme.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(size * 0.22),
          ),
          child: Icon(
            Icons.local_shipping_outlined,
            size: size * 0.45,
            color: light ? Colors.white : AppTheme.primaryBlue,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 16),
          Text(
            AppConstants.appNombre,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: titleColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.appSubtitulo,
            style: TextStyle(fontSize: 14, color: subtitleColor),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip({
    super.key,
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppTheme.primaryBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: chipColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: chipColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: chipColor),
          ),
        ],
      ),
    );
  }
}

class EstadoBadge extends StatelessWidget {
  const EstadoBadge({super.key, required this.estado});

  final String estado;

  Color get _color {
    switch (estado.toLowerCase()) {
      case 'completado':
        return AppTheme.successGreen;
      case 'en curso':
      case 'en_curso':
      case 'en ruta':
        return AppTheme.accentOrange;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: _color),
          const SizedBox(width: 6),
          Text(
            estado,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _color),
          ),
        ],
      ),
    );
  }
}

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key, required this.cargando, required this.child});

  final bool cargando;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (cargando)
          Container(
            color: Colors.black26,
            child: const Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Procesando...'),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class AvatarIniciales extends StatelessWidget {
  const AvatarIniciales({
    super.key,
    required this.nombre,
    this.size = 48,
    this.rounded = true,
  });

  final String nombre;
  final double size;
  final bool rounded;

  String get _iniciales {
    final partes = nombre.trim().split(' ');
    if (partes.length >= 2) {
      return '${partes.first[0]}${partes[1][0]}'.toUpperCase();
    }
    return nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(rounded ? size * 0.28 : 12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      alignment: Alignment.center,
      child: Text(
        _iniciales,
        style: TextStyle(
          color: AppTheme.primaryBlue,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.32,
        ),
      ),
    );
  }
}

class RutaPuntos extends StatelessWidget {
  const RutaPuntos({super.key, required this.origen, required this.destino});

  final String origen;
  final String destino;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.circle, size: 10, color: AppTheme.successGreen),
            const SizedBox(width: 8),
            Expanded(child: Text(origen, style: const TextStyle(fontSize: 14))),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.circle, size: 10, color: AppTheme.errorRed),
            const SizedBox(width: 8),
            Expanded(child: Text(destino, style: const TextStyle(fontSize: 14))),
          ],
        ),
      ],
    );
  }
}
