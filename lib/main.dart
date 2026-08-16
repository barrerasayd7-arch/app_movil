import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/publicaciones/data/publicaciones_locales.dart';
import 'package:flutter_application_1/features/publicaciones/domain/publicacion.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Mascotas',
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: const PantallaPublicaciones(),
      );
}

class PantallaPublicaciones extends StatefulWidget {
  const PantallaPublicaciones({super.key});

  @override
  State<PantallaPublicaciones> createState() => _PantallaPublicacionesState();
}

class _PantallaPublicacionesState extends State<PantallaPublicaciones> {
  // `late final` en el campo: el Future se crea UNA sola vez.
  late final Future<List<Publicacion>> _publicaciones =
      PublicacionesLocales().obtenerTodas();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mascotas perdidas / en adopción')),
        body: FutureBuilder<List<Publicacion>>(
          future: _publicaciones,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('No se pudo leer:\n${snapshot.error}'));
            }

            final publicaciones = snapshot.data ?? const <Publicacion>[];
            return ListView.separated(
              itemCount: publicaciones.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final pub = publicaciones[i];
                return ListTile(
                  leading: Icon(
                    pub.mascota.especie == 'gato'
                        ? Icons.pets
                        : Icons.pets_outlined,
                  ),
                  title: Text(pub.mascota.nombre),
                  subtitle: Text(
                    '${pub.mascota.raza} · ${pub.ubicacion.barrio} · ${pub.estado.etiqueta}',
                  ),
                  trailing: pub.tieneEvidencia
                      ? const Icon(Icons.photo_outlined)
                      : null,
                );
              },
            );
          },
        ),
      );
}