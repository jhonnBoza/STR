import 'package:uuid/uuid.dart';

import '../models/personal.dart';
import '../models/viaje.dart';
import '../utils/placa_utils.dart';

/// Credenciales de la cuenta demo principal (coincide con los mockups).
class DemoCuenta {
  static const placa = 'BKY812';
  static const otp = DemoData.demoOtp;
  static const telefonoChofer = '987648471';
  static const telefonoAyudante = '912345678';
  static const nombreChofer = 'Carlos Méndez';
  static const nombreAyudante = 'Pedro López';
}

class DemoData {
  static final camiones = [
    const Camion(id: 'cam-001', placa: 'AXT700', item: 9),
    const Camion(id: 'cam-002', placa: DemoCuenta.placa, item: 10),
    const Camion(id: 'cam-003', placa: 'CZR345', item: 9),
  ];

  static final List<Personal> personal = [
    const Personal(
      id: 'per-demo-chofer',
      camionId: 'cam-002',
      nombre: DemoCuenta.nombreChofer,
      rol: RolPersonal.chofer,
      telefono: DemoCuenta.telefonoChofer,
    ),
    const Personal(
      id: 'per-demo-ayudante',
      camionId: 'cam-002',
      nombre: DemoCuenta.nombreAyudante,
      rol: RolPersonal.ayudante,
      telefono: DemoCuenta.telefonoAyudante,
    ),
    const Personal(
      id: 'per-axt-chofer',
      camionId: 'cam-001',
      nombre: 'Juan Pérez',
      rol: RolPersonal.chofer,
      telefono: '987654321',
    ),
  ];

  static const demoOtp = '123456';

  static Camion? findCamionByPlaca(String placa) {
    final normalized = PlacaUtils.normalizar(placa);
    try {
      return camiones.firstWhere((c) => c.placa == normalized);
    } catch (_) {
      return null;
    }
  }

  static Personal? findPersonalByPlacaRol(String placa, RolPersonal rol) {
    final camion = findCamionByPlaca(placa);
    if (camion == null) return null;
    try {
      return personal.firstWhere(
        (p) => p.camionId == camion.id && p.rol == rol && p.activo,
      );
    } catch (_) {
      return null;
    }
  }

  static Personal registrar({
    required String placa,
    required RolPersonal rol,
    required String nombre,
    required String telefono,
  }) {
    final camion = findCamionByPlaca(placa)!;
    final existente = findPersonalByPlacaRol(placa, rol);
    if (existente != null) {
      throw Exception('Ya existe un ${rol.label.toLowerCase()} registrado para esta placa');
    }

    final tel = TelefonoUtils.normalizar(telefono);
    if (personal.any((p) => p.telefono == tel)) {
      throw Exception('Este número de celular ya está registrado');
    }

    final nuevo = Personal(
      id: 'per-${const Uuid().v4().substring(0, 8)}',
      camionId: camion.id,
      nombre: nombre.trim(),
      rol: rol,
      telefono: tel,
    );
    personal.add(nuevo);
    return nuevo;
  }

  static List<Viaje> viajesHistorialDemo() {
    final camion = findCamionByPlaca(DemoCuenta.placa)!;
    final origen = 'Surtidor 27 Musa, La Molina';

    Viaje completado({
      required String id,
      required int numero,
      required DateTime fecha,
      required String destino,
      required DateTime inicio,
      required DateTime fin,
    }) {
      return Viaje(
        id: id,
        camionId: camion.id,
        placa: camion.placa,
        numeroViaje: numero,
        fecha: DateTime(fecha.year, fecha.month, fecha.day),
        item: camion.item,
        origen: origen,
        destino: destino,
        horaInicio: inicio,
        horaFin: fin,
        estado: EstadoViaje.completado,
        choferNombre: DemoCuenta.nombreChofer,
        ayudanteNombre: DemoCuenta.nombreAyudante,
        fotoLlenadoUrl: 'evidencias-viajes/${camion.placa}/demo/llenado.jpg',
        fotoConformidadUrl: 'evidencias-viajes/${camion.placa}/demo/conformidad.jpg',
      );
    }

    return [
      completado(
        id: 'via-demo-001',
        numero: 1,
        fecha: DateTime(2026, 4, 12),
        destino: 'Planta Norte',
        inicio: DateTime(2026, 4, 12, 8, 30),
        fin: DateTime(2026, 4, 12, 14, 45),
      ),
      completado(
        id: 'via-demo-002',
        numero: 2,
        fecha: DateTime(2026, 4, 11),
        destino: 'Asoc. Los Pinos',
        inicio: DateTime(2026, 4, 11, 7, 15),
        fin: DateTime(2026, 4, 11, 13, 20),
      ),
      completado(
        id: 'via-demo-003',
        numero: 3,
        fecha: DateTime(2026, 4, 10),
        destino: 'Terminal Central',
        inicio: DateTime(2026, 4, 10, 9, 0),
        fin: DateTime(2026, 4, 10, 15, 30),
      ),
      completado(
        id: 'via-demo-004',
        numero: 4,
        fecha: DateTime(2026, 3, 28),
        destino: 'Cieneguilla',
        inicio: DateTime(2026, 3, 28, 10, 0),
        fin: DateTime(2026, 3, 28, 16, 10),
      ),
    ];
  }
}
