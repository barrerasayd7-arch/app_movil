import 'package:flutter_application_1/core/json.dart';

/// En qué punto de su ciclo de vida está una publicación.
///
/// Es una clase sellada: cada estado lleva únicamente los datos que
/// tienen sentido en ese momento (por ejemplo, "Adoptada" exige un
/// nuevo dueño, pero "EnBusqueda" no necesita ningún dato extra).
/// Esto evita combinaciones inválidas que un enum con campos
/// opcionales sí permitiría.
sealed class EstadoPublicacion {
  const EstadoPublicacion();

  /// Convierte el texto "tipo" del JSON en el estado correspondiente.
  /// Es el único lugar donde un String se transforma en un EstadoPublicacion.
  factory EstadoPublicacion.fromJson(Map<String, dynamic> json) {
    final tipo = leerTexto(json, 'tipo');
    return switch (tipo) {
      'perdida' => Perdida(leerFecha(json, 'fechaExtravio')),
      'en_busqueda' => const EnBusqueda(),
      'encontrada' => Encontrada(leerFecha(json, 'fecha')),
      'en_adopcion' => const EnAdopcion(),
      'adoptada' => Adoptada(leerTexto(json, 'nuevoDueno')),
      _ => throw CampoInvalido('estado.tipo', 'no es un estado conocido', tipo),
    };
  }

  Map<String, dynamic> toJson() => switch (this) {
    Perdida(:final fechaExtravio) => {
      'tipo': 'perdida',
      'fechaExtravio': fechaExtravio.toIso8601String(),
    },
    EnBusqueda() => {'tipo': 'en_busqueda'},
    Encontrada(:final fecha) => {
      'tipo': 'encontrada',
      'fecha': fecha.toIso8601String(),
    },
    EnAdopcion() => {'tipo': 'en_adopcion'},
    Adoptada(:final nuevoDueno) => {
      'tipo': 'adoptada',
      'nuevoDueño': nuevoDueno,
    },
  };

  /// Regla de negocio: una publicación resuelta (encontrada o adoptada)
  /// ya no debería mostrarse como activa en la app.
  bool get estaActiva => switch (this) {
    Perdida() || EnBusqueda() || EnAdopcion() => true,
    Encontrada() || Adoptada() => false,
  };

  String get etiqueta => switch (this) {
    Perdida() => 'Perdida',
    EnBusqueda() => 'En búsqueda',
    Encontrada() => 'Encontrada',
    EnAdopcion() => 'En adopción',
    Adoptada(:final nuevoDueno) => 'Adoptada por $nuevoDueno',
  };
}

final class Perdida extends EstadoPublicacion {
  const Perdida(this.fechaExtravio);

  final DateTime fechaExtravio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Perdida && other.fechaExtravio == fechaExtravio;

  @override
  int get hashCode => Object.hash(runtimeType, fechaExtravio);

  @override
  String toString() => 'Perdida($fechaExtravio)';
}

final class EnBusqueda extends EstadoPublicacion {
  const EnBusqueda();

  @override
  bool operator ==(Object other) => other is EnBusqueda;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'EnBusqueda()';
}

final class Encontrada extends EstadoPublicacion {
  const Encontrada(this.fecha);

  final DateTime fecha;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Encontrada && other.fecha == fecha;

  @override
  int get hashCode => Object.hash(runtimeType, fecha);

  @override
  String toString() => 'Encontrada($fecha)';
}

final class EnAdopcion extends EstadoPublicacion {
  const EnAdopcion();

  @override
  bool operator ==(Object other) => other is EnAdopcion;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'EnAdopcion()';
}

final class Adoptada extends EstadoPublicacion {
  const Adoptada(this.nuevoDueno)
    : assert(nuevoDueno != '', 'adoptar exige dueno');

  final String nuevoDueno;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Adoptada && other.nuevoDueno == nuevoDueno;

  @override
  int get hashCode => Object.hash(runtimeType, nuevoDueno);

  @override
  String toString() => 'Adoptada($nuevoDueno)';
}
