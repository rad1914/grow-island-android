# grow-island-android — GROW Island (SWF real) corriendo offline en Android

El juego **REAL** de EYEZMAZE — GROW Island (SWF de Flash v6, AVM1) — empaquetado
como app Android **offline**: un solo APK, el juego completo adentro, sin internet.

- **El SWF es el original, byte por byte**: 1,003,140 bytes, descargado de la
  fuente oficial `http://www.eyezmaze.com/game/grow_island.swf`
  (sha256 `35e2c029623f335c772a07f419fc599bd034488600fe583dd37092f70d7a8bd7`,
  md5 `b6aa2df54d4a2c90b41b14bcf6e2fc02`).
- **Paquete:** `com.rad.growisland` · actividad `com.rad.growisland.MainActivity` · etiqueta "Grow Island"
- **Motor:** ruffle-web 0.8.0 (motor Flash en Rust → WebAssembly) dentro de un `WebView`,
  servido por un servidor HTTP local en `127.0.0.1:8765`.
- **Sin Gradle, sin AndroidX, sin NDK:** `aapt2 → javac → d8 → zipalign → apksigner`.
- **Sin archivos nativos** → el mismo APK sirve para arm64/armv7/x86_64.

## Construir

```sh
cd app-web
sh build.sh                        # -> ../artifacts/grow_island.apk (~11 MB, ~1 min)
sh ../scripts/verify-webview-apk.sh
```

Requisitos: Java 17 (`/usr/lib/jvm/java-17-openjdk`, Java 27 NO sirve) y
`env/android-sdk` (no versionado, ver `.gitignore`).
Si `/tmp` es tmpfs llena, exporta `JAVA_TOOL_OPTIONS="-Djava.io.tmpdir=<dir-en-disco>"`
antes de construir (javac falla con "Insufficient space for shared memory").

## Controles

Es un juego de **clics**: tocas los paneles en el orden que quieras y crecen.
La app no necesita pad de teclado — los toques sobre el juego llegan tal cual
al elemento `ruffle-player` (Ruffle traduce touch→mouse). Queda un anillo
visual que sigue al dedo y un chip HIDE (arriba a la izquierda) para quitar
toda la interfaz de la pantalla.

Ficha técnica del SWF (estudio del 2026-12-06): Flash 6 / AVM1, 18 fps, 111
cuadros, escenario 760×640, gráficos vectoriales (1839 DefineShape, 684
DefineSprite), audio en stream, textos en japonés e inglés (selector en el
juego), sin carga externa identificada, sin mecanismo de guardado claro
(referencia ambigua a SharedObject con 'txt'/'V6').

Por qué esta receta y no Adobe AIR: AIR Android no ejecuta AS2 — mismo
descubrimiento que en el proyecto hermano `mario63-android`
(`../mario63-android/reports/FIX-scenes.md`); GROW Island es AVM1 puro y
Ruffle lo interpreta completo.

## Estado honesto

Verificado: estructura del APK (firmas v1+v2+v3, zipalign), el SWF viaja con
sha256 idéntico al original, y el juego **carga y muestra su pantalla real**
(título, instrucciones, PLAY, selector 日本語/ENGLISH) en Chromium real, que es
el motor hermano del WebView. NO verificado todavía: partida completa en
dispositivo físico (nunca hubo teléfono conectado) — la validación final es tuya.

## Mapa

| archivo | rol |
|---|---|
| `app-web/src/com/rad/growisland/MainActivity.java` | Activity: WebView full-screen landscape, servidor local, foco, `SaveBridge` |
| `app-web/src/com/rad/growisland/LocalHttpServer.java` | servidor estático loopback (puerto fijo 8765, MIME correctos) |
| `app-web/assets/www/index.html` | página del jugador + controles táctiles |
| `app-web/assets/www/ruffle/` | ruffle-web 0.8.0 sin modificar |
| `app-web/assets/www/grow_island.swf` | el juego real, intacto |
| `app-web/build.sh` | build de una pieza |
| `scripts/verify-webview-apk.sh` | verificación estructural del APK |
| `host-test/` | arnés que corre el `LocalHttpServer` real fuera del teléfono |
| `evidence/` | capturas y resultados de pruebas |

Créditos del juego: **EYEZMAZE** (onelittlemouse / onky). Este repo solo
contiene el empaquetado técnico para uso personal, no el juego como obra propia.
</content>