import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/personal.dart';

class SessionService {
  static const _deviceIdKey = 'device_id';
  static const _sessionKey = 'sesion_confiada';

  Future<String> obtenerDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString(_deviceIdKey);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_deviceIdKey, id);
    }
    return id;
  }

  Future<void> guardarSesionConfiada({
    required String personalId,
    required String camionId,
    required String placa,
    required RolPersonal rol,
    required String telefono,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final deviceId = await obtenerDeviceId();
    await prefs.setString(
      _sessionKey,
      jsonEncode({
        'personal_id': personalId,
        'camion_id': camionId,
        'placa': placa,
        'rol': rol.dbValue,
        'telefono': telefono,
        'device_id': deviceId,
      }),
    );
  }

  Future<Map<String, dynamic>?> obtenerSesionConfiada() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> limpiarSesionConfiada() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
