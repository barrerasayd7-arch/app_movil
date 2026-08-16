import 'package:flutter_application_1/features/publicaciones/domain/publicacion.dart';

abstract interface class PublicacionesRepository {
  Future<List<Publicacion>> obtenerTodas();
  Future<Publicacion?> obtenerPorId(String id);
}
