# Primera entrega Android: armario local con cinco diseños

## Por qué

Hasta ahora Sofía era un prototipo Dart de una sola pantalla: pintaba cinco estilos como un
simple cambio de color, perdía la foto cuando Android cerraba la app con la cámara abierta y no
mostraba las prendas guardadas de forma ordenada. La persona que quiere digitalizar su ropa
necesita una app Android que saque o elija las fotos del frente y del dorso de cada prenda, que
las guarde solamente en su teléfono y que le permita volver a verlas, con una presentación
cuidada y elegible entre cinco diseños.

## Qué cambia

- Se reemplaza `lib/main.dart` (prototipo) por una aplicación Flutter con capas: dominio
  (`Garment`, `GarmentSide`), almacenamiento local (`WardrobeStore`), captura
  (`PhotoPicker` sobre `image_picker`, con recuperación de datos perdidos de Android) y
  presentación (`SofiaApp`, pantallas y temas).
- **Cinco diseños diferenciados** tomados de los diseños de Google Stitch
  (`work/stitch/{0,2,3,4,5}.html`, referencias visuales): Elegance, Noir, Bloom, Muse y Natural.
  Cada uno cambia la composición de la pantalla del armario, no solamente la paleta.
- **Selector persistente**: el diseño elegido se guarda en el teléfono y se conserva entre
  ejecuciones. Se elige desde la pastilla de la cabecera o desde la solapa «Estilos».
- **Armario local**: las prendas viven en el directorio de documentos de la app. Cada prenda
  tiene foto frontal, foto trasera, fecha y un nombre opcional. No hay categorías manuales,
  no hay datos de ejemplo y no hay servidor simulado.
- **Captura frontal y trasera** desde la cámara o la galería, con un borrador que se conserva
  entre ejecuciones y con recuperación de la foto que Android entrega después de cerrar la app
  (`retrieveLostData`), sabiendo a qué lado correspondía.
- **Visor** a pantalla completa con los dos lados, cambio de lado, zoom, cambio de nombre y
  borrado con confirmación.
- **Búsqueda por nombre** y solapa **Ajustes** con el espacio real que ocupan las fotos y el
  borrado del armario completo con confirmación.
- Interfaz redactada en español rioplatense. Todos los textos visibles salen de una tabla única
  (`lib/l10n/textos.dart`) para poder revisarlos.
- Tests de unidad y de widgets, `README.md` actualizado y verificación con `flutter analyze`,
  `flutter test` y `flutter build apk --debug`.

## Fuera de alcance

- Cualquier red: no hay servidor, cuenta, inicio de sesión ni sincronización. El manifiesto de
  la app no declara permiso de Internet.
- Recorte automático de fondo, «procesamiento» de prendas, sugerencias de outfits o looks.
- Categorías, etiquetas o temporadas asignadas a mano.
- Publicación (release firmada) y otras plataformas que no sean Android.
- Configuración global de Git, remoto o credenciales: no se tocan.

## Decisiones humanas

1. **«Perfil» pasa a ser «Ajustes».** Los diseños traen una solapa «Perfil», pero sin servidor
   no hay cuenta que mostrar y una solapa vacía sería un botón inerte. Se propone reemplazarla
   por «Ajustes» con datos reales (espacio ocupado, borrado del armario). Si se prefiere mantener
   «Perfil», hay que definir qué contenido real tendría.
2. **Una prenda necesita las dos fotos.** Como en el prototipo, el borrador sólo se guarda como
   prenda cuando tiene foto frontal y foto trasera. Se podría permitir guardar sólo el frente.
3. **Nombre opcional de la prenda.** Sin categorías, el nombre es el único texto que la persona
   puede ponerle a una prenda y es lo que usa la búsqueda. Si no se quiere nombre, la búsqueda
   de los diseños pierde sentido y conviene quitarla.
4. **Diseño inicial.** Sin preferencia guardada se usa Elegance (el primer diseño) en lugar de
   mostrar un selector en el primer arranque.
5. **Identidad de los commits.** El repositorio no tiene `user.name` ni `user.email`
   configurados. Los commits de este cambio se firman por comando como
   `OpenCode <opencode@invalid>` sin tocar ninguna configuración de Git.
