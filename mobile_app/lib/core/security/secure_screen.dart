// H-08 (M9): pantallas protegidas contra capturas y grabaciones.
//
// En Android activa FLAG_SECURE mientras haya al menos una pantalla sensible abierta
// (chat, acuerdos, contraseña). Con la bandera activa, el sistema no permite capturas
// ni grabaciones y la vista de "apps recientes" sale en negro.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class SecureScreen {
  SecureScreen._();

  static const channel = MethodChannel('cafedirecto/pantalla_segura');
  static int _open = 0;

  /// Hay al menos una pantalla sensible abierta.
  static bool get active => _open > 0;

  static void enter() {
    _open++;
    if (_open == 1) _apply(true);
  }

  static void exit() {
    if (_open == 0) return;
    _open--;
    if (_open == 0) _apply(false);
  }

  /// Ejecuta [action] (por ejemplo un diálogo) con la protección activa.
  static Future<T> during<T>(Future<T> Function() action) async {
    enter();
    try {
      return await action();
    } finally {
      exit();
    }
  }

  static Future<void> _apply(bool on) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await channel.invokeMethod<void>('setSecure', on);
    } on MissingPluginException {
      // sin la parte nativa (pruebas o plataforma sin soporte): no hay nada que activar
    } on PlatformException {
      // no debe impedir abrir la pantalla
    }
  }

  @visibleForTesting
  static void resetForTest() => _open = 0;
}

/// Para las pantallas con estado: protege mientras la pantalla está montada.
mixin SecureScreenMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    SecureScreen.enter();
  }

  @override
  void dispose() {
    SecureScreen.exit();
    super.dispose();
  }
}

/// Para envolver pantallas sin estado.
class SecureArea extends StatefulWidget {
  final Widget child;
  const SecureArea({super.key, required this.child});

  @override
  State<SecureArea> createState() => _SecureAreaState();
}

class _SecureAreaState extends State<SecureArea> with SecureScreenMixin {
  @override
  Widget build(BuildContext context) => widget.child;
}
