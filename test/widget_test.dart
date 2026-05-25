import 'package:flutter_test/flutter_test.dart';

import 'package:control_tsr/models/viaje.dart';
import 'package:control_tsr/utils/placa_utils.dart';
import 'package:control_tsr/utils/viaje_utils.dart';

void main() {
  test('Placa AXT700 es válida y se normaliza', () {
    expect(PlacaUtils.esValida('axt700'), isTrue);
    expect(PlacaUtils.normalizar('axt-700'), 'AXT700');
  });

  test('Etiqueta de viaje usa ordinal y fecha', () {
    final etiqueta = ViajeUtils.etiquetaViaje(2, DateTime(2026, 5, 17));
    expect(etiqueta, 'Segundo Viaje - 17/05');
  });

  test('Viaje requiere llenado y conformidad con justificación si aplica', () {
    final viaje = Viaje(
      id: '1',
      camionId: 'cam-1',
      placa: 'AXT700',
      numeroViaje: 1,
      fecha: DateTime(2026, 5, 17),
      item: 9,
      origen: 'Surtidor Huanta',
      destino: 'AA.HH. Los Pinos',
      horaInicio: DateTime(2026, 5, 17, 8),
      estado: EstadoViaje.enCurso,
      choferNombre: 'Chofer',
      fotoLlenadoUrl: 'foto.jpg',
      fotoConformidadUrl: 'conf.jpg',
      sinConformidadFirmada: true,
    );

    expect(viaje.puedeFinalizar, isFalse);

    final ok = viaje.copyWith(justificacionConformidad: 'Asociación cerrada');
    expect(ok.puedeFinalizar, isTrue);
  });
}
