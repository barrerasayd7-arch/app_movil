import 'package:flutter_application_1/features/publicaciones/domain/publicacion.dart';

/// Lo que el resto de la app necesita saber sobre las publicaciones,
/// sin decir de dónde vienen los datos.
///
/// Hoy la única implementación lee un JSON local; mas adelnate podría
/// leer de una base de datos remota sin que este contrato cambie.
abstract interface class PublicacionesRepository {
  Future<List<Publicacion>> obtenerTodas();
  Future<Publicacion?> obtenerPorId(String id);
}
