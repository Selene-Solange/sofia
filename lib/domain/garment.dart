import 'dart:convert';

import '../l10n/textos.dart';

/// Los dos lados de una prenda. [fileName] es el nombre del archivo de la foto
/// y [label] el rótulo de la interfaz.
enum GarmentSide {
  front('frente', 'Frontal'),
  back('dorso', 'Trasera');

  const GarmentSide(this.fileName, this.label);

  final String fileName;
  final String label;

  GarmentSide get opposite => this == front ? back : front;

  /// El lado cuyo archivo se llama así, o `null` si no es ninguno.
  static GarmentSide? byFileName(String value) {
    for (final side in values) {
      if (side.fileName == value.trim()) return side;
    }
    return null;
  }
}

/// De dónde sale una foto: la cámara del teléfono o su galería.
enum PhotoOrigin { camera, gallery }

/// Una prenda guardada en el armario: dos fotos, la fecha y un nombre opcional.
class Garment {
  const Garment({required this.id, required this.createdAt, this.name});

  /// Nombre de su carpeta dentro del armario.
  final String id;

  /// Cuándo se guardó la prenda.
  final DateTime createdAt;

  /// El nombre que le puso la persona, sin espacios de sobra; `null` si no tiene.
  final String? name;

  String get displayName => name ?? Textos.unnamedGarment;

  Garment copyWith({String? name}) => Garment(id: id, createdAt: createdAt, name: name);

  /// Deja un nombre listo para guardar: sin espacios en los extremos y `null`
  /// cuando queda vacío.
  static String? cleanName(String? name) {
    final cleaned = name?.trim() ?? '';
    return cleaned.isEmpty ? null : cleaned;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'nombre': name,
        'creada': createdAt.toUtc().toIso8601String(),
      };

  /// Lee una prenda de su metadato. Lanza [FormatException] si algún campo falta
  /// o tiene un formato que no corresponde.
  factory Garment.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final created = json['creada'];
    final name = json['nombre'];
    if (id is! String || id.isEmpty) {
      throw const FormatException('la prenda no tiene identificador');
    }
    if (created is! String) {
      throw const FormatException('la prenda no tiene fecha');
    }
    if (name != null && name is! String) {
      throw const FormatException('el nombre de la prenda no es un texto');
    }
    return Garment(
      id: id,
      createdAt: DateTime.parse(created).toUtc(),
      name: cleanName(name as String?),
    );
  }

  /// Convierte el metadato en texto para guardarlo.
  String encode() => jsonEncode(toJson());
}

/// El borrador: la prenda que se está cargando. Dice qué lados ya tienen foto y,
/// si hay una captura en curso, de qué lado es.
class Draft {
  const Draft({this.front = false, this.back = false, this.pendingSide});

  final bool front;
  final bool back;

  /// Lado de la foto que se pidió y todavía no llegó. Se anota antes de abrir la
  /// cámara o la galería para saber dónde poner la foto si la app se cierra.
  final GarmentSide? pendingSide;

  bool has(GarmentSide side) => side == GarmentSide.front ? front : back;

  bool get isEmpty => !front && !back;

  bool get isComplete => front && back;

  /// El lado que todavía no tiene foto, si falta alguno.
  GarmentSide? get missingSide {
    if (!front) return GarmentSide.front;
    if (!back) return GarmentSide.back;
    return null;
  }

  int get photoCount => (front ? 1 : 0) + (back ? 1 : 0);
}
