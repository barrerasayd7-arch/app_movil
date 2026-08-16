import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_application_1/core/json.dart';
import 'package:flutter_application_1/features/publicaciones/domain/publicacion.dart';
import 'package:flutter_application_1/features/publicaciones/domain/publicaciones_repository.dart';

typedef LectorDeAssets = Future<String> Function(String ruta);

/// Implementación del repositorio que lee las publicaciones desde
/// un archivo JSON local en assets/.
///
/// El "lector" se recibe por el constructor (en vez de usar
/// rootBundle directamente) para poder probar esta clase sin
/// depender del motor de Flutter.
class PublicacionesLocales implements PublicacionesRepository {
  PublicacionesLocales({
    LectorDeAssets? lector,
    this.ruta = 'assets/data/publicaciones.json',
  }) : _lector = lector ?? rootBundle.loadString;

  final LectorDeAssets _lector;
  final String ruta;

  List<Publicacion>? _cache;

  @override
  Future<List<Publicacion>> obtenerTodas() async {
    final guardado = _cache;
    if (guardado != null) return guardado;

    final crudo = await _lector(ruta);
    final decodificado = jsonDecode(crudo);

    if (decodificado is! List) {
      throw const CampoInvalido(
        '(raíz)',
        'el archivo debe contener una lista',
        null,
      );
    }

    return _cache = decodificado
        .map((e) => Publicacion.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Publicacion?> obtenerPorId(String id) async {
    for (final publicacion in await obtenerTodas()) {
      if (publicacion.id == id) return publicacion;
    }
    return null;
  }

  /// Método propio del dominio: publicaciones activas por barrio.
  Future<List<Publicacion>> buscarActivasPorBarrio(String barrio) async {
    final todas = await obtenerTodas();
    return todas
        .where((p) => p.estaActiva && p.ubicacion.barrio == barrio)
        .toList(growable: false);
  }
}
