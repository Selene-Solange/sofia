/// Todos los textos visibles de Sofía, en español rioplatense.
///
/// Ninguna pantalla escribe un texto a mano: todo sale de acá. `test/l10n_test.dart`
/// revisa este archivo (formas de tuteo, rótulos en inglés) y que la interfaz no
/// tenga textos sueltos.
library;

import '../domain/wardrobe_style.dart';

abstract final class Textos {
  static const appTitle = 'Sofía';
  static const wardrobeTitle = 'Mi armario';

  // Navegación.
  static const tabWardrobe = 'Armario';
  static const tabStyles = 'Estilos';
  static const tabSettings = 'Ajustes';
  static const goWardrobe = 'Ir al armario';
  static const backToTop = 'Volver arriba';
  static const goBack = 'Volver';

  // Estilos.
  static const changeStyle = 'Cambiar estilo';
  static const stylesIntro =
      'Elegí cómo se ve tu armario. El estilo que elijas queda guardado en este '
      'teléfono.';
  static const styleInUse = 'En uso';
  static const aboutStylesTitle = 'Acerca de los estilos';
  static const aboutStylesBody =
      'Los cinco estilos se basan en propuestas de Google Stitch. Las tipografías '
      'Newsreader y DM Sans se distribuyen bajo licencia SIL Open Font License.';

  // Búsqueda.
  static const search = 'Buscar';
  static const searchHint = 'Buscar por nombre';
  static const clearSearch = 'Limpiar la búsqueda';
  static const searchNoGarments = 'Todavía no guardaste ninguna prenda.';
  static const searchNoNames =
      'Ninguna prenda tiene nombre todavía. Podés ponérselo desde el visor.';
  static const searchNoResults = 'No encontramos prendas con «{texto}».';
  static const oneGarmentFound = 'Una prenda encontrada';
  static const manyGarmentsFound = '{cantidad} prendas encontradas';

  // Captura.
  static const addGarment = 'Agregar prenda';
  static const addGarmentEyebrow = 'NUEVA INCORPORACIÓN';
  static const camera = 'Cámara';
  static const gallery = 'Galería';
  static const sideSelector = 'Lado de la prenda que vas a fotografiar';
  static const sideWithPhoto = '{lado}, ya tiene foto';
  static const captureChip = 'Captura: frontal o trasera';
  static const hintElegance =
      'Digitalizá tus piezas favoritas con luz natural para mantener tu colección '
      'impecable.';
  static const hintNoir = 'Digitalizá tu ropa en segundos.';
  static const hintNatural = 'Digitalizá tu ropa con luz natural.';

  // Borrador.
  static const draftIncompleteTitle = 'Prenda a medio cargar';
  static const draftMissingPhoto = 'Falta la foto {lado}.';
  static const draftReadyTitle = 'Borrador listo para guardar';
  static const draftReadyBody = 'Revisá las dos fotos antes de guardar la prenda.';
  static const draftRepeatHint = 'Tocá una foto para repetirla.';
  static const draftCompleteAction = 'Completar con la cámara';
  static const draftDiscard = 'Descartar borrador';
  static const draftSave = 'Guardar prenda';
  static const confirmDiscardTitle = '¿Descartar el borrador?';
  static const confirmDiscardBody =
      'Se borran de este teléfono las fotos de la prenda que no terminaste de '
      'cargar.';
  static const cancel = 'Cancelar';
  static const discard = 'Descartar';

  // Guardar y renombrar.
  static const saveTitle = 'Guardar prenda';
  static const nameOptional = 'Nombre (opcional)';
  static const nameHint = 'Por ejemplo: camisa de lino';
  static const save = 'Guardar';
  static const renameTitle = 'Cambiar nombre';
  static const garmentName = 'Nombre de la prenda';
  static const unnamedGarment = 'Sin nombre';

  // Armario.
  static const emptyTitle = 'Tu armario está vacío';
  static const emptyBody =
      'Todavía no guardaste ninguna prenda. Sacale una foto al frente y al dorso '
      'y guardala acá.';
  static const emptyAction = 'Sacar la primera foto';
  static const oneGarment = 'Una prenda';
  static const manyGarments = '{cantidad} prendas';
  static const savedOnPattern = 'Guardada el {fecha}';
  static const onlyInThisPhone = 'Solo en este teléfono';
  static const garmentsEyebrow = 'SELECCIÓN CURADA';
  static const exploreGarments = 'Explorar prendas';
  static const museGreeting = 'Tu colección';

  // Visor.
  static const viewerHint = 'Deslizá para cambiar de lado';
  static const viewerRename = 'Cambiar nombre';
  static const viewerMore = 'Más opciones';
  static const viewerDelete = 'Borrar prenda';
  static const confirmDeleteTitle = '¿Borrar esta prenda?';
  static const confirmDeleteBody =
      'Se borran de este teléfono sus dos fotos y no se puede deshacer.';
  static const delete = 'Borrar';

  // Ajustes.
  static const storageTitle = 'Almacenamiento';
  static const storedGarments = 'Prendas guardadas';
  static const photoSpace = 'Espacio que ocupan las fotos';
  static const draftRow = 'Borrador';
  static const noDraft = 'Ninguno';
  static const draftProgress = '{hechas} de {total} fotos';
  static const privacyTitle = 'Tus datos';
  static const privacyBody =
      'Sofía no tiene servidor: las fotos, las prendas y el estilo que elijas '
      'quedan únicamente en este teléfono.';
  static const deleteAllGarments = 'Borrar todo el armario';
  static const confirmDeleteAllTitle = '¿Borrar todo el armario?';
  static const confirmDeleteAllBody =
      'Se borran de este teléfono {cantidad} y el borrador, y no se puede '
      'deshacer.';
  static const deleteAll = 'Borrar todo';

  // Errores y avisos.
  static const photoNotSaved = 'No pudimos guardar la foto. Volvé a intentarlo.';
  static const photoUnreadable = 'No se pudo leer la foto';
  static const photoEmpty = 'La foto llegó vacía. Volvé a sacarla.';
  static const photoMissing = 'La foto no está disponible. Volvé a sacarla.';
  static const storageProblem =
      'No pudimos guardar el cambio en el teléfono. Volvé a intentarlo.';
  static const storageUnavailable =
      'No pudimos abrir el almacenamiento del teléfono. Cerrá la app y volvé a '
      'abrirla.';
  static const recoveredWithoutPlace =
      'El sistema tenía guardada una foto tuya, pero el borrador ya estaba completo '
      'y no la usamos.';
  static const draftIncomplete =
      'Para guardar la prenda hacen falta la foto frontal y la trasera.';
  static const lostPhotoGone =
      'La foto anterior se perdió cuando se cerró la app. Volvé a sacarla.';
  static const recoveredPhoto = 'Recuperamos la foto {lado} que había quedado sin guardar.';
  static const garmentSaved = 'La prenda quedó guardada en tu armario.';
  static const garmentSavedWithName = '«{nombre}» quedó guardada en tu armario.';
  static const garmentRenamed = 'La prenda ahora se llama «{nombre}».';
  static const garmentCleared = 'La prenda quedó sin nombre.';
  static const garmentDeleted = 'La prenda se eliminó del armario.';
  static const wardrobeDeleted = 'Se eliminó todo el armario.';
  static const draftDiscarded = 'Se descartó el borrador.';

  static const _months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  /// Cantidad de prendas con su unidad: «Una prenda», «3 prendas».
  static String garments(int count) =>
      count == 1 ? oneGarment : _fill(manyGarments, {'cantidad': '$count'});

  /// «Guardada el 20 de diciembre de 2026».
  static String savedOn(DateTime date) => _fill(savedOnPattern, {
        'fecha': '${date.day} de ${_months[date.month - 1]} de ${date.year}',
      });

  /// «1,2 MB», «840 KB».
  static String bytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kilobytes = bytes / 1024;
    if (kilobytes < 1024) return '${kilobytes.toStringAsFixed(0)} KB';
    final megabytes = (kilobytes / 1024).toStringAsFixed(1).replaceFirst('.', ',');
    return '$megabytes MB';
  }

  static String missingPhoto(String side) => _fill(draftMissingPhoto, {'lado': side.toLowerCase()});

  static String searchFailed(String query) => _fill(searchNoResults, {'texto': query});

  static String searchResults(int count) => count == 1
      ? oneGarmentFound
      : _fill(manyGarmentsFound, {'cantidad': '$count'});

  static String draftPhotos(int done, int total) =>
      _fill(draftProgress, {'hechas': '$done', 'total': '$total'});

  static String confirmDeleteAll(int count) =>
      _fill(confirmDeleteAllBody, {'cantidad': garments(count).toLowerCase()});

  static String saved(String? name) => name == null ? garmentSaved : _fill(garmentSavedWithName, {'nombre': name});

  static String renamed(String? name) => name == null ? garmentCleared : _fill(garmentRenamed, {'nombre': name});

  static String recovered(String side) => _fill(recoveredPhoto, {'lado': side.toLowerCase()});

  static String sideReady(String side) => _fill(sideWithPhoto, {'lado': side});

  /// Rótulo de la pastilla de estilo de la cabecera.
  static String stylePill(WardrobeStyle style) => switch (style) {
        WardrobeStyle.bloom || WardrobeStyle.natural => 'Elegir estilo: ${style.label}',
        _ => 'Estilo: ${style.label}',
      };

  /// Texto de ayuda del panel de captura; vacío cuando el estilo no lo muestra.
  static String captureHint(WardrobeStyle style) => switch (style) {
        WardrobeStyle.elegance => hintElegance,
        WardrobeStyle.noir => hintNoir,
        WardrobeStyle.natural => hintNatural,
        _ => '',
      };

  /// Título de la sección de prendas de cada estilo.
  static String garmentsTitle(WardrobeStyle style) => switch (style) {
        WardrobeStyle.elegance => 'Tu colección',
        WardrobeStyle.noir => 'Selección',
        WardrobeStyle.bloom => 'Prendas recientes',
        WardrobeStyle.muse => exploreGarments,
        WardrobeStyle.natural => 'Tu selección',
      };

  static String styleDescription(WardrobeStyle style) => switch (style) {
        WardrobeStyle.elegance => 'Marfil y negro, títulos serif y grilla editorial de dos columnas.',
        WardrobeStyle.noir => 'Fondo negro, acentos champán y carrusel horizontal de prendas.',
        WardrobeStyle.bloom => 'Tonos empolvados, tarjetas blancas y rejilla de fotos recortadas.',
        WardrobeStyle.muse => 'Neutros cálidos y collage asimétrico con fichas a distinta altura.',
        WardrobeStyle.natural => 'Acento salvia, aire amplio y rejilla de fotos recortadas.',
      };

  static String _fill(String template, Map<String, String> values) {
    var text = template;
    values.forEach((key, value) => text = text.replaceAll('{$key}', value));
    return text;
  }
}
