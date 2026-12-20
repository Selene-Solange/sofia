import 'dart:io';

import 'package:image_picker/image_picker.dart';

import '../domain/garment.dart';

/// Una foto que el sistema guardó cuando la app se cerró con la cámara o la
/// galería abiertas. [path] es la foto, si llegó; [error] es el problema que
/// informa el sistema, si hubo uno.
class RecoveredPhoto {
  const RecoveredPhoto({this.path, this.error});

  final String? path;
  final Object? error;
}

/// Lo que la app necesita para conseguir fotos. La implementación real usa
/// `image_picker`; las pruebas usan una falsa.
abstract interface class PhotoPicker {
  /// Si en esta plataforma el sistema puede entregar una foto que quedó
  /// pendiente (sólo Android).
  bool get canRecoverLostPhoto;

  /// La foto que quedó pendiente de una ejecución anterior, o `null` si no hay
  /// ninguna. Se consulta una sola vez, al abrir la app.
  Future<RecoveredPhoto?> recoverLostPhoto();

  /// Pide una foto a la cámara o a la galería y devuelve su archivo, o `null`
  /// si la persona canceló.
  Future<String?> pick(PhotoOrigin origin);
}

/// Cámara y galería del teléfono con `image_picker`.
class PhonePhotoPicker implements PhotoPicker {
  PhonePhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Lado máximo de la foto: alcanza para verla con zoom sin llenar el teléfono.
  static const maxSide = 2400.0;
  static const quality = 92;

  @override
  bool get canRecoverLostPhoto => Platform.isAndroid;

  @override
  Future<RecoveredPhoto?> recoverLostPhoto() async {
    final response = await _picker.retrieveLostData();
    if (response.isEmpty) return null;
    final files = response.files;
    return RecoveredPhoto(
      path: files == null || files.isEmpty ? null : files.first.path,
      error: response.exception,
    );
  }

  @override
  Future<String?> pick(PhotoOrigin origin) async {
    final photo = await _picker.pickImage(
      source: switch (origin) {
        PhotoOrigin.camera => ImageSource.camera,
        PhotoOrigin.gallery => ImageSource.gallery,
      },
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: quality,
    );
    return photo?.path;
  }
}
