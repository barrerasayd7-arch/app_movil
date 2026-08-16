import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_application_1/features/publicaciones/data/publicaciones_locales.dart';
import 'package:flutter_application_1/core/json.dart';

const _json = '''
[
  {
    "id": "pub-001",
    "mascota": { "nombre": "Firulais", "especie": "perro", "raza": "criollo", "edadMeses": 24 },
    "ubicacion": { "latitud": 10.4631, "longitud": -73.2532, "barrio": "Centro" },
    "creadoEn": "2026-08-10T19:05:00Z",
    "estado": { "tipo": "en_busqueda" }
  }
]
''';

void main() {
  test('lee la lista completa del archivo', () async {
    final repo = PublicacionesLocales(lector: (_) async => _json);
    expect((await repo.obtenerTodas()).length, 1);
  });

  test('busca por id y devuelve null cuando no está', () async {
    final repo = PublicacionesLocales(lector: (_) async => _json);
    expect((await repo.obtenerPorId('pub-001'))?.mascota.nombre, 'Firulais');
    expect(await repo.obtenerPorId('no-existe'), isNull);
  });

  test('un archivo que no es una lista se rechaza', () async {
    final repo = PublicacionesLocales(lector: (_) async => '{"a": 1}');
    expect(repo.obtenerTodas(), throwsA(isA<CampoInvalido>()));
  });

  test(
    'el asset declarado en pubspec existe y el modelo lo entiende',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final repo = PublicacionesLocales(lector: rootBundle.loadString);
      expect((await repo.obtenerTodas()).length, greaterThanOrEqualTo(3));
    },
  );
}
