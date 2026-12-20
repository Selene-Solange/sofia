import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../data/photo_picker.dart';
import '../data/wardrobe_store.dart';
import '../domain/garment.dart';
import '../l10n/textos.dart';

/// El estado del armario: el borrador, las prendas guardadas y las capturas.
///
/// Antes de abrir la cámara o la galería anota en el disco de qué lado es la
/// foto que se pidió. Si el sistema cierra la app mientras tanto, al volver a
/// abrirse la foto recuperada sabe a qué lado ir.
class WardrobeController extends ChangeNotifier {
  WardrobeController({required this.store, required this.picker});

  final WardrobeStore store;
  final PhotoPicker picker;

  Draft _draft = const Draft();
  List<Garment> _garments = const [];
  GarmentSide _side = GarmentSide.front;
  bool _busy = false;
  bool _loaded = false;
  String? _notice;

  /// El borrador tal como está ahora.
  Draft get draft => _draft;

  /// Las prendas guardadas, de la más nueva a la más vieja.
  List<Garment> get garments => _garments;

  /// El lado al que va la próxima foto.
  GarmentSide get side => _side;

  /// Si hay una operación en curso; los controles se deshabilitan mientras.
  bool get busy => _busy;

  /// Si el armario ya se leyó del disco al menos una vez.
  bool get loaded => _loaded;

  /// Si esta plataforma puede entregar una foto que quedó pendiente.
  bool get canRecoverLostPhoto => picker.canRecoverLostPhoto;

  /// Un mensaje para la persona; se limpia cuando se muestra.
  String? get notice => _notice;

  /// Cuánto ocupan las fotos del armario y del borrador, en bytes.
  int get photoBytes => store.photoBytes();

  /// Lee el armario del disco y, si el sistema guardó una foto de una
  /// ejecución anterior, la incorpora al borrador.
  Future<void> load() async {
    await store.init();
    _readFromDisk();
    _loaded = true;
    notifyListeners();
    await _recoverLostPhoto();
  }

  /// Elige el lado al que va la próxima foto.
  void selectSide(GarmentSide side) {
    if (side == _side) return;
    _side = side;
    notifyListeners();
  }

  /// Pide una foto a la cámara o a la galería y la guarda en el lado elegido.
  /// Si la persona cancela, el borrador no cambia.
  Future<void> capture(PhotoOrigin origin) {
    final side = _side;
    return _run(() async {
      await store.markCapturePending(side);
      final path = await _pick(origin);
      if (path == null) return;
      await store.importPhoto(path, side);
      _readFromDisk();
      _removeTemporary(path);
    });
  }

  /// Completa el borrador: elige el lado que falta y abre la cámara.
  Future<void> completeDraft() async {
    final missing = _draft.missingSide;
    if (missing == null) return;
    _side = missing;
    await capture(PhotoOrigin.camera);
  }

  /// Borra del borrador la foto de un lado.
  Future<bool> discardPhoto(GarmentSide side) =>
      _run(() async {
        await store.removeDraftPhoto(side);
        _readFromDisk();
      });

  /// Borra el borrador completo.
  Future<bool> discardDraft() => _run(
        () async {
          await store.discardDraft();
          _readFromDisk();
        },
        done: (_) => Textos.draftDiscarded,
      );

  /// Guarda el borrador como prenda con ese nombre (opcional). Devuelve la
  /// prenda, o `null` si no se pudo guardar.
  Future<Garment?> saveDraft(String? name) async {
    Garment? saved;
    final ok = await _run(() async {
      saved = await store.saveDraft(name: name);
      _readFromDisk();
    }, done: (_) => Textos.saved(saved?.name));
    return ok ? saved : null;
  }

  /// Le cambia el nombre a una prenda guardada y la devuelve actualizada, o
  /// `null` si no se pudo.
  Future<Garment?> renameGarment(Garment garment, String name) async {
    Garment? updated;
    final ok = await _run(() async {
      updated = await store.renameGarment(garment, name);
      _garments = store.listGarments();
    }, done: (_) => Textos.renamed(updated?.name));
    return ok ? updated : null;
  }

  /// Borra una prenda con sus dos fotos.
  Future<bool> deleteGarment(Garment garment) => _run(() async {
        await store.deleteGarment(garment);
        _garments = store.listGarments();
      }, done: (_) => Textos.garmentDeleted);

  /// Borra todas las prendas y el borrador.
  Future<bool> deleteAll() => _run(() async {
        await store.deleteAll();
        _readFromDisk();
      }, done: (_) => Textos.wardrobeDeleted);

  /// Marca el mensaje como mostrado.
  void clearNotice() {
    _notice = null;
  }

  /// Pide la foto y, haya llegado o no, quita la marca de captura pendiente.
  Future<String?> _pick(PhotoOrigin origin) async {
    try {
      return await picker.pick(origin);
    } catch (_) {
      throw const WardrobeException(Textos.photoNotSaved);
    } finally {
      await store.clearCapturePending();
    }
  }

  /// Incorpora la foto que el sistema guardó cuando cerró la app.
  Future<void> _recoverLostPhoto() async {
    if (!picker.canRecoverLostPhoto) return;
    RecoveredPhoto? recovered;
    try {
      recovered = await picker.recoverLostPhoto();
    } catch (_) {
      // Sin poder consultar al sistema, la marca ya no sirve: se quita para que
      // no mande una foto futura al lado equivocado.
      await store.clearCapturePending();
      return;
    }
    final pending = _draft.pendingSide;
    if (recovered == null) {
      if (pending != null) await store.clearCapturePending();
      return;
    }
    final path = recovered.path;
    final side = pending ?? _draft.missingSide;
    if (path != null && side != null) {
      try {
        await store.importPhoto(path, side);
        _removeTemporary(path);
        _notice = Textos.recovered(side.label);
      } on WardrobeException catch (e) {
        _notice = e.message;
      } on FileSystemException {
        _notice = Textos.storageProblem;
      }
    } else if (path != null || recovered.error != null) {
      // Llegó una foto sin lugar donde ponerla, o el sistema la perdió.
      _notice = path != null ? Textos.recoveredWithoutPlace : Textos.lostPhotoGone;
    }
    await store.clearCapturePending();
    _readFromDisk();
    notifyListeners();
  }

  /// Ejecuta una operación con los controles deshabilitados y, si falla,
  /// deja el mensaje para la persona.
  Future<bool> _run(Future<void> Function() action, {String Function(bool)? done}) async {
    if (_busy) return false;
    _busy = true;
    notifyListeners();
    var ok = true;
    try {
      await action();
      _notice = done?.call(true);
    } on WardrobeException catch (e) {
      ok = false;
      _notice = e.message;
    } on FileSystemException {
      ok = false;
      _notice = Textos.storageProblem;
    } finally {
      _busy = false;
      notifyListeners();
    }
    return ok;
  }

  void _readFromDisk() {
    _draft = store.readDraft();
    _garments = store.listGarments();
    final missing = _draft.missingSide;
    if (missing != null) _side = missing;
  }

  /// La cámara y la galería dejan su copia en la carpeta temporaria del
  /// teléfono; una vez guardada en el armario, esa copia no hace falta.
  void _removeTemporary(String path) {
    final file = File(path);
    final temporary = Directory.systemTemp.path;
    if (file.path.startsWith('$temporary/')) {
      try {
        file.deleteSync();
      } on FileSystemException {
        // No pasa nada si la copia temporaria no se pudo borrar.
      }
    }
  }
}
