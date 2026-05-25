class Destino {
  const Destino({
    required this.id,
    required this.item,
    required this.nombre,
    this.activo = true,
  });

  final String id;
  final int item;
  final String nombre;
  final bool activo;

  factory Destino.fromJson(Map<String, dynamic> json) {
    return Destino(
      id: json['id'] as String,
      item: json['item'] as int,
      nombre: json['nombre'] as String,
      activo: json['activo'] as bool? ?? true,
    );
  }
}
