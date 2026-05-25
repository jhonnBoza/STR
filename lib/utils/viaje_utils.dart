import 'package:intl/intl.dart';

import '../config/theme.dart';

class ViajeUtils {
  static String origenPorItem(int item) {
    switch (item) {
      case 10:
        return 'Surtidor 27 Musa, La Molina';
      case 9:
      default:
        return 'Surtidor Huanta';
    }
  }

  static String codigoViaje(int numeroViaje, DateTime fecha) {
    return 'TSR-${fecha.year}-${numeroViaje.toString().padLeft(3, '0')}';
  }

  static String etiquetaViaje(int numeroViaje, DateTime fecha) {
    final ordinales = {
      1: 'Primer',
      2: 'Segundo',
      3: 'Tercer',
      4: 'Cuarto',
      5: 'Quinto',
      6: 'Sexto',
      7: 'Séptimo',
      8: 'Octavo',
      9: 'Noveno',
      10: 'Décimo',
    };
    final prefijo = ordinales[numeroViaje] ?? 'Viaje $numeroViaje';
    final fechaStr = DateFormat('dd/MM').format(fecha);
    return '$prefijo Viaje - $fechaStr';
  }

  static String sectorPorItem(int item) {
    return AppConstants.sectoresPorItem[item] ?? 'Sector no definido';
  }
}

enum FiltroPeriodo { todos, hoy, semana, mes }

extension FiltroPeriodoExtension on FiltroPeriodo {
  String get label {
    switch (this) {
      case FiltroPeriodo.todos:
        return 'Todos';
      case FiltroPeriodo.hoy:
        return 'Hoy';
      case FiltroPeriodo.semana:
        return 'Esta semana';
      case FiltroPeriodo.mes:
        return 'Este mes';
    }
  }
}
