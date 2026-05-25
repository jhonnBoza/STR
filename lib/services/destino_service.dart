import '../config/supabase_config.dart';
import '../models/destino.dart';

class DestinoService {
  static final _destinosDemo = <Destino>[
    // Ítem 9 - Huanta / SJL
    const Destino(id: 'd9-01', item: 9, nombre: 'AA.HH. Los Pinos - Huanta'),
    const Destino(id: 'd9-02', item: 9, nombre: 'AA.HH. San Carlos - Huanta'),
    const Destino(id: 'd9-03', item: 9, nombre: 'AA.HH. El Progresso - Huanta'),
    const Destino(id: 'd9-04', item: 9, nombre: 'AA.HH. Vista Alegre - Huanta'),
    const Destino(id: 'd9-05', item: 9, nombre: 'AA.HH. Santa Rosa - Huanta'),
    const Destino(id: 'd9-06', item: 9, nombre: 'AA.HH. Las Flores - Huanta'),
    const Destino(id: 'd9-07', item: 9, nombre: 'AA.HH. San Martín - Huanta'),
    const Destino(id: 'd9-08', item: 9, nombre: 'AA.HH. Los Laureles - Huanta'),
    const Destino(id: 'd9-09', item: 9, nombre: 'AA.HH. Primavera - Huanta'),
    const Destino(id: 'd9-10', item: 9, nombre: 'AA.HH. San Juan - Huanta'),
    const Destino(id: 'd9-11', item: 9, nombre: 'AA.HH. Los Olivos - Huanta'),
    // Ítem 10 - CR27 La Molina
    const Destino(id: 'd10-01', item: 10, nombre: 'AA.HH. Musa I - La Molina'),
    const Destino(id: 'd10-02', item: 10, nombre: 'AA.HH. Musa II - La Molina'),
    const Destino(id: 'd10-03', item: 10, nombre: 'AA.HH. Musa III - La Molina'),
    const Destino(id: 'd10-04', item: 10, nombre: 'AA.HH. CR27 Sector A - La Molina'),
    const Destino(id: 'd10-05', item: 10, nombre: 'AA.HH. CR27 Sector B - La Molina'),
    const Destino(id: 'd10-06', item: 10, nombre: 'AA.HH. Villa Musa - La Molina'),
    const Destino(id: 'd10-07', item: 10, nombre: 'AA.HH. San Silvestre - La Molina'),
    const Destino(id: 'd10-08', item: 10, nombre: 'AA.HH. Los Jardines - La Molina'),
    const Destino(id: 'd10-09', item: 10, nombre: 'AA.HH. Las Palmeras - La Molina'),
    const Destino(id: 'd10-10', item: 10, nombre: 'AA.HH. El Mirador - La Molina'),
    const Destino(id: 'd10-11', item: 10, nombre: 'AA.HH. Santa Anita Alta - La Molina'),
  ];

  Future<List<Destino>> obtenerPorItem(int item) async {
    if (SupabaseConfig.demoMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return _destinosDemo.where((d) => d.item == item && d.activo).toList()
        ..sort((a, b) => a.nombre.compareTo(b.nombre));
    }
    throw UnimplementedError('Configure Supabase para destinos');
  }

  Future<List<Destino>> buscarPorItem(int item, String query) async {
    final lista = await obtenerPorItem(item);
    if (query.trim().isEmpty) return lista;
    final q = query.toLowerCase();
    return lista.where((d) => d.nombre.toLowerCase().contains(q)).toList();
  }
}
