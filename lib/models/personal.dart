enum RolPersonal {
  chofer,
  ayudante;

  String get label => this == RolPersonal.chofer ? 'Chofer' : 'Ayudante';

  String get dbValue => name;
}

class Camion {
  const Camion({
    required this.id,
    required this.placa,
    required this.item,
    this.activo = true,
  });

  final String id;
  final String placa;
  final int item;
  final bool activo;

  String get sector {
    switch (item) {
      case 10:
        return 'CR27 - La Molina';
      case 9:
      default:
        return 'Huanta - San Juan de Lurigancho';
    }
  }

  factory Camion.fromJson(Map<String, dynamic> json) {
    return Camion(
      id: json['id'] as String,
      placa: json['placa'] as String,
      item: json['item'] as int,
      activo: json['activo'] as bool? ?? true,
    );
  }
}

class Personal {
  const Personal({
    required this.id,
    required this.camionId,
    required this.nombre,
    required this.rol,
    required this.telefono,
    this.activo = true,
  });

  final String id;
  final String camionId;
  final String nombre;
  final RolPersonal rol;
  final String telefono;
  final bool activo;

  factory Personal.fromJson(Map<String, dynamic> json) {
    return Personal(
      id: json['id'] as String,
      camionId: json['camion_id'] as String,
      nombre: json['nombre'] as String,
      rol: json['rol'] == 'ayudante' ? RolPersonal.ayudante : RolPersonal.chofer,
      telefono: json['telefono'] as String,
      activo: json['activo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'camion_id': camionId,
        'nombre': nombre,
        'rol': rol.dbValue,
        'telefono': telefono,
        'activo': activo,
      };
}

class SesionUsuario {
  const SesionUsuario({
    required this.personal,
    required this.camion,
    required this.dispositivoConfiado,
  });

  final Personal personal;
  final Camion camion;
  final bool dispositivoConfiado;
}
