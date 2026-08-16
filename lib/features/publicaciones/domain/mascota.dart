import 'package:flutter_application_1/core/json.dart';

/// Los datos de la mascota reportada en una publicación.
///
/// Es un objeto de valor: no tiene identidad propia, se compara por
/// contenido. Dos mascotas con los mismos datos son "la misma info".
class Mascota {
  const Mascota({
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edadMeses,
  });

  factory Mascota.fromJson(Map<String, dynamic> json) => Mascota(
    nombre: leerTexto(json, 'nombre'),
    especie: leerTexto(json, 'especie'),
    raza: leerTexto(json, 'raza'),
    edadMeses: leerEntero(json, 'edadMeses'),
  );

  final String nombre;
  final String especie;
  final String raza;
  final int edadMeses;

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'especie': especie,
    'raza': raza,
    'edadMeses': edadMeses,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Mascota &&
          other.nombre == nombre &&
          other.especie == especie &&
          other.raza == raza &&
          other.edadMeses == edadMeses;

  @override
  int get hashCode => Object.hash(nombre, especie, raza, edadMeses);

  @override
  String toString() => 'Mascota($nombre, $especie, $raza, $edadMeses meses)';
}
