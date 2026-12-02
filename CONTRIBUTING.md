# Cómo trabajar en CaféDirecto

Guía corta para el equipo (Gustavo, Robert, Marlon) y para quien se sume.

## Ramas

| Rama | Para qué |
| --- | --- |
| `main` | Versión estable para entregar. Solo entra por *pull request* revisado. |
| `gustavo` | Integración: aquí se juntan los cambios. **Railway despliega el servidor desde esta rama.** |
| `Robert`, `marlon-martinez` | Trabajo de cada integrante. |

Flujo recomendado:

1. Antes de empezar, trae lo último: `git pull origin gustavo`.
2. Trabaja en tu rama y haz commits pequeños con mensajes claros, en español, que digan **qué** y **por qué**
   (por ejemplo: `Acuerdos: el comprador confirma la entrega`).
3. Sube tu rama y abre un *pull request* hacia `gustavo`. GitHub Actions revisa todo solo (ver abajo).
4. Cuando esté verde y alguien lo revisó, se fusiona. Para una entrega, se abre un *pull request* de `gustavo` a `main`.

> No subas archivos sueltos con "Add files via upload" encima de carpetas del proyecto: se pierde el historial
> y es fácil pisar el trabajo de otro. Los documentos van en `docs/`.

## Antes de subir

```bash
# Servidor
cd server
npm install
npm run lint            # estilo y errores comunes
npm test                # 148 pruebas de la API (necesita PostgreSQL; ver README)

# App
cd mobile_app
flutter pub get
flutter analyze         # debe decir "No issues found!"
flutter test
```

## Qué revisa GitHub Actions en cada cambio

- **Servidor:** ESLint, `npm audit` (vulnerabilidades altas bloquean) y las pruebas de la API contra PostgreSQL real.
- **App:** `flutter analyze` estricto (también las sugerencias), `flutter test` y que el APK compile.
  El APK de cada cambio queda en *Actions → (la ejecución) → Artifacts* durante 14 días (requiere cuenta de GitHub).
- Las dependencias se actualizan a mano, revisando antes que no rompan nada (`npm outdated`, `flutter pub outdated`).

## Publicar una versión nueva de la app

Para que el equipo y los usuarios de prueba descarguen el APK con el enlace fijo del README:

1. Sube el número en `mobile_app/pubspec.yaml` (por ejemplo `version: 3.3.1+8`; el número después de `+`
   siempre crece), haz commit y súbelo a `gustavo`.
2. En GitHub: **Releases → Draft a new release**.
   - *Choose a tag*: `v3.3.1` (**igual** a la versión de `pubspec.yaml`; si no coincide, CI no publica) y
     **Create new tag on publish**; *Target*: `gustavo`.
   - Título `CaféDirecto v3.3.1` y, si quieres, las novedades.
   - **Publish release**.
3. GitHub Actions compila, prueba, **firma con la clave de lanzamiento** (secretos `ANDROID_KEYSTORE_*`,
   ver `docs/PUBLICAR_EN_PLAY.md`) y adjunta `CafeDirecto.apk` al Release (unos 10 minutos).
4. En menos de 15 minutos **todas las apps instaladas avisan** "Hay una versión nueva" (lo consultan en
   `GET /app/version`). Como siempre va firmada con la misma clave, se instala encima, sin desinstalar.

**Actualización obligatoria:** si una versión vieja ya no debe usarse (por ejemplo, cambió algo del servidor
que la rompe), en Railway → *Variables* crea `APP_MIN_VERSION` con la versión mínima (por ejemplo `3.3.1`).
Las apps por debajo muestran una pantalla que no deja seguir sin actualizar.

## Reglas del código

**App (Flutter)** — arquitectura por capas (ver `docs/ARQUITECTURA.md`):

- Las pantallas **no** llaman HTTP: usan un repositorio (`context.repo<LotRepository>()`) o un provider.
- El JSON del servidor se convierte en entidades con un **DTO** en `lib/data/dtos/`.
- Todo texto visible va en los dos idiomas: `app.tr('Español', 'English')`.
- Colores siempre desde `context.pal` (nunca `Colors.white` o `Color(0x…)` sobre fondos de la app): así funcionan los modos neutro y oscuro.
- Usa `AppLogger` en lugar de `print`.
- Lógica nueva con estado → un `ChangeNotifier` en `presentation/providers/` con su prueba en `test/`.

**Servidor (Node.js)**:

- Rutas en `src/routes/`, reglas de negocio en `src/services/`, JSON de salida en `src/serialize.js`.
- Todo dato que llega se valida (`inRange`, `str`, `optId`…) y toda foto que se usa debe ser de quien la usa (`assertOwnImages`).
- Mensaje de error nuevo → agrega su versión en inglés en `src/lib/i18n.js` (la prueba `test/v4.test.mjs` lo exige).
- Consultas siempre con parámetros (`$1, $2…`), nunca concatenando texto.
- Cambios de la base: agregar al final de `src/schema.sql` de forma idempotente (`IF NOT EXISTS`) y actualizar el diccionario de datos.

## Secretos

Nunca se suben: `JWT_SECRET`, `MEDIA_SECRET`, claves de DeepL/Google/Resend, `android/key.properties`, archivos `.jks`.
Las variables del servidor se configuran en Railway (*Variables*).
