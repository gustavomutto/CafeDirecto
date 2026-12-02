/// Lo que dice el servidor sobre las versiones de la app.
class AppVersionInfo {
  /// Última versión publicada (null si no se sabe).
  final String? latest;

  /// Versión mínima que puede seguir usándose (null si no hay mínima).
  final String? minimum;

  /// Enlace para descargar la versión nueva.
  final String url;

  const AppVersionInfo({this.latest, this.minimum, required this.url});
}

/// Compara versiones tipo 3.10.2: negativo si a < b, 0 si son iguales, positivo si a > b.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v.trim().replaceFirst(RegExp('^[vV]'), '').split('.').map((n) => int.tryParse(n) ?? 0).toList();
  final pa = parts(a), pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < pa.length ? pa[i] : 0) - (i < pb.length ? pb[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}
