# ADR 0064: Versión para navegador exportada desde Godot

- Estado: aceptada
- Fecha: 28-dic-2026
- Relacionadas: 0001 (motor), 0023 (exportar al fusionar), 0031 (pasos con dirección)

## Contexto

El director pidió estudiar el paso a JavaScript y, con el estudio delante, eligió exportar el juego
actual a web desde Godot en vez de reescribirlo. El juego sigue siendo para PC, con teclado y ratón.

## Decisión

- **Preajuste «Web»** en `export_presets.cfg`, sin hilos: así funciona en cualquier alojamiento, sin
  cabeceras especiales. `exportar.yml` comprueba en cada fusión que se exporta sin errores.
- **Abrirlo en local:** `tools/web/JUGAR.bat` y `servidor.ps1`. Un navegador no abre el juego con
  doble clic en `index.html`; hace falta un servidor. Este solo atiende al propio equipo y usa el
  PowerShell de Windows. La exportación va en una carpeta `juego/` junto a ellos.
- **Sin publicar.** Ponerlo en una página de Internet lo decide el director.

## Sonido

| Qué pasaba en el navegador | Qué se hace |
|---|---|
| La música no se oía. En la web de Godot 4.7.2, `AudioServer.add_bus()` inserta el bus en otro sitio y `Master` deja de ser el primero: las salidas acaban en bucle | Los buses se crean con `AudioServer.bus_count += 1`, que los pone en orden. En Windows es igual |
| Los filtros (pared, radio, eco, distorsión) no se aplican: Godot reproduce por defecto con el navegador | Los sonidos con filtro los mezcla Godot (`AudioMixer.playback_for`). El resto sigue por el navegador, que no se entrecorta si el juego va lento |

De paso se corrige un fallo que también estaba en Windows: con dos cambios de música seguidos, el
fundido del primero paraba la pista del segundo y el juego se quedaba en silencio.

## Comprobado

En la nube, sin gráfica real ni altavoces (el sonido se mide en la salida del navegador):

- Chromium: arranca, suena la música, guarda, y al cerrar y volver ofrece «Continuar» y entra.
- Firefox 153: arranca, se mueve y guarda. El sonido no se ha medido.
- F1, Esc, Tab, Espacio, C, X y el clic derecho llegan al juego y no al navegador.
- `servidor.ps1` con PowerShell 7 en Linux.

**Sin comprobar:** Windows, Edge, Safari, una gráfica real y una partida larga.

## Límites

- Va más lento que en Windows: la lógica costó 5,4 ms por paso frente a 3,2 ms en la ciudad.
- Pesa unos 83 MB, unos 47 comprimidos.
- La partida se guarda en ese navegador y esa dirección. Se pierde al borrar los datos del sitio y no
  se comparte con la versión de Windows.
- El sonido empieza con el primer clic o tecla: lo exigen los navegadores.
