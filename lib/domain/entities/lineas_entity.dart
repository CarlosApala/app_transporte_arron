// domain/entities/lineas_entity.dart
class LineasEntity {
  final int? id;
  final String? nombre;
  final String? codigo;
  final String? color;
  final dynamic image;
  final Tipo? tipo;
  final String? descripcion;
  final int? creadoPor;
  final DateTime? createdAt;

  LineasEntity({
    this.id,
    this.nombre,
    this.codigo,
    this.color,
    this.image,
    this.tipo,
    this.descripcion,
    this.creadoPor,
    this.createdAt,
  });
}

enum Tipo { INTERURBANO, URBANO }


