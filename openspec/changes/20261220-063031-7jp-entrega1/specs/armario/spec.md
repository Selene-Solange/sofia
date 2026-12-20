# Capability: armario

## ADDED Requirements

### Requirement: selector de diseño persistente
Tipo: funcional
El sistema DEBE ofrecer cinco diseños (Elegance, Noir, Bloom, Muse y Natural), usar Elegance cuando no hay una preferencia guardada, aplicar el diseño elegido de inmediato y conservarlo entre ejecuciones. Una preferencia ilegible o desconocida DEBE dejar el diseño por defecto sin interrumpir la app.

#### Scenario: primera ejecución sin preferencia
- DADO que no existe una preferencia guardada
- CUANDO la persona abre la app
- ENTONCES el armario se muestra con el diseño Elegance y el selector marca Elegance como el diseño en uso

#### Scenario: la persona cambia de diseño
- DADO que el armario se muestra con Elegance
- CUANDO la persona elige Noir en el selector
- ENTONCES la interfaz pasa al diseño Noir en la misma ejecución y, al volver a abrir la app, sigue en Noir

#### Scenario: preferencia ilegible
- DADO que el archivo de preferencia contiene un diseño que no existe
- CUANDO la persona abre la app
- ENTONCES la app se abre con Elegance sin mostrar errores

### Requirement: cinco diseños diferenciados
Tipo: funcional
El sistema DEBE mostrar una composición de pantalla distinta para cada diseño del armario, no sólo un cambio de colores: Elegance con tarjeta de captura y grilla editorial; Noir con fondo oscuro y carrusel de prendas; Bloom con cabecera compacta y grilla de prendas recientes; Muse con collage asimétrico; Natural con grilla de selección y acento salvia.

#### Scenario: cada diseño muestra su propia composición
- DADO que el armario tiene al menos una prenda guardada
- CUANDO la persona elige cada uno de los cinco diseños
- ENTONCES el título de la sección de prendas y la organización de las tarjetas cambian según el diseño: «Tu colección» en Elegance y Muse, «Selección» en carrusel en Noir, «Prendas recientes» en Bloom y «Tu selección» en Natural

#### Scenario: Noir es oscuro y los demás claros
- DADO que el armario se muestra con Noir
- CUANDO se consulta el tema vigente
- ENTONCES la interfaz es oscura, y con cualquiera de los otros cuatro diseños es clara

### Requirement: captura frontal y trasera
Tipo: funcional
El sistema DEBE permitir elegir el lado de la prenda (Frontal o Trasera) y el origen de la foto (Cámara o Galería), y guardar cada foto elegida en ese lado del borrador. Si la persona cancela, el borrador DEBE quedar igual. Si el origen falla, el sistema DEBE avisarlo y dejar los controles disponibles para reintentar.

#### Scenario: foto frontal desde la cámara
- DADO que el borrador está vacío y el lado elegido es Frontal
- CUANDO la persona toca Cámara y el origen devuelve una foto
- ENTONCES el borrador tiene foto frontal y la interfaz indica que falta la foto trasera

#### Scenario: foto trasera desde la galería
- DADO que el borrador tiene foto frontal y la persona elige el lado Trasera
- CUANDO la persona toca Galería y el origen devuelve una foto
- ENTONCES el borrador queda completo y la interfaz ofrece guardar la prenda

#### Scenario: la persona cancela
- DADO que el borrador está vacío
- CUANDO la persona toca Galería y cancela
- ENTONCES el borrador sigue vacío y no queda ninguna captura pendiente

#### Scenario: el origen falla
- DADO que el borrador está vacío
- CUANDO la persona toca Cámara y el origen falla
- ENTONCES la interfaz avisa que la foto no se pudo guardar, el borrador sigue vacío y los controles vuelven a estar disponibles

### Requirement: recuperación del borrador
Tipo: funcional
El sistema DEBE conservar el borrador entre ejecuciones y recuperar, al abrir la app, una foto que el sistema haya guardado cuando la app se cerró con la cámara o la galería abiertas, asignándola al lado que estaba pendiente. La persona DEBE poder descartar el borrador o repetir una de sus fotos.

#### Scenario: borrador guardado en el disco
- DADO que en el disco hay un borrador con foto frontal
- CUANDO la persona abre la app
- ENTONCES el armario muestra el borrador y ofrece completar la foto trasera

#### Scenario: foto recuperada después de un cierre
- DADO que hay una captura pendiente del lado trasero y el sistema entrega una foto recuperada
- CUANDO la persona abre la app
- ENTONCES la foto recuperada se guarda como foto trasera del borrador y no queda ninguna captura pendiente

#### Scenario: descartar el borrador
- DADO que el borrador tiene foto frontal
- CUANDO la persona confirma descartar el borrador
- ENTONCES el borrador queda vacío y sus fotos se borran del disco

### Requirement: armario local
Tipo: funcional
El sistema DEBE guardar las prendas únicamente en el almacenamiento del teléfono. Una prenda DEBE tener foto frontal, foto trasera, fecha de creación y un nombre opcional. Sin las dos fotos el borrador NO DEBE guardarse como prenda. El armario NO DEBE mostrar prendas de ejemplo ni categorías.

#### Scenario: armario vacío
- DADO que no hay prendas guardadas ni borrador
- CUANDO la persona abre la app
- ENTONCES el armario muestra el estado vacío, sin tarjetas de prendas y sin indicaciones de procesamiento

#### Scenario: guardar una prenda
- DADO que el borrador tiene foto frontal y foto trasera
- CUANDO la persona guarda la prenda con el nombre «Camisa de lino»
- ENTONCES la prenda aparece en el armario con ese nombre, el borrador queda vacío y la prenda sigue estando al volver a abrir la app

#### Scenario: guardar sin las dos fotos
- DADO que el borrador sólo tiene foto frontal
- CUANDO se intenta guardar la prenda
- ENTONCES no se guarda ninguna prenda y el borrador no cambia

#### Scenario: orden de las prendas
- DADO que hay tres prendas guardadas en momentos distintos
- CUANDO la persona abre el armario
- ENTONCES las prendas se muestran de la más nueva a la más vieja

### Requirement: visor de prenda
Tipo: funcional
El sistema DEBE abrir cada prenda en un visor a pantalla completa que muestre sus dos lados, permita pasar de un lado al otro, hacer zoom, cambiar el nombre y borrar la prenda con confirmación.

#### Scenario: cambiar de lado
- DADO que la persona abre una prenda en el visor
- CUANDO pasa al lado trasero
- ENTONCES el visor muestra la foto trasera y el rótulo «Trasera»

#### Scenario: cambiar el nombre
- DADO que una prenda guardada sin nombre está abierta en el visor
- CUANDO la persona le pone el nombre «Saco azul» y confirma
- ENTONCES el visor y el armario muestran «Saco azul»

#### Scenario: borrar desde el visor
- DADO que una prenda está abierta en el visor
- CUANDO la persona pide borrarla y confirma
- ENTONCES la prenda y sus fotos se borran y la app vuelve al armario sin esa prenda

### Requirement: sin controles inertes ni datos ficticios
Tipo: funcional
El sistema DEBE dar a cada control visible un efecto real sobre datos reales del teléfono. La búsqueda DEBE filtrar las prendas por nombre; la solapa de ajustes DEBE mostrar la cantidad de prendas y el espacio que ocupan sus fotos, y DEBE permitir borrar el armario completo con confirmación.

#### Scenario: buscar por nombre
- DADO que existen las prendas «Camisa de lino» y «Saco azul»
- CUANDO la persona busca «camisa»
- ENTONCES el resultado muestra sólo «Camisa de lino»

#### Scenario: búsqueda sin resultados
- DADO que no hay prendas con el texto buscado en su nombre
- CUANDO la persona busca «zapatos»
- ENTONCES la búsqueda avisa que no encontró prendas

#### Scenario: ajustes con datos reales
- DADO que hay dos prendas guardadas y un borrador con una foto
- CUANDO la persona abre la solapa de ajustes
- ENTONCES muestra dos prendas y el espacio que ocupan las fotos del armario y del borrador

#### Scenario: borrar el armario completo
- DADO que hay prendas guardadas y un borrador
- CUANDO la persona pide borrar todo el armario y confirma
- ENTONCES no quedan prendas ni borrador en el teléfono

### Requirement: textos en español rioplatense
Tipo: funcional
El sistema DEBE redactar todos los textos visibles en español rioplatense, dirigidos a la persona con voseo, sin rótulos en inglés.

#### Scenario: revisión de la tabla de textos
- DADO el conjunto de textos visibles de la app
- CUANDO se revisa la tabla de textos
- ENTONCES ninguno usa formas de tuteo ni rótulos de interfaz en inglés

### Requirement: entrega verificable
Tipo: no funcional
El proyecto DEBE pasar `flutter analyze` sin problemas, pasar `flutter test` en su totalidad y construir la aplicación de depuración con `flutter build apk --debug`.

#### Scenario: verificación de la entrega
- DADO el código fuente de la entrega
- CUANDO se ejecutan `flutter analyze`, `flutter test` y `flutter build apk --debug`
- ENTONCES los tres comandos terminan sin errores
