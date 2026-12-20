import 'dart:convert';
import 'dart:io';

import '../domain/garment.dart';
import '../l10n/textos.dart';

/// Un problema de almacenamiento con un mensaje para la persona.
class WardrobeException implements Exception {
  const WardrobeException(this.message);

  final String message;

  @override
  String toString() => 'WardrobeException: $message';
}

/// El armario en el disco. Es el único lugar que toca los archivos de la app.
///
/// ```
/// <raíz>/
///   borrador/
///     frente.jpg           foto frontal de la prenda que se está cargando
///     dorso.jpg            foto trasera de esa prenda
///     captura-pendiente    lado de la foto que se pidió y todavía no llegó
///   prendas/
///     <identificador>/
///       prenda.json        identificador, nombre y fecha
///       frente.jpg
///       dorso.jpg
/// ```
///
/// Las fotos entran primero en un archivo `.part` y después se renombran: nunca
/// hay una foto a medias con nombre definitivo. Cada prenda se describe con su
/// propio `prenda.json`; el listado sale de leer esas carpetas, sin un índice que
/// pueda quedar desactualizado.
class WardrobeStore {
  WardrobeStore(this.root);

  /// La carpeta del armario.
  final Directory root;

  static const draftFolder = 'borrador';
  static const garmentsFolder = 'prendas';
  static const metaFile = 'prenda.json';
  static const pendingFile = 'captura-pendiente';
  static const _photoExtension = '.jpg';
  static const _partialExtension = '.part';
  static const _temporaryExtension = '.tmp';

  /// La carpeta del borrador.
  Directory get draftDir => Directory(_join(root.path, draftFolder));

  /// La carpeta donde vive cada prenda guardada.
  Directory get garmentsDir => Directory(_join(root.path, garmentsFolder));

  /// La foto de un lado dentro del borrador.
  File draftPhoto(GarmentSide side) => File(_join(draftDir.path, side.fileName + _photoExtension));

  /// La marca del lado que se pidió y todavía no llegó.
  File get pendingMarker => File(_join(draftDir.path, pendingFile));

  /// La carpeta de una prenda guardada.
  Directory garmentDir(Garment garment) => Directory(_join(garmentsDir.path, garment.id));

  /// La foto guardada de un lado de una prenda.
  File garmentPhoto(Garment garment, GarmentSide side) =>
      File(_join(garmentDir(garment).path, side.fileName + _photoExtension));

  /// Crea las carpetas del armario si faltan.
  Future<void> init() async {
    await draftDir.create(recursive: true);
    await garmentsDir.create(recursive: true);
  }

  /// El borrador tal como está en el disco.
  Draft readDraft() => Draft(
        front: draftPhoto(GarmentSide.front).existsSync(),
        back: draftPhoto(GarmentSide.back).existsSync(),
        pendingSide: _readPendingSide(),
      );

  /// Anota que se pidió una foto de ese lado, antes de abrir la cámara o la
  /// galería.
  Future<void> markCapturePending(GarmentSide side) =>
      _writeText(pendingMarker, side.fileName);

  /// Quita la marca de captura pendiente.
  Future<void> clearCapturePending() async {
    if (pendingMarker.existsSync()) await pendingMarker.delete();
  }

  /// Copia una foto al borrador, en el lado que corresponde.
  Future<void> importPhoto(String sourcePath, GarmentSide side) async {
    final source = File(sourcePath);
    if (!source.existsSync()) throw const WardrobeException(Textos.photoMissing);
    if (await source.length() == 0) throw const WardrobeException(Textos.photoEmpty);
    await draftDir.create(recursive: true);
    final partial = File(_join(draftDir.path, side.fileName + _partialExtension));
    await source.copy(partial.path);
    await partial.rename(draftPhoto(side).path);
  }

  /// Borra del borrador la foto de un lado.
  Future<void> removeDraftPhoto(GarmentSide side) async {
    final photo = draftPhoto(side);
    if (photo.existsSync()) await photo.delete();
    if (_readPendingSide() == side) await clearCapturePending();
  }

  /// Borra el borrador completo: sus fotos y la marca de captura.
  Future<void> discardDraft() async {
    for (final side in GarmentSide.values) {
      final photo = draftPhoto(side);
      if (photo.existsSync()) await photo.delete();
    }
    await clearCapturePending();
  }

  /// Las prendas guardadas, de la más nueva a la más vieja. Las carpetas sin
  /// metadato legible no se cuentan.
  List<Garment> listGarments() {
    if (!garmentsDir.existsSync()) return const [];
    final garments = <Garment>[];
    for (final entity in garmentsDir.listSync()) {
      if (entity is Directory) {
        final garment = _readGarment(entity);
        if (garment != null) garments.add(garment);
      }
    }
    garments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return garments;
  }

  /// Convierte el borrador en una prenda guardada y deja el borrador vacío.
  /// Si el borrador no tiene las dos fotos no guarda nada.
  Future<Garment> saveDraft({String? name}) async {
    if (!readDraft().isComplete) throw const WardrobeException(Textos.draftIncomplete);
    final createdAt = DateTime.now().toUtc();
    final dir = _freeGarmentDir(createdAt);
    await dir.create(recursive: true);
    final garment = Garment(id: _nameOf(dir), createdAt: createdAt, name: Garment.cleanName(name));
    try {
      for (final side in GarmentSide.values) {
        await draftPhoto(side).rename(garmentPhoto(garment, side).path);
      }
      // El metadato va último: una prenda existe cuando su `prenda.json` está entero.
      await _writeText(File(_join(dir.path, metaFile)), garment.encode());
    } on FileSystemException {
      if (dir.existsSync()) await dir.delete(recursive: true);
      rethrow;
    }
    await clearCapturePending();
    return garment;
  }

  /// Le cambia el nombre a una prenda guardada y la devuelve actualizada.
  Future<Garment> renameGarment(Garment garment, String name) async {
    final updated = garment.copyWith(name: Garment.cleanName(name));
    await _writeText(File(_join(garmentDir(garment).path, metaFile)), updated.encode());
    return updated;
  }

  /// Borra una prenda con sus dos fotos.
  Future<void> deleteGarment(Garment garment) async {
    final dir = garmentDir(garment);
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  /// Borra todas las prendas y el borrador.
  Future<void> deleteAll() async {
    if (garmentsDir.existsSync()) await garmentsDir.delete(recursive: true);
    await discardDraft();
    await init();
  }

  /// Cuánto ocupan las fotos guardadas y las del borrador, en bytes.
  int photoBytes() {
    var total = 0;
    for (final garment in listGarments()) {
      for (final side in GarmentSide.values) {
        total += _lengthOf(garmentPhoto(garment, side));
      }
    }
    for (final side in GarmentSide.values) {
      total += _lengthOf(draftPhoto(side));
    }
    return total;
  }

  GarmentSide? _readPendingSide() {
    if (!pendingMarker.existsSync()) return null;
    try {
      return GarmentSide.byFileName(pendingMarker.readAsStringSync());
    } on FileSystemException {
      return null;
    }
  }

  /// Una carpeta nueva para una prenda guardada en ese momento.
  Directory _freeGarmentDir(DateTime createdAt) {
    final base = _formatId(createdAt);
    var dir = Directory(_join(garmentsDir.path, base));
    var suffix = 1;
    // Dos prendas en el mismo microsegundo no deberían existir; por si acaso, la
    // segunda lleva un número.
    while (dir.existsSync()) {
      dir = Directory(_join(garmentsDir.path, '$base-${suffix++}'));
    }
    return dir;
  }

  Garment? _readGarment(Directory dir) {
    final meta = File(_join(dir.path, metaFile));
    if (!meta.existsSync()) return null;
    try {
      final json = jsonDecode(meta.readAsStringSync());
      if (json is! Map<String, Object?>) return null;
      final garment = Garment.fromJson(json);
      // El identificador del metadato tiene que coincidir con su carpeta.
      return garment.id == _nameOf(dir) ? garment : null;
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  /// `20261220T063031-123456`: se ordena por fecha y no se repite.
  static String _formatId(DateTime time) {
    String digits(int value, int width) => value.toString().padLeft(width, '0');
    return '${time.year}${digits(time.month, 2)}${digits(time.day, 2)}T'
        '${digits(time.hour, 2)}${digits(time.minute, 2)}${digits(time.second, 2)}-'
        '${digits(time.microsecond, 6)}';
  }

  static String _join(String parent, String name) => '$parent/$name';

  static String _nameOf(Directory dir) => dir.path.split('/').last;

  static int _lengthOf(File file) => file.existsSync() ? file.lengthSync() : 0;

  /// Escribe un archivo de texto sin dejarlo a medias: primero en un temporario
  /// y después con su nombre definitivo.
  static Future<void> _writeText(File file, String text) async {
    await file.parent.create(recursive: true);
    final partial = File('${file.path}$_temporaryExtension');
    await partial.writeAsString(text, flush: true);
    await partial.rename(file.path);
  }
}
