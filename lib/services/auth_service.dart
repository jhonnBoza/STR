import '../config/supabase_config.dart';
import '../models/personal.dart';
import '../utils/placa_utils.dart';
import 'demo_data.dart';
import 'session_service.dart';
import 'viaje_service.dart';

class AuthService {
  AuthService({
    SessionService? sessionService,
    ViajeService? viajeService,
  })  : _sessionService = sessionService ?? SessionService(),
        _viajeService = viajeService ?? ViajeService();

  final SessionService _sessionService;
  final ViajeService _viajeService;

  Future<String> enviarOtpPorPlaca({
    required String placa,
    required RolPersonal rol,
    bool esRegistro = false,
    String? telefonoRegistro,
  }) async {
    if (esRegistro) {
      if (telefonoRegistro == null || !TelefonoUtils.esValido(telefonoRegistro)) {
        throw AuthException('Ingrese un celular válido');
      }
      return enviarOtp(
        placa: placa,
        telefono: telefonoRegistro,
        rol: rol,
        esRegistro: true,
      );
    }

    final personal = DemoData.findPersonalByPlacaRol(placa, rol);
    if (personal == null) {
      throw AuthException('No hay usuario registrado. Regístrese primero.');
    }

    return enviarOtp(
      placa: placa,
      telefono: personal.telefono,
      rol: rol,
    );
  }

  Future<String?> obtenerTelefonoRegistrado(String placa, RolPersonal rol) async {
    if (SupabaseConfig.demoMode) {
      return DemoData.findPersonalByPlacaRol(placa, rol)?.telefono;
    }
    return null;
  }

  Future<String> enviarOtp({
    required String placa,
    required String telefono,
    required RolPersonal rol,
    bool esRegistro = false,
  }) async {
    if (!PlacaUtils.esValida(placa)) {
      throw AuthException('Placa inválida. Formato: AXT700');
    }
    if (!TelefonoUtils.esValido(telefono)) {
      throw AuthException('Número de celular inválido');
    }

    if (SupabaseConfig.demoMode) {
      await Future.delayed(const Duration(milliseconds: 700));

      final camion = DemoData.findCamionByPlaca(placa);
      if (camion == null) {
        throw AuthException(
          'Placa no autorizada. Contacte a oficina.\n\n'
          'Demo: AXT700, BKY812, CZR345',
        );
      }

      if (esRegistro) {
        final existente = DemoData.findPersonalByPlacaRol(placa, rol);
        if (existente != null) {
          throw AuthException('Este rol ya está registrado para la placa $placa');
        }
      } else {
        final personal = DemoData.findPersonalByPlacaRol(placa, rol);
        if (personal == null) {
          throw AuthException('No hay usuario registrado. Regístrese primero.');
        }
        if (personal.telefono != TelefonoUtils.normalizar(telefono)) {
          throw AuthException('El celular no coincide con el registrado');
        }
      }

      // Seguridad: no interrumpir viaje activo con OTP de otro intento
      final viajeActivo = await _viajeService.obtenerViajeActivo(camion.id);
      if (viajeActivo != null && !esRegistro) {
        final deviceId = await _sessionService.obtenerDeviceId();
        final sesion = await _sessionService.obtenerSesionConfiada();
        final esMismoDispositivo = sesion?['device_id'] == deviceId &&
            sesion?['placa'] == PlacaUtils.normalizar(placa) &&
            sesion?['rol'] == rol.dbValue;

        if (!esMismoDispositivo) {
          throw AuthException(
            'Hay un viaje en curso en esta unidad. '
            'Por seguridad, el acceso desde otro dispositivo está bloqueado. '
            'Contacte a oficina si necesita ayuda.',
          );
        }
      }

      return DemoData.demoOtp;
    }

    throw UnimplementedError('Configure Supabase para envío de SMS');
  }

  Future<SesionUsuario> verificarOtp({
    required String placa,
    required String telefono,
    required String otp,
    required RolPersonal rol,
    String? nombre,
    bool esRegistro = false,
  }) async {
    if (otp.trim().length != 6) {
      throw AuthException('Ingrese el código de 6 dígitos');
    }

    if (SupabaseConfig.demoMode) {
      await Future.delayed(const Duration(milliseconds: 500));

      if (otp.trim() != DemoData.demoOtp) {
        throw AuthException('Código incorrecto. Demo: 123456');
      }

      final camion = DemoData.findCamionByPlaca(placa)!;
      Personal personal;

      if (esRegistro) {
        if (nombre == null || nombre.trim().isEmpty) {
          throw AuthException('Ingrese su nombre completo');
        }
        try {
          personal = DemoData.registrar(
            placa: placa,
            rol: rol,
            nombre: nombre,
            telefono: telefono,
          );
        } catch (e) {
          throw AuthException(e.toString().replaceFirst('Exception: ', ''));
        }
      } else {
        final encontrado = DemoData.findPersonalByPlacaRol(placa, rol);
        if (encontrado == null) {
          throw AuthException('Usuario no registrado');
        }
        personal = encontrado;
      }

      await _sessionService.guardarSesionConfiada(
        personalId: personal.id,
        camionId: camion.id,
        placa: camion.placa,
        rol: rol,
        telefono: personal.telefono,
      );

      return SesionUsuario(
        personal: personal,
        camion: camion,
        dispositivoConfiado: true,
      );
    }

    throw UnimplementedError('Configure Supabase para verificación OTP');
  }

  Future<SesionUsuario?> restaurarSesionConfiada() async {
    if (SupabaseConfig.demoMode) {
      final data = await _sessionService.obtenerSesionConfiada();
      if (data == null) return null;

      final deviceId = await _sessionService.obtenerDeviceId();
      if (data['device_id'] != deviceId) return null;

      final camion = DemoData.camiones.firstWhere(
        (c) => c.id == data['camion_id'],
        orElse: () => throw AuthException('Sesión inválida'),
      );

      final personal = DemoData.personal.firstWhere(
        (p) => p.id == data['personal_id'],
        orElse: () => throw AuthException('Sesión inválida'),
      );

      return SesionUsuario(
        personal: personal,
        camion: camion,
        dispositivoConfiado: true,
      );
    }
    return null;
  }

  Future<SesionUsuario> loginDemo({RolPersonal rol = RolPersonal.chofer}) async {
    if (!SupabaseConfig.demoMode) {
      throw AuthException('Acceso demo no disponible');
    }

    final personal = DemoData.findPersonalByPlacaRol(DemoCuenta.placa, rol);
    if (personal == null) {
      throw AuthException('Cuenta demo no encontrada');
    }

    final camion = DemoData.findCamionByPlaca(DemoCuenta.placa)!;

    await _sessionService.guardarSesionConfiada(
      personalId: personal.id,
      camionId: camion.id,
      placa: camion.placa,
      rol: rol,
      telefono: personal.telefono,
    );

    return SesionUsuario(
      personal: personal,
      camion: camion,
      dispositivoConfiado: true,
    );
  }

  Future<SesionUsuario> loginRapido({
    required String placa,
    required RolPersonal rol,
  }) async {
    final sesion = await restaurarSesionConfiada();
    if (sesion == null) {
      throw AuthException('No hay sesión guardada en este dispositivo');
    }
    if (sesion.camion.placa != PlacaUtils.normalizar(placa) ||
        sesion.personal.rol != rol) {
      throw AuthException('La sesión no coincide con los datos ingresados');
    }
    return sesion;
  }

  Future<void> cerrarSesion({bool revocarDispositivo = true}) async {
    if (revocarDispositivo) {
      await _sessionService.limpiarSesionConfiada();
    }
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
