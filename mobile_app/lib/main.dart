// CaféDirecto · app Android conectada a la API en Railway.
//
// Estructura por capas:
//   core/          configuración, cliente HTTP, logs, avisos del teléfono, tema y utilidades
//   domain/        entidades y contratos de repositorios (no sabe nada de HTTP ni de Flutter)
//   data/          DTOs (JSON ⇄ entidades), fuentes de datos (API, teléfono) e implementación de repositorios
//   presentation/  providers (estado), pantallas y widgets
//   app/           inyección de dependencias, rutas y el widget principal
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/di.dart';
import 'core/config/env.dart';
import 'core/logging/app_logger.dart';
import 'core/notifications/local_notifications.dart';
import 'presentation/providers/app_context.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Una versión publicada con un servidor http:// no arranca: los datos viajarían sin cifrar (H-06).
  final insecure = insecureApiUrlReason(apiUrl, release: kReleaseMode);
  if (insecure != null) throw StateError(insecure);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Errores de dibujo (Flutter) y errores asíncronos sin capturar: quedan en el registro
  // en lugar de cerrar la app sin dejar rastro.
  FlutterError.onError = (details) {
    AppLogger.e('Error de Flutter', tag: 'Flutter', error: details.exception, stack: details.stack);
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.e('Error sin capturar', tag: 'App', error: error, stack: stack);
    return true;
  };

  // Al tocar un aviso del teléfono, abrir la pantalla correspondiente.
  LocalNotifications.instance.onTap = (route) => navKey.currentState?.pushNamed(route);
  await LocalNotifications.instance.init();

  final deps = AppDependencies.create();
  await deps.appearance.load(); // antes del primer cuadro, para no parpadear de claro a oscuro
  await deps.session.restore();
  unawaited(deps.catalog.load()); // regiones del servidor, sin hacer esperar el arranque
  unawaited(deps.updates.check()); // ¿hay versión nueva? (avisa o, si es obligatoria, pide actualizar)
  deps.wireSession();
  AppLogger.i('App iniciada · sesión: ${deps.session.loggedIn ? 'usuario ${deps.session.user!.id}' : 'ninguna'}');

  runApp(CafeDirectoApp(deps: deps));
}
