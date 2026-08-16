# App de mascotas perdidas / en adopción

Los vecinos que pierden una mascota no tienen dónde publicarlo, y quienes 
quieren adoptar no saben qué mascotas están disponibles. Esta app modela 
ese dominio con una entidad, un objeto de valor y estados sellados.

## El dominio

- `Publicacion`       — entidad principal. Identidad: `id`.
- `Mascota`           — objeto de valor (nombre, especie, raza, edad).
- `Ubicacion`         — objeto de valor (latitud, longitud, barrio).
- `EstadoPublicacion` — sellada: Perdida · EnBusqueda · Encontrada · 
  EnAdopcion · Adoptada.

Decisión: modelo escrito a mano (sin freezed), porque el proyecto es 
pequeño y quería controlar directamente los mensajes de error de 
`CampoInvalido` al leer el JSON local.

## Cómo correrlo

    flutter pub get
    flutter test
    flutter run