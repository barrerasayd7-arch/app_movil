import 'package:flutter_application_1/core/comparaciones.dart';
import 'package:flutter_application_1/core/json.dart';
import 'package:flutter_application_1/features/publicaciones/domain/estado_publicacion.dart';
import 'package:flutter_application_1/features/publicaciones/domain/mascota.dart';
import 'package:flutter_application_1/features/publicaciones/domain/ubicacion.dart';

/// Una publicación de mascota perdida o en adopción.
///
/// Es la entidad principal del dominio: tiene identidad propia (`id`)
/// y agrupa los datos de la mascota, su ubicación y su estado actual.
class Publicacion {
  const Publicacion({
    required this.id,
    required this.mascota,
    required this.ubicacion,
    required this.creadoEn,
    required this.estado,
    this.fotos = const <String>[],
  });

  factory Publicacion.fromJson(Map<String, dynamic> json) => Publicacion(
    id: leerTexto(json, 'id'),
    mascota: Mascota.fromJson(leerMapa(json, 'mascota')),
    ubicacion: Ubicacion.fromJson(leerMapa(json, 'ubicacion')),
    creadoEn: leerFecha(json, 'creadoEn'),
    estado: EstadoPublicacion.fromJson(leerMapa(json, 'estado')),
    fotos: leerTextos(json, 'fotos'),
  );

  final String id;
  final Mascota mascota;
  final Ubicacion ubicacion;
  final DateTime creadoEn;
  final EstadoPublicacion estado;
  final List<String> fotos;

  Map<String, dynamic> toJson() => {
    'id': id,
    'mascota': mascota.toJson(),
    'ubicacion': ubicacion.toJson(),
    'creadoEn': creadoEn.toUtc().toIso8601String(),
    'estado': estado.toJson(),
    'fotos': fotos,
  };

  // Reglas de negocio: viven aquí y no en la pantalla, para poder
  // probarlas sin necesidad de un widget o un emulador.

  bool get tieneEvidencia => fotos.isNotEmpty;

  bool get estaActiva => estado.estaActiva;

  Duration antiguedad(DateTime ahora) => ahora.difference(creadoEn);

  bool esPublicacionVieja(DateTime ahora) =>
      antiguedad(ahora) > const Duration(days: 60);

  // ── Copia ──────────────────────────────────────────────────────────

  Publicacion copyWith({
    Mascota? mascota,
    Ubicacion? ubicacion,
    EstadoPublicacion? estado,
    List<String>? fotos,
  }) => Publicacion(
    id: id,
    mascota: mascota ?? this.mascota,
    ubicacion: ubicacion ?? this.ubicacion,
    creadoEn: creadoEn,
    estado: estado ?? this.estado,
    fotos: fotos ?? this.fotos,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Publicacion &&
          other.id == id &&
          other.mascota == mascota &&
          other.ubicacion == ubicacion &&
          other.creadoEn == creadoEn &&
          other.estado == estado &&
          listasIguales(other.fotos, fotos);

  @override
  int get hashCode => Object.hash(
    id,
    mascota,
    ubicacion,
    creadoEn,
    estado,
    Object.hashAll(fotos),
  );

  @override
  String toString() =>
      'Publicacion($id, ${mascota.nombre}, ${estado.etiqueta})';
}
