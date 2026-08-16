import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/json.dart';
import 'package:flutter_application_1/features/publicaciones/domain/estado_publicacion.dart';
import 'package:flutter_application_1/features/publicaciones/domain/mascota.dart';
import 'package:flutter_application_1/features/publicaciones/domain/publicacion.dart';
import 'package:flutter_application_1/features/publicaciones/domain/ubicacion.dart';

Publicacion ejemplo({EstadoPublicacion? estado, List<String>? fotos}) =>
    Publicacion(
      id: 'pub-001',
      mascota: const Mascota(
        nombre: 'Firulais',
        especie: 'perro',
        raza: 'criollo',
        edadMeses: 24,
      ),
      ubicacion: const Ubicacion(
        latitud: 10.4631,
        longitud: -73.2532,
        barrio: 'Centro',
      ),
      creadoEn: DateTime.utc(2026, 8, 10, 19, 5),
      estado: estado ?? const EnBusqueda(),
      fotos: fotos ?? const <String>[],
    );

void main() {
  group('serialización', () {
    test(
      'una publicación sobrevive la ida y vuelta a JSON sin perder nada',
      () {
        final original = ejemplo(
          estado: Perdida(DateTime.utc(2026, 8, 10, 15, 0)),
          fotos: const ['https://ejemplo.co/f/1.jpg'],
        );

        final texto = jsonEncode(original.toJson());
        final vuelta = Publicacion.fromJson(
          jsonDecode(texto) as Map<String, dynamic>,
        );

        expect(vuelta, equals(original));
      },
    );

    test('una publicación sin la clave fotos se lee con la lista vacía', () {
      final json = ejemplo().toJson()..remove('fotos');
      expect(Publicacion.fromJson(json).fotos, isEmpty);
    });

    test('una publicación sin nombre de mascota dice QUÉ campo falló', () {
      final json = ejemplo().toJson();
      (json['mascota'] as Map<String, dynamic>).remove('nombre');

      expect(
        () => Publicacion.fromJson(json),
        throwsA(isA<CampoInvalido>().having((e) => e.campo, 'campo', 'nombre')),
      );
    });

    test('una fecha que no es ISO 8601 se rechaza', () {
      final json = ejemplo().toJson()..['creadoEn'] = '10 de agosto';
      expect(() => Publicacion.fromJson(json), throwsA(isA<CampoInvalido>()));
    });

    test('la hora se conserva en UTC y no se corre cinco horas', () {
      final json = ejemplo().toJson();
      expect(json['creadoEn'], '2026-08-10T19:05:00.000Z');
    });
  });

  group('igualdad', () {
    test('dos publicaciones con los mismos datos son iguales', () {
      expect(ejemplo(), equals(ejemplo()));
    });

    test('dos publicaciones iguales comparten hashCode', () {
      expect(ejemplo().hashCode, equals(ejemplo().hashCode));
      expect({ejemplo(), ejemplo()}.length, 1);
    });

    test('dos publicaciones con fotos distintas NO son iguales', () {
      expect(
        ejemplo(fotos: const ['a']),
        isNot(equals(ejemplo(fotos: const ['b']))),
      );
    });

    test('copyWith cambia solo lo que se le pasa', () {
      final original = ejemplo();
      final copia = original.copyWith(estado: const EnAdopcion());

      expect(copia.estado, const EnAdopcion());
      expect(copia.id, original.id);
      expect(copia.creadoEn, original.creadoEn);
    });
  });

  group('reglas de negocio', () {
    test('una publicación adoptada ya no está activa', () {
      expect(
        ejemplo(estado: const Adoptada('Laura Gómez')).estaActiva,
        isFalse,
      );
    });

    test('una publicación en búsqueda sí está activa', () {
      expect(ejemplo(estado: const EnBusqueda()).estaActiva, isTrue);
    });

    test('una publicación de hace 70 días se considera vieja', () {
      final ahora = DateTime.utc(2026, 10, 19);
      expect(ejemplo().esPublicacionVieja(ahora), isTrue);
    });

    test('la etiqueta de una adopción incluye el nuevo dueño', () {
      expect(const Adoptada('Laura Gómez').etiqueta, contains('Laura Gómez'));
    });
  });
}
