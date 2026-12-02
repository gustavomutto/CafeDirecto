// Versión más reciente de la app (GET /app/version).
import '../../../core/network/api_client.dart';
import '../../../domain/entities/app_update.dart';

class UpdateRemoteDataSource {
  final ApiClient _api;
  UpdateRemoteDataSource(this._api);

  Future<AppVersionInfo> latest() async {
    final m = await _api.getMap('/app/version');
    String? s(Object? v) => v is String && v.trim().isNotEmpty ? v.trim() : null;
    return AppVersionInfo(latest: s(m['latest']), minimum: s(m['minimum']), url: s(m['url']) ?? '');
  }
}
