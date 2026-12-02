// Funciones del teléfono para las actualizaciones: qué versión está instalada y abrir el enlace
// de descarga. En Android las resuelve MainActivity.kt (canal "cafedirecto/app").
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class AppPlatform {
  /// Versión instalada, por ejemplo "3.3.0" (null si no se puede saber, como en la web).
  Future<String?> installedVersion();

  /// Abre el enlace en el navegador. Devuelve false si no se pudo.
  Future<bool> openUrl(String url);
}

class MethodChannelAppPlatform implements AppPlatform {
  static const _channel = MethodChannel('cafedirecto/app');

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> installedVersion() async {
    if (!_android) return null;
    try {
      final m = await _channel.invokeMapMethod<String, Object?>('version');
      final name = m?['name'] as String?;
      return (name == null || name.isEmpty) ? null : name;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> openUrl(String url) async {
    if (!_android) return false;
    try {
      return await _channel.invokeMethod<bool>('openUrl', url) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
