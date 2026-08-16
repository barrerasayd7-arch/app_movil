/* Compara dos listas por su contenido, elemento por elemento.
En Dart, dos listas con los mismos elementos NO son iguales con `==`
(se comparan por referencia). Esta función soluciona eso.*/

bool listasIguales<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
