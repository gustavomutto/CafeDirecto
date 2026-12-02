// Avisos de versión nueva, por encima de todas las pantallas:
//  · Versión nueva disponible → tarjeta abajo con "Actualizar" y "Más tarde".
//  · Versión obligatoria → pantalla completa que no deja seguir sin actualizar.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_context.dart';
import '../providers/update_provider.dart';

class UpdateGate extends StatelessWidget {
  final Widget child;
  const UpdateGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final u = context.watch<UpdateProvider?>();
    if (u == null) return child;
    return Stack(children: [
      child,
      if (u.status == UpdateStatus.required) const Positioned.fill(child: _UpdateRequired()),
      if (u.status != UpdateStatus.required && u.showBanner)
        Positioned(
          left: 12,
          right: 12,
          bottom: MediaQuery.paddingOf(context).bottom + 84, // encima de la barra de pestañas
          child: const _UpdateBanner(),
        ),
    ]);
  }
}

Future<void> _download(BuildContext context) async {
  final app = context.session;
  final ok = await context.read<UpdateProvider>().download();
  if (!ok) app.showToast(app.tr('No se pudo abrir el navegador', 'Could not open the browser'), '⚠️');
}

class _UpdateBanner extends StatelessWidget {
  const _UpdateBanner();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final app = context.app;
    final u = context.watch<UpdateProvider>();
    return Material(
      color: p.surface,
      elevation: 8,
      shadowColor: Colors.black38,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(p.radius), side: BorderSide(color: p.line)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Icon(Icons.system_update_rounded, color: p.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(app.tr('Hay una versión nueva', 'A new version is available'),
                  style: p.text(size: p.fs - 1, weight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 4),
          Text(
            app.tr('CaféDirecto ${u.info?.latest ?? ''} trae mejoras y correcciones. Tienes la ${u.installed ?? ''}.',
                'CaféDirecto ${u.info?.latest ?? ''} brings improvements and fixes. You have ${u.installed ?? ''}.'),
            style: p.muted(size: 13),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: u.later, child: Text(app.tr('Más tarde', 'Later'))),
            const SizedBox(width: 4),
            FilledButton(onPressed: () => _download(context), child: Text(app.tr('Actualizar', 'Update'))),
          ]),
        ]),
      ),
    );
  }
}

class _UpdateRequired extends StatelessWidget {
  const _UpdateRequired();

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final app = context.app;
    final u = context.watch<UpdateProvider>();
    return Material(
      color: p.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: p.warmSoft, shape: BoxShape.circle),
              child: Icon(Icons.system_update_rounded, size: 44, color: p.primary),
            ),
            const SizedBox(height: 22),
            Text(app.tr('Actualiza CaféDirecto', 'Update CaféDirecto'), textAlign: TextAlign.center, style: p.display(size: 26)),
            const SizedBox(height: 10),
            Text(
              app.tr('Esta versión (${u.installed ?? ''}) ya no funciona con el servidor. Instala la ${u.info?.latest ?? 'nueva versión'} para seguir: tus datos no se pierden.',
                  'This version (${u.installed ?? ''}) no longer works with the server. Install ${u.info?.latest ?? 'the new version'} to continue: your data is safe.'),
              textAlign: TextAlign.center,
              style: p.muted(),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: p.btnH,
              child: FilledButton.icon(
                onPressed: () => _download(context),
                icon: const Icon(Icons.download_rounded),
                label: Text(app.tr('Descargar actualización', 'Download update')),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
