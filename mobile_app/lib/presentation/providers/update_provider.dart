// ¿Hay una versión nueva? Al abrir la app se compara la versión instalada con la del servidor:
//  · available → aviso con "Actualizar" y "Más tarde".
//  · required  → la versión instalada es menor que la mínima: pantalla que obliga a actualizar.
// Sin internet o sin datos, no se molesta a nadie (upToDate).
import 'package:flutter/foundation.dart';

import '../../core/logging/app_logger.dart';
import '../../core/platform/app_platform.dart';
import '../../domain/entities/app_update.dart';
import '../../domain/repositories/update_repository.dart';

enum UpdateStatus { unknown, upToDate, available, required }

class UpdateProvider extends ChangeNotifier {
  UpdateProvider(this._repo, this._platform);
  final UpdateRepository _repo;
  final AppPlatform _platform;

  UpdateStatus status = UpdateStatus.unknown;
  String? installed;
  AppVersionInfo? info;
  bool _dismissed = false;

  /// Mostrar el aviso (no se muestra si la persona tocó "Más tarde" en esta sesión).
  bool get showBanner => status == UpdateStatus.available && !_dismissed;

  Future<void> check() async {
    try {
      installed = await _platform.installedVersion();
      if (installed == null) return; // web o pruebas: no aplica
      final i = await _repo.latest();
      info = i;
      final mine = installed!;
      if (i.minimum != null && compareVersions(mine, i.minimum!) < 0) {
        status = UpdateStatus.required;
      } else if (i.latest != null && compareVersions(mine, i.latest!) < 0) {
        status = UpdateStatus.available;
      } else {
        status = UpdateStatus.upToDate;
      }
      AppLogger.i('Versión instalada $mine · última ${i.latest ?? '?'} · mínima ${i.minimum ?? '-'} → ${status.name}', tag: 'Actualización');
      notifyListeners();
    } catch (e) {
      AppLogger.w('No se pudo revisar si hay versión nueva: $e', tag: 'Actualización');
    }
  }

  /// "Más tarde": se oculta hasta la próxima vez que se abra la app.
  void later() {
    _dismissed = true;
    notifyListeners();
  }

  /// Abre la descarga del APK nuevo. Devuelve false si no se pudo abrir el navegador.
  Future<bool> download() async {
    final url = info?.url ?? '';
    if (url.isEmpty) return false;
    return _platform.openUrl(url);
  }
}
