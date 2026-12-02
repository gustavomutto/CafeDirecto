// Pruebas del aviso de versión nueva.
import 'package:cafedirecto/core/platform/app_platform.dart';
import 'package:cafedirecto/domain/entities/app_update.dart';
import 'package:cafedirecto/domain/repositories/update_repository.dart';
import 'package:cafedirecto/presentation/providers/update_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class _Server implements UpdateRepository {
  AppVersionInfo? info;
  _Server([this.info]);
  @override
  Future<AppVersionInfo> latest() async {
    if (info == null) throw Exception('sin internet');
    return info!;
  }
}

class _Phone implements AppPlatform {
  final String? version;
  String? opened;
  _Phone(this.version);
  @override
  Future<String?> installedVersion() async => version;
  @override
  Future<bool> openUrl(String url) async {
    opened = url;
    return true;
  }
}

const _url = 'https://github.com/gustavomutto/CafeDirecto/releases/latest/download/CafeDirecto.apk';

void main() {
  test('compara versiones como números', () {
    expect(compareVersions('3.2.0', '3.3.0'), lessThan(0));
    expect(compareVersions('3.10.0', '3.9.9'), greaterThan(0));
    expect(compareVersions('v3.3', '3.3.0'), 0);
  });

  test('versión nueva: aviso con "Más tarde" y descarga', () async {
    final phone = _Phone('3.2.0');
    final u = UpdateProvider(_Server(const AppVersionInfo(latest: '3.3.0', url: _url)), phone);
    await u.check();
    expect(u.status, UpdateStatus.available);
    expect(u.showBanner, isTrue);

    expect(await u.download(), isTrue);
    expect(phone.opened, _url);

    u.later();
    expect(u.showBanner, isFalse);
    expect(u.status, UpdateStatus.available); // sigue disponible, solo se ocultó
  });

  test('por debajo de la mínima: obliga a actualizar', () async {
    final u = UpdateProvider(_Server(const AppVersionInfo(latest: '3.4.0', minimum: '3.3.0', url: _url)), _Phone('3.2.0'));
    await u.check();
    expect(u.status, UpdateStatus.required);
  });

  test('al día, sin internet o en la web: no molesta', () async {
    final same = UpdateProvider(_Server(const AppVersionInfo(latest: '3.3.0', minimum: '3.0.0', url: _url)), _Phone('3.3.0'));
    await same.check();
    expect(same.status, UpdateStatus.upToDate);
    expect(same.showBanner, isFalse);

    final offline = UpdateProvider(_Server(), _Phone('3.2.0'));
    await offline.check();
    expect(offline.status, UpdateStatus.unknown);

    final web = UpdateProvider(_Server(const AppVersionInfo(latest: '9.9.9', url: _url)), _Phone(null));
    await web.check();
    expect(web.status, UpdateStatus.unknown);
  });

  test('sin versión publicada todavía: no avisa', () async {
    final u = UpdateProvider(_Server(const AppVersionInfo(url: _url)), _Phone('3.2.0'));
    await u.check();
    expect(u.status, UpdateStatus.upToDate);
  });
}
