import 'dart:io';

import 'package:uuid/uuid.dart';

import '../config/supabase_config.dart';
import '../models/personal.dart';
import '../models/viaje.dart';
import '../utils/viaje_utils.dart';
import 'demo_data.dart';

class ViajeService {
  static final ViajeService instance = ViajeService._();
  ViajeService._();
  factory ViajeService() => instance;

  final _uuid = const Uuid();
  final List<Viaje> _viajesDemo = _buildViajesDemo();

  static List<Viaje> _buildViajesDemo() => DemoData.viajesHistorialDemo();

  Future<int> obtenerSiguienteNumeroViaje(String camionId, DateTime fecha) async {
    if (SupabaseConfig.demoMode) {
      final fechaStr = _fechaKey(fecha);
      final viajesHoy = _viajesDemo.where(
        (v) => v.camionId == camionId && _fechaKey(v.fecha) == fechaStr,
      );
      if (viajesHoy.isEmpty) return 1;
      return viajesHoy.map((v) => v.numeroViaje).reduce((a, b) => a > b ? a : b) + 1;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  Future<Viaje> iniciarViaje({
    required SesionUsuario sesion,
    required String destino,
    String? observaciones,
  }) async {
    final ahora = DateTime.now();
    final numeroViaje = await obtenerSiguienteNumeroViaje(sesion.camion.id, ahora);
    final origen = ViajeUtils.origenPorItem(sesion.camion.item);

    final viaje = Viaje(
      id: _uuid.v4(),
      camionId: sesion.camion.id,
      placa: sesion.camion.placa,
      numeroViaje: numeroViaje,
      fecha: DateTime(ahora.year, ahora.month, ahora.day),
      item: sesion.camion.item,
      origen: origen,
      destino: destino.trim(),
      horaInicio: ahora,
      estado: EstadoViaje.enCurso,
      choferNombre: sesion.personal.rol == RolPersonal.chofer
          ? sesion.personal.nombre
          : _obtenerNombreCompanero(sesion, RolPersonal.chofer),
      ayudanteNombre: sesion.personal.rol == RolPersonal.ayudante
          ? sesion.personal.nombre
          : _obtenerNombreCompanero(sesion, RolPersonal.ayudante),
      observaciones: observaciones?.trim(),
      iniciadoPorRol: sesion.personal.rol,
      iniciadoPorNombre: sesion.personal.nombre,
    );

    if (SupabaseConfig.demoMode) {
      _viajesDemo.insert(0, viaje);
      return viaje;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  String _obtenerNombreCompanero(SesionUsuario sesion, RolPersonal rol) {
    final companero = DemoData.personal.where(
      (p) => p.camionId == sesion.camion.id && p.rol == rol,
    );
    return companero.isNotEmpty ? companero.first.nombre : 'Sin asignar';
  }

  Future<Viaje> actualizarEvidencia({
    required String viajeId,
    required TipoEvidencia tipo,
    required String url,
  }) async {
    if (SupabaseConfig.demoMode) {
      final index = _viajesDemo.indexWhere((v) => v.id == viajeId);
      if (index == -1) throw ViajeException('Viaje no encontrado');

      final viaje = _viajesDemo[index];
      final actualizado = tipo == TipoEvidencia.llenado
          ? viaje.copyWith(fotoLlenadoUrl: url)
          : viaje.copyWith(fotoConformidadUrl: url);

      _viajesDemo[index] = actualizado;
      return actualizado;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  Future<Viaje> actualizarConformidad({
    required String viajeId,
    required bool sinConformidadFirmada,
    String? justificacion,
  }) async {
    if (SupabaseConfig.demoMode) {
      final index = _viajesDemo.indexWhere((v) => v.id == viajeId);
      if (index == -1) throw ViajeException('Viaje no encontrado');

      final actualizado = _viajesDemo[index].copyWith(
        sinConformidadFirmada: sinConformidadFirmada,
        justificacionConformidad: justificacion?.trim(),
      );
      _viajesDemo[index] = actualizado;
      return actualizado;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  Future<Viaje> finalizarViaje(String viajeId) async {
    if (SupabaseConfig.demoMode) {
      final index = _viajesDemo.indexWhere((v) => v.id == viajeId);
      if (index == -1) throw ViajeException('Viaje no encontrado');

      final viaje = _viajesDemo[index];
      if (!viaje.puedeFinalizar) {
        var msg = 'Complete las evidencias obligatorias:\n• Foto del llenado del tanque';
        if (!viaje.tieneFotoConformidad) {
          msg += '\n• Foto de conformidad o entrega';
        } else if (viaje.sinConformidadFirmada &&
            (viaje.justificacionConformidad == null ||
                viaje.justificacionConformidad!.trim().isEmpty)) {
          msg += '\n• Justificación por hoja no firmada';
        }
        throw ViajeException(msg);
      }

      final actualizado = viaje.copyWith(
        horaFin: DateTime.now(),
        estado: EstadoViaje.completado,
      );
      _viajesDemo[index] = actualizado;
      return actualizado;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  Future<List<Viaje>> obtenerViajesCamion(String camionId, {DateTime? fecha}) async {
    if (SupabaseConfig.demoMode) {
      var lista = _viajesDemo.where((v) => v.camionId == camionId).toList();
      if (fecha != null) {
        final key = _fechaKey(fecha);
        lista = lista.where((v) => _fechaKey(v.fecha) == key).toList();
      }
      lista.sort((a, b) => b.horaInicio.compareTo(a.horaInicio));
      return lista;
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  List<Viaje> obtenerTodasLasFotos(String camionId) {
    return _viajesDemo
        .where((v) =>
            v.camionId == camionId &&
            (v.tieneFotoLlenado || v.tieneFotoConformidad))
        .toList()
      ..sort((a, b) => b.horaInicio.compareTo(a.horaInicio));
  }

  Future<Viaje?> obtenerViajeActivo(String camionId) async {
    if (SupabaseConfig.demoMode) {
      try {
        return _viajesDemo.firstWhere(
          (v) => v.camionId == camionId && v.estado == EstadoViaje.enCurso,
        );
      } catch (_) {
        return null;
      }
    }
    throw UnimplementedError('Configure Supabase para producción');
  }

  String _fechaKey(DateTime fecha) =>
      '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
}

enum TipoEvidencia { llenado, conformidad }

class ViajeException implements Exception {
  ViajeException(this.message);
  final String message;

  @override
  String toString() => message;
}

class StorageService {
  /// Estructura: evidencias-viajes/{PLACA}/{YYYY-MM-DD}/viaje-{N}/{tipo}.jpg
  Future<String> subirEvidencia({
    required File archivo,
    required String placa,
    required DateTime fecha,
    required int numeroViaje,
    required TipoEvidencia tipo,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (SupabaseConfig.demoMode) {
      final tipoStr = tipo == TipoEvidencia.llenado ? 'llenado' : 'conformidad';
      final fechaStr =
          '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
      return 'evidencias-viajes/$placa/$fechaStr/viaje-$numeroViaje/$tipoStr.jpg';
    }
    throw UnimplementedError('Configure Supabase Storage para producción');
  }
}
