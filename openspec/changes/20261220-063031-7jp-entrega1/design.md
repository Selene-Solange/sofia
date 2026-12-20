# Diseño

## Capas

- `lib/domain/`: `GarmentSide` (`frente`, `dorso`), `Garment` (prenda guardada) y `Draft`
  (borrador: qué lados tienen foto y si hay una captura en curso). Sin dependencias de Flutter.
- `lib/data/wardrobe_store.dart`: único lugar que toca el disco. Las fotos entran en
  `borrador/<lado>.part` y se renombran a `<lado>.jpg`, así nunca hay una foto a medias. Cada
  prenda es una carpeta `prendas/<id>/` con `prenda.json`, `frente.jpg` y `dorso.jpg`. El listado
  sale de leer esas carpetas: no hay índice que pueda quedar desincronizado.
- `lib/data/style_store.dart`: el diseño elegido en un archivo de texto (`elegance`, `noir`,
  `bloom`, `muse`, `natural`), escrito de forma atómica.
- `lib/data/photo_picker.dart`: interfaz `PhotoPicker` (elegir una foto; recuperar una foto
  perdida) con la implementación de `image_picker`. Los tests usan una implementación falsa.
- `lib/state/`: `StyleController` y `WardrobeController` (`ChangeNotifier`). El controlador
  guarda el lado pendiente **antes** de abrir la cámara o la galería; así, si Android cierra la
  app, la foto recuperada sabe a qué lado ir.
- `lib/theme/`: la paleta de tokens Material 3 que comparten los diseños de Stitch y un tema por
  diseño. Tipografías Newsreader (títulos) y DM Sans (texto).
- `lib/ui/`: pantalla del armario con una composición por diseño, piezas compartidas (panel de
  captura, tarjeta de borrador, tarjeta de prenda, estado vacío), visor, estilos, búsqueda y
  ajustes.

## Recuperación del borrador

Hay dos recuperaciones distintas y ambas se ejecutan al abrir la app:

1. **Borrador en disco.** Si existe `borrador/frente.jpg` o `borrador/dorso.jpg`, la app los
   muestra como prenda a medio cargar y propone completar el lado que falta.
2. **Foto perdida de Android.** Si Android cerró la app mientras la cámara o la galería estaban
   abiertas, `image_picker` entrega la foto en el arranque siguiente. El controlador la asigna al
   lado que estaba pendiente (o al primero que falte) y limpia la marca.

## Temas y composición

Los cinco diseños comparten la misma paleta de tokens; cada uno define qué token usa en cada
rol (fondo, tarjeta, acento, botón principal, conmutador) y cómo se ordenan las secciones:

| Diseño | Composición |
| --- | --- |
| Elegance | Cabecera con anteítulo «Sofía»; tarjeta de captura al inicio; borrador; grilla editorial de dos columnas con la foto contenida en la tarjeta. |
| Noir | Fondo negro; carrusel horizontal de prendas; tarjeta de captura; borrador en una fila compacta. |
| Bloom | Cabecera compacta; título «Sofía» con la pastilla de estilo; tarjeta de captura empolvada; borrador compacto; grilla «Prendas recientes». |
| Muse | Título «Tu colección»; tarjeta de captura; borrador flotante; collage asimétrico «Explorar prendas». |
| Natural | Tarjeta de captura con acento salvia; borrador; grilla «Tu selección». |

Lo que los diseños muestran como «Procesando…» o «Recortando fondo» supondría un servidor; acá
ese lugar lo ocupa el estado real del borrador. Las categorías de las tarjetas («TOPS»,
«FALDAS») y las prendas de ejemplo no se implementan.

## Textos

Todos los textos visibles están en `lib/l10n/textos.dart`, en español rioplatense. Un test
recorre esa tabla y rechaza formas de tuteo y rótulos en inglés.

## Límites conocidos

- La recuperación de la foto perdida sólo existe en Android; en el resto de las plataformas el
  borrador en disco se recupera igual.
- `image_picker` no informa el origen (cámara o galería) de una foto recuperada; por eso se
  guarda el lado pendiente antes de abrir el selector.
