import '../entities/app_update.dart';

/// Pregunta al servidor cuál es la última versión de la app y la mínima permitida.
abstract class UpdateRepository {
  Future<AppVersionInfo> latest();
}
