# GROW Island (Android) — lluvia de ideas de depuración — 2026-12-07

Contexto: v1.0.4 arregló el "scaling incorrecto" de v1.0.3 (el marco cuadrado ahora se mide en
píxeles con JS porque el WebView de Android ignora `aspect-ratio`). Falta la confirmación del
teléfono. Estas son las hipótesis, de más probable a menos, con síntoma y prueba de 1 minuto.

## 1. El marco cuadrado no se aplicó en el teléfono (la más probable)

- **Síntoma**: el juego otra vez estirado o recortado; barras negras raras (solo de un lado, o
  el juego descentrado).
- **Por qué podría pasar**: `fitGamebox()` corre al cargar; si el WebView cambia de tamaño
  después (barra de estado que aparece/desaparece, o el modo inmersivo entrando tarde), el
  marco quedó con el tamaño viejo.
- **Prueba en 1 min**: abre la app, mira si el juego está cuadrado y centrado. Gira el teléfono
  (aunque esté fijo en landscape) o sal y vuelve a entrar a la app — si al volver se ve bien,
  es el timing de la medición.
- **Mi arreglo si es eso**: volver a medir también en `visibilitychange` y con un `resize`
  retardado (p. ej. 300 ms después del load), no solo al arrancar.

## 2. Toques que no responden (o responden "a medias")

- **Síntoma**: tocas un panel y no pasa nada; o hay que tocar muy preciso.
- **Prueba**: en la pantalla del juego toca varios paneles (el de alfarería, el del chip) y
  mira si cambian de nivel. Después prueba mantener tocado 1 segundo.
- **Arreglo posible**: mandar también `mousedown/mouseup/click` sintéticos sobre el jugador
  desde el `pointerdown/pointerup` de la página (Ruffle traduce touch→mouse, pero en algunos
  WebView viejos la traducción es imperfecta).

## 3. Sonido (música/efectos que no suenan)

- **Síntoma**: el juego va pero está mudo.
- **Prueba**: sube el volumen de medios (no el de llamada) y toca un panel.
- **Arreglo posible**: el WebView a veces necesita un toque para desbloquear el audio; o el
  `AudioTrack`/HTML5 Audio del Ruffle en segundo plano se suspende cuando la app se pausa.

## 4. La app no abre / se cierra sola

- **Síntoma**: se cierra al tocar "Super Mario 63"… perdón, "Grow Island"; o pantalla en blanco.
- **Prueba**: abre y espera 30 s (el juego pesa ~1 MB + 30 MB de wasm; en teléfonos lentos
  tarda). Si sale la pantalla de diagnóstico (letras sobre negro), **mándame foto**: esa
  pantalla dice exactamente qué falló (servidor, assets, etc.).
- **Arreglo posible**: WebView viejo sin wasm → Ruffle tiene un segundo wasm "MVP" de respaldo
  (ya viene en el APK); si aun así falla, hay que bajar la versión de Ruffle.

## 5. Las barras negras siguen ahí (versión v1.0.3 o el interno del SWF)

- **Síntoma**: barras negras notables a los lados aunque esté "cuadrado".
- **Dato**: el SWF dibuja ~20 px de negro por dentro (su propio escalado); el resto del negro
  es el fondo de la app. Si las barras son grandes y desiguales → es la hipótesis 1.

## 6. El guardado no persiste

- **Síntoma**: cierras la app y el juego vuelve a empezar.
- **Prueba**: juega, cierra la app, ábrela.
- **Arreglo posible**: revisar el espejo `SaveBridge` (snapshot cada 8 s); este juego quizá ni
  usa SharedObject (el estudio no encontró uno claro), así que podría no haber nada que guardar.

## 7. Detalle cosmético conocido

- La pastilla de estado dice "loaded – press A / tap START" (heredado de Mario). No rompe nada.

## Cómo acotar rápido (mándame esto)

1. ¿Qué versión instalaste? (Ajustes → Apps → Grow Island → versión: debe decir 1.0.4)
2. ¿Qué ves EXACTO? (una captua como la última vez vale por mil palabras)
3. ¿Toca los paneles y crecen, o no responden?