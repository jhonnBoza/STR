import 'package:flutter/foundation.dart';

import '../models/personal.dart';
import '../models/unidad.dart';
import '../models/viaje.dart';
import '../services/auth_service.dart';
import '../utils/placa_utils.dart';
import '../services/unidad_service.dart';
import '../services/viaje_service.dart';
import '../utils/viaje_utils.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  final AuthService _authService;

  SesionUsuario? _sesion;
  bool _cargando = false;
  bool _inicializando = true;
  String? _error;
  String? _otpDemo;
  String? _telefonoPendiente;

  SesionUsuario? get sesion => _sesion;
  bool get cargando => _cargando;
  bool get inicializando => _inicializando;
  String? get error => _error;
  String? get otpDemo => _otpDemo;
  String? get telefonoPendiente => _telefonoPendiente;
  bool get autenticado => _sesion != null;

  Future<void> init() async {
    _inicializando = true;
    notifyListeners();
    try {
      _sesion = await _authService.restaurarSesionConfiada();
    } catch (_) {
      _sesion = null;
    }
    _inicializando = false;
    notifyListeners();
  }

  Future<bool> enviarOtpPorPlaca({
    required String placa,
    required RolPersonal rol,
    bool esRegistro = false,
    String? telefonoRegistro,
  }) async {
    _cargando = true;
    _error = null;
    _otpDemo = null;
    notifyListeners();

    try {
      _otpDemo = await _authService.enviarOtpPorPlaca(
        placa: placa,
        rol: rol,
        esRegistro: esRegistro,
        telefonoRegistro: telefonoRegistro,
      );
      if (!esRegistro) {
        _telefonoPendiente =
            await _authService.obtenerTelefonoRegistrado(placa, rol);
      } else {
        _telefonoPendiente = telefonoRegistro != null
            ? TelefonoUtils.normalizar(telefonoRegistro)
            : null;
      }
      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> enviarOtp({
    required String placa,
    required String telefono,
    required RolPersonal rol,
    bool esRegistro = false,
  }) async {
    _cargando = true;
    _error = null;
    _otpDemo = null;
    notifyListeners();

    try {
      _otpDemo = await _authService.enviarOtp(
        placa: placa,
        telefono: telefono,
        rol: rol,
        esRegistro: esRegistro,
      );
      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verificarOtp({
    required String placa,
    required String telefono,
    required String otp,
    required RolPersonal rol,
    String? nombre,
    bool esRegistro = false,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _sesion = await _authService.verificarOtp(
        placa: placa,
        telefono: telefono,
        otp: otp,
        rol: rol,
        nombre: nombre,
        esRegistro: esRegistro,
      );
      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginDemo({RolPersonal rol = RolPersonal.chofer}) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _sesion = await _authService.loginDemo(rol: rol);
      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> loginRapido({
    required String placa,
    required RolPersonal rol,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _sesion = await _authService.loginRapido(placa: placa, rol: rol);
      _cargando = false;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.cerrarSesion();
    _sesion = null;
    _error = null;
    notifyListeners();
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }
}

class ViajeProvider extends ChangeNotifier {
  ViajeProvider({ViajeService? viajeService, StorageService? storageService})
      : _viajeService = viajeService ?? ViajeService(),
        _storageService = storageService ?? StorageService();

  final ViajeService _viajeService;
  final StorageService _storageService;

  Viaje? _viajeActivo;
  List<Viaje> _historial = [];
  bool _cargando = false;
  String? _error;
  String? _mensajeExito;

  Viaje? get viajeActivo => _viajeActivo;
  List<Viaje> get historial => _historial;
  bool get cargando => _cargando;
  String? get error => _error;
  String? get mensajeExito => _mensajeExito;

  List<Viaje> get viajesHoy {
    final hoy = DateTime.now();
    return _historial.where((v) =>
        v.fecha.year == hoy.year &&
        v.fecha.month == hoy.month &&
        v.fecha.day == hoy.day).toList();
  }

  List<Viaje> get viajesCompletadosHoy =>
      viajesHoy.where((v) => v.estado == EstadoViaje.completado).toList();

  Future<void> cargarDatos(String camionId) async {
    _cargando = true;
    notifyListeners();
    try {
      _viajeActivo = await _viajeService.obtenerViajeActivo(camionId);
      _historial = await _viajeService.obtenerViajesCamion(camionId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    }
    _cargando = false;
    notifyListeners();
  }

  List<Viaje> filtrarHistorial({
    required FiltroPeriodo periodo,
    String busqueda = '',
  }) {
    final ahora = DateTime.now();
    var lista = List<Viaje>.from(_historial);

    switch (periodo) {
      case FiltroPeriodo.hoy:
        lista = lista.where((v) =>
            v.fecha.year == ahora.year &&
            v.fecha.month == ahora.month &&
            v.fecha.day == ahora.day).toList();
      case FiltroPeriodo.semana:
        final inicio = ahora.subtract(Duration(days: ahora.weekday - 1));
        final inicioDia = DateTime(inicio.year, inicio.month, inicio.day);
        lista = lista.where((v) => !v.fecha.isBefore(inicioDia)).toList();
      case FiltroPeriodo.mes:
        lista = lista.where((v) =>
            v.fecha.year == ahora.year && v.fecha.month == ahora.month).toList();
      case FiltroPeriodo.todos:
        break;
    }

    if (busqueda.trim().isNotEmpty) {
      final q = busqueda.toLowerCase();
      lista = lista.where((v) {
        return v.etiqueta.toLowerCase().contains(q) ||
            v.destino.toLowerCase().contains(q) ||
            v.origen.toLowerCase().contains(q) ||
            v.numeroViaje.toString().contains(q);
      }).toList();
    }

    return lista;
  }

  List<Viaje> fotosCamion(String camionId) =>
      _viajeService.obtenerTodasLasFotos(camionId);

  Future<bool> iniciarViaje({
    required SesionUsuario sesion,
    required String destino,
    String? observaciones,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      if (_viajeActivo != null) {
        throw ViajeException('Ya existe un viaje en curso. Finalícelo primero.');
      }
      _viajeActivo = await _viajeService.iniciarViaje(
        sesion: sesion,
        destino: destino,
        observaciones: observaciones,
      );
      _historial.insert(0, _viajeActivo!);
      _mensajeExito = '${_viajeActivo!.etiqueta} iniciado correctamente';
      _cargando = false;
      notifyListeners();
      return true;
    } on ViajeException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> subirEvidencia({
    required dynamic archivo,
    required TipoEvidencia tipo,
  }) async {
    if (_viajeActivo == null) return false;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final url = await _storageService.subirEvidencia(
        archivo: archivo,
        placa: _viajeActivo!.placa,
        fecha: _viajeActivo!.fecha,
        numeroViaje: _viajeActivo!.numeroViaje,
        tipo: tipo,
      );
      _viajeActivo = await _viajeService.actualizarEvidencia(
        viajeId: _viajeActivo!.id,
        tipo: tipo,
        url: url,
      );
      _actualizarEnHistorial(_viajeActivo!);
      _mensajeExito = tipo == TipoEvidencia.llenado
          ? 'Foto de llenado registrada'
          : 'Foto de conformidad registrada';
      _cargando = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarConformidad({
    required bool sinConformidadFirmada,
    String? justificacion,
  }) async {
    if (_viajeActivo == null) return false;
    _viajeActivo = await _viajeService.actualizarConformidad(
      viajeId: _viajeActivo!.id,
      sinConformidadFirmada: sinConformidadFirmada,
      justificacion: justificacion,
    );
    _actualizarEnHistorial(_viajeActivo!);
    notifyListeners();
    return true;
  }

  Future<bool> finalizarViaje() async {
    if (_viajeActivo == null) return false;
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      final completado = await _viajeService.finalizarViaje(_viajeActivo!.id);
      _actualizarEnHistorial(completado);
      _viajeActivo = null;
      _mensajeExito = '${completado.etiqueta} completado exitosamente';
      _cargando = false;
      notifyListeners();
      return true;
    } on ViajeException catch (e) {
      _error = e.message;
      _cargando = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _cargando = false;
      notifyListeners();
      return false;
    }
  }

  void _actualizarEnHistorial(Viaje viaje) {
    final index = _historial.indexWhere((v) => v.id == viaje.id);
    if (index >= 0) _historial[index] = viaje;
  }

  void limpiarMensajes() {
    _error = null;
    _mensajeExito = null;
    notifyListeners();
  }

  void reset() {
    _viajeActivo = null;
    _historial = [];
    _error = null;
    _mensajeExito = null;
    notifyListeners();
  }
}

class UnidadProvider extends ChangeNotifier {
  UnidadProvider({UnidadService? unidadService})
      : _unidadService = unidadService ?? UnidadService();

  final UnidadService _unidadService;
  EstadoUnidad _estado = EstadoUnidad.operativo;
  bool _cargando = false;

  EstadoUnidad get estado => _estado;
  bool get cargando => _cargando;

  Future<void> cargarEstado(String camionId) async {
    _estado = await _unidadService.obtenerEstado(camionId);
    notifyListeners();
  }

  Future<void> actualizarEstado(String camionId, EstadoUnidad estado) async {
    _cargando = true;
    notifyListeners();
    _estado = await _unidadService.actualizarEstado(camionId, estado);
    _cargando = false;
    notifyListeners();
  }
}
