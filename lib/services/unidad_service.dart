import '../config/supabase_config.dart';
import '../models/unidad.dart';

class UnidadService {
  final Map<String, EstadoUnidad> _estadosDemo = {};

  Future<EstadoUnidad> obtenerEstado(String camionId) async {
    if (SupabaseConfig.demoMode) {
      return _estadosDemo[camionId] ?? EstadoUnidad.operativo;
    }
    throw UnimplementedError('Configure Supabase para estado de unidad');
  }

  Future<EstadoUnidad> actualizarEstado(String camionId, EstadoUnidad estado) async {
    if (SupabaseConfig.demoMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      _estadosDemo[camionId] = estado;
      return estado;
    }
    throw UnimplementedError('Configure Supabase para estado de unidad');
  }
}
