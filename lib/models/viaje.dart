import '../utils/viaje_utils.dart';
import 'personal.dart';

enum EstadoViaje {
  enCurso,
  completado,
  cancelado;

  String get label {
    switch (this) {
      case EstadoViaje.enCurso:
        return 'En curso';
      case EstadoViaje.completado:
        return 'Completado';
      case EstadoViaje.cancelado:
        return 'Cancelado';
    }
  }

  String get dbValue {
    switch (this) {
      case EstadoViaje.enCurso:
        return 'en_curso';
      case EstadoViaje.completado:
        return 'completado';
      case EstadoViaje.cancelado:
        return 'cancelado';
    }
  }

  static EstadoViaje fromDb(String value) {
    switch (value) {
      case 'completado':
        return EstadoViaje.completado;
      case 'cancelado':
        return EstadoViaje.cancelado;
      default:
        return EstadoViaje.enCurso;
    }
  }
}

class Viaje {
  const Viaje({
    required this.id,
    required this.camionId,
    required this.placa,
    required this.numeroViaje,
    required this.fecha,
    required this.item,
    required this.origen,
    required this.destino,
    required this.horaInicio,
    this.horaFin,
    required this.estado,
    required this.choferNombre,
    this.ayudanteNombre,
    this.fotoLlenadoUrl,
    this.fotoConformidadUrl,
    this.sinConformidadFirmada = false,
    this.justificacionConformidad,
    this.observaciones,
    this.iniciadoPorRol,
    this.iniciadoPorNombre,
  });

  final String id;
  final String camionId;
  final String placa;
  final int numeroViaje;
  final DateTime fecha;
  final int item;
  final String origen;
  final String destino;
  final DateTime horaInicio;
  final DateTime? horaFin;
  final EstadoViaje estado;
  final String choferNombre;
  final String? ayudanteNombre;
  final String? fotoLlenadoUrl;
  final String? fotoConformidadUrl;
  final bool sinConformidadFirmada;
  final String? justificacionConformidad;
  final String? observaciones;
  final RolPersonal? iniciadoPorRol;
  final String? iniciadoPorNombre;

  String get etiqueta => ViajeUtils.etiquetaViaje(numeroViaje, fecha);

  bool get tieneFotoLlenado =>
      fotoLlenadoUrl != null && fotoLlenadoUrl!.isNotEmpty;

  bool get tieneFotoConformidad =>
      fotoConformidadUrl != null && fotoConformidadUrl!.isNotEmpty;

  int get cantidadFotos {
    var n = 0;
    if (tieneFotoLlenado) n++;
    if (tieneFotoConformidad) n++;
    return n;
  }

  bool get conformidadValida {
    if (!tieneFotoConformidad) return false;
    if (sinConformidadFirmada) {
      return justificacionConformidad != null &&
          justificacionConformidad!.trim().isNotEmpty;
    }
    return true;
  }

  bool get puedeFinalizar => tieneFotoLlenado && conformidadValida;

  factory Viaje.fromJson(Map<String, dynamic> json) {
    return Viaje(
      id: json['id'] as String,
      camionId: json['camion_id'] as String,
      placa: json['placa'] as String? ?? '',
      numeroViaje: json['numero_viaje'] as int,
      fecha: DateTime.parse(json['fecha'] as String),
      item: json['item'] as int,
      origen: json['origen'] as String,
      destino: json['destino'] as String,
      horaInicio: DateTime.parse(json['hora_inicio'] as String),
      horaFin: json['hora_fin'] != null
          ? DateTime.parse(json['hora_fin'] as String)
          : null,
      estado: EstadoViaje.fromDb(json['estado'] as String),
      choferNombre: json['chofer_nombre'] as String? ?? 'Sin asignar',
      ayudanteNombre: json['ayudante_nombre'] as String?,
      fotoLlenadoUrl: json['foto_llenado_url'] as String?,
      fotoConformidadUrl: json['foto_conformidad_url'] as String?,
      sinConformidadFirmada: json['sin_conformidad_firmada'] as bool? ?? false,
      justificacionConformidad: json['justificacion_conformidad'] as String?,
      observaciones: json['observaciones'] as String?,
    );
  }

  Viaje copyWith({
    String? id,
    String? camionId,
    String? placa,
    int? numeroViaje,
    DateTime? fecha,
    int? item,
    String? origen,
    String? destino,
    DateTime? horaInicio,
    DateTime? horaFin,
    EstadoViaje? estado,
    String? choferNombre,
    String? ayudanteNombre,
    String? fotoLlenadoUrl,
    String? fotoConformidadUrl,
    bool? sinConformidadFirmada,
    String? justificacionConformidad,
    String? observaciones,
    RolPersonal? iniciadoPorRol,
    String? iniciadoPorNombre,
  }) {
    return Viaje(
      id: id ?? this.id,
      camionId: camionId ?? this.camionId,
      placa: placa ?? this.placa,
      numeroViaje: numeroViaje ?? this.numeroViaje,
      fecha: fecha ?? this.fecha,
      item: item ?? this.item,
      origen: origen ?? this.origen,
      destino: destino ?? this.destino,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFin: horaFin ?? this.horaFin,
      estado: estado ?? this.estado,
      choferNombre: choferNombre ?? this.choferNombre,
      ayudanteNombre: ayudanteNombre ?? this.ayudanteNombre,
      fotoLlenadoUrl: fotoLlenadoUrl ?? this.fotoLlenadoUrl,
      fotoConformidadUrl: fotoConformidadUrl ?? this.fotoConformidadUrl,
      sinConformidadFirmada:
          sinConformidadFirmada ?? this.sinConformidadFirmada,
      justificacionConformidad:
          justificacionConformidad ?? this.justificacionConformidad,
      observaciones: observaciones ?? this.observaciones,
      iniciadoPorRol: iniciadoPorRol ?? this.iniciadoPorRol,
      iniciadoPorNombre: iniciadoPorNombre ?? this.iniciadoPorNombre,
    );
  }
}