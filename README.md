# Sofía

Primera entrega de la app Flutter **Sofía**: un armario local para Android donde se fotografían las prendas (frontal y trasera) con cámara o galería, se guardan con nombre opcional y se exploran en una grilla. Todo queda únicamente en el teléfono, sin servidor.

Incluye cinco estilos visuales (Elegance, Noir, Bloom, Muse y Natural) basados en los diseños de [Google Stitch](https://stitch.withgoogle.com/projects/4164146285073605057), persistencia del armario y del estilo elegido, visor de prendas, búsqueda por nombre, ajustes de almacenamiento y recuperación de una foto pendiente si Android cerró la app durante la captura.

## Alcance

- Es una primera entrega: no tiene cuentas, sincronización ni backend.
- Los datos y las fotos viven en la carpeta de documentos de la app; borrarlos desde Ajustes es irreversible.
- Las pruebas cubren dominio, almacenamiento, estilos y un recorrido de humo de la interfaz.

## Desarrollo

```bash
flutter pub get
flutter analyze
flutter test
```
