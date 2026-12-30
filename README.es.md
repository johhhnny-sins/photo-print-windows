# Imprimir varias fotos en una hoja en Windows: ligero, sin bordes y con vista previa

![Dos manos sostienen una foto impresa junto al título Print Photos](images/banner.png)

[English](README.md) · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · **Español** · [العربية](README.ar.md) · [Français](README.fr.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Română](README.ro.md)

**Ligero. Se abre en 1 segundo. Arrastra las fotos, revisa la hoja, imprime.**

Photo Print es una pequeña herramienta para Windows que coloca varias fotos en una hoja y las imprime en la impresora que ya tienes: 2 o 4 por hoja, o en tamaños reales como 10 × 15 cm, con marcas de corte. Ves la hoja antes de imprimirla. No tiene pegatinas, plantillas ni cuentas, y no hay que instalar nada. Tus fotos se quedan en tu PC y nunca se modifican. La descarga completa ocupa 0,6 MB.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="Deja una propina" height="46"></a>
</p>

**Por qué esta**

- **Tamaños reales**: dos fotos de 10 × 15 cm en una hoja A4, con marcas que indican por dónde cortar
- **Copias por foto**: por ejemplo, 3 de la primera y 1 de la segunda, en una sola impresión
- **Gratis, también para tus trabajos de foto pagados**: sin instalación ni cuenta

> [!NOTE]
> **Versión inicial (0.1), con pruebas sin terminar.** Debería funcionar, pero los tamaños reales aún no se han medido en papel. Imprime primero una sola hoja y comprueba los colores, los bordes y el tamaño antes de imprimir muchas.

![La ventana: las fotos a la izquierda, una hoja con dos fotos de 10 × 15 cm y marcas de corte en el centro, los ajustes a la derecha](images/window.png)

## Qué se ha probado

| Configuración | Resultado |
|---|---|
| Epson L8050 por Wi-Fi, Windows 11 | Impreso por el autor en papel A4 brillante, sin bordes. En ese papel, los colores al 100 % salían demasiado rojos y con una intensidad del 85 % se veían bien. El controlador acepta los 7 tamaños de papel. |
| Tamaños reales (10 × 15 cm, 35 × 45 mm y otros) | Exactos en el archivo que se envía a la impresora. **Aún sin medir en papel.** |
| Brother HL-1210W y Microsoft Print to PDF, Windows 11 | Solo comprobaciones automáticas: número y tamaño de las hojas, opciones que acepta el controlador |
| JPG, PNG, WebP, AVIF, GIF, BMP, TIFF, PDF y archivos con la extensión equivocada | Abiertos y comparados con la hoja enviada a la impresora |
| HEIC | Sin probar |
| Otras impresoras | Sin probar. La lista de papeles y opciones la da el controlador de tu impresora. |
| Windows 10 | Sin probar |

## Qué hace

| Paso | Qué ocurre |
|---|---|
| Abre fotos y PDF | Mira el contenido del archivo, no su extensión. De un PDF añade todas las páginas. Tus archivos no se convierten ni se modifican. |
| Las coloca | Hoja completa, 2 o 4 por hoja, o un tamaño real: 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 9 × 13 cm (3.5 × 5 in), foto de carné de 35 × 45 mm o de 51 × 51 mm (2 × 2 in) |
| Marca por dónde cortar | En los tamaños reales, unas líneas pequeñas alrededor de las fotos indican por dónde cortar |
| Las encaja | **Fill** recorta lo que no cabe; arrastra la foto para elegir qué se conserva. **Whole photo** no recorta nada y deja espacio en blanco. |
| Cuenta | **−** y **+** debajo de cada foto: por ejemplo, 3 de la primera y 1 de la segunda |
| Suaviza los colores | Un valor de **Strength** inferior al 100 % ayuda cuando tu papel da colores demasiado fuertes |
| Consulta a la impresora | Si no puede imprimir sin bordes en ese papel, te avisa antes de imprimir |
| Avisa | Te dice si una foto es demasiado pequeña para el papel y puede verse borrosa |
| Recuerda | La próxima vez encontrarás la misma impresora, el mismo papel y la misma distribución |

Tamaños de papel: A4, Letter, A5, 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 20 × 25 cm (8 × 10 in), 9 × 13 cm (3.5 × 5 in). Verás los que admite tu impresora.

## Requisitos y dependencias

| Qué | ¿Obligatorio? | Cómo conseguirlo |
|---|---|---|
| Windows 10 u 11 | Sí | Probado en Windows 11 |
| Windows PowerShell 5.1 | Sí | Incluido en Windows |
| Una impresora instalada en Windows, con su propio controlador | Sí | En la web del fabricante. La impresión sin bordes y los papeles fotográficos solo aparecen si el controlador los ofrece. |
| Compatibilidad con HEIC, AVIF y WebP | Opcional | Muchos PC ya la tienen. Si un archivo no se abre, el mensaje indica qué instalar desde Microsoft Store: "HEIF Image Extensions", "AV1 Video Extension" o "WebP Image Extensions". |
| Conexión a internet | Solo para la descarga | |

## Inicio rápido

![Cuatro pasos: abrir Start.bat, añadir fotos, elegir el papel, imprimir](images/steps.png)

1. Extrae el ZIP completo. No lo ejecutes desde dentro del archivo comprimido.
2. Abre **Start.bat**. Es posible que Windows muestre una advertencia, porque el archivo viene de internet.
3. Arrastra las fotos a la ventana o pulsa **+ Add files**. También funcionan las carpetas y los PDF.
4. Elige el papel, el tipo de papel y el tamaño de las fotos.
5. Revisa la hoja y pulsa **Print**.

**Para abrir fotos con el botón derecho:** ejecuta **Add to Send To.bat** una sola vez. Después selecciona las fotos en Windows, haz clic con el botón derecho y elige **Mostrar más opciones**, **Enviar a**, **Photo Print**. Para quitarlo, ejecuta `photo-print.ps1 -SendTo off` como se muestra más abajo.

La ventana está en inglés, o en rumano si tu Windows está en rumano.

## Línea de comandos

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

El primer argumento es una foto, un PDF, una carpeta de fotos o un patrón como `"C:\Photos\*.jpg"`. Puedes indicar varios.

- `-Simulate`: muestra el papel, el número de hojas y los avisos, sin imprimir nada
- `-List`: tus impresoras, y los papeles, tipos y calidades de una de ellas
- `-Printer`: una parte del nombre de la impresora. Si no lo indicas, se usa la predeterminada.
- `-Paper`: `A4`, `Letter`, `A5`, `4x6` o `10x15`, `5x7` o `13x18`, `8x10` o `20x25`, `3.5x5` o `9x13`
- `-Type`, `-Quality`: una parte de un nombre de `-List`. Si no los indicas, se usan las preferencias de tu impresora.
- `-PerPage`: `1`, `2` o `4`. `-Copies`: de `1` a `99`.
- `-Size`: un tamaño real con marcas de corte: `4x6` o `10x15`, `5x7` o `13x18`, `3.5x5` o `9x13`, `35x45`, `2x2` o `51x51`. En cada hoja van todas las que quepan. Los dos últimos son tamaños de carné e imprimen hasta 8 copias de cada foto.
- `-Color`: intensidad del color en porcentaje, de `50` a `100`
- `-Whole`: no recorta la foto. `-Margins`: margen blanco en lugar de impresión sin bordes.
- `-Window`: abre la ventana con esas fotos en lugar de imprimirlas

## Úsalo con Claude Code, Codex u otra IA de terminal

[`AGENTS.md`](AGENTS.md) le explica al agente cómo imprimir de forma segura. Codex lo lee automáticamente y Claude Code lo carga a través de `CLAUDE.md`. En cualquier otra herramienta, pídele primero que lea `AGENTS.md`.

> Lee AGENTS.md. Quiero imprimir las fotos de C:\Photos\Trip en papel de 10x15. Ejecuta la simulación, explícame el resultado y pregúntame antes de imprimir.

## ¿Cuánto tarda en abrirse?

| Herramienta | Tiempo hasta que aparece la ventana |
|---|---|
| **Photo Print** | **0,99 s** |
| Epson Photo+ 4.0.4.0 | 6,44 s |

Photo Print se abre 6,5 veces más rápido que Epson Photo+. Mediana de 5 arranques de cada programa, alternados, el 30 de diciembre de 2026: Windows 11, AMD Ryzen 5 5600X, 32 GB de memoria. La velocidad a la que sale el papel depende de tu impresora.

## ¿Cuánto ocupa?

| Herramienta | Tamaño | Qué se midió |
|---|---|---|
| **Photo Print** | **0,6 MB** | El ZIP completo. El programa en sí es un único archivo de texto de 53 KB. |
| IrfanView 4.76 (64-bit) | 4,5 MB | El instalador |
| FastStone Image Viewer 8.5 | 12,5 MB | El instalador |
| Epson Photo+ 4.0.4.0 | 54 MB | La carpeta instalada, 1.035 archivos |

Medido el 30 de diciembre de 2026. Las otras herramientas también hacen más cosas: IrfanView y FastStone son visores de imágenes, y Photo+ ofrece plantillas e impresión en discos. Photo Print no se inicia con Windows ni deja nada funcionando en segundo plano.

## Alternativas

| Herramienta | Mejor si quieres |
|---|---|
| El propio Windows (selecciona fotos, botón derecho, **Imprimir**) | Imprimir rápido sin descargar nada, también con varias fotos por página |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | Plantillas, pegatinas, collages o imprimir en discos y tarjetas con una impresora Epson |

## Preguntas frecuentes

**¿Cómo imprimo 2 o 4 fotos en una hoja en Windows?** Abre **Start.bat**, arrastra las fotos, elige **2 per sheet** o **4 per sheet** en **Photo size** y pulsa **Print**.

**¿Cómo imprimo fotos de 10 × 15 en papel A4 o carta?** Elige el papel A4 o Letter y **10 × 15 cm (4 × 6 in)** en **Photo size**. Caben dos por hoja, con marcas de corte. En los tamaños reales se desactiva la impresión sin bordes, porque ampliaría las fotos.

**¿Puedo imprimir fotos de pasaporte o de carné?** Puedes imprimir el tamaño: 35 × 45 mm o 51 × 51 mm (2 × 2 in). La herramienta no comprueba el tamaño de la cabeza, el fondo ni otras normas, que cambian de un país a otro.

**¿Por qué falta una franja fina en mi foto sin bordes?** Muchos controladores amplían un poco la foto para que no quede ninguna línea blanca. Si el borde es importante, usa **Whole photo** o desactiva **Borderless**.

**Recorta una parte de la foto.** El papel y la foto tienen proporciones distintas. Arrastra la foto en la hoja para elegir qué se conserva, o usa **Whole photo** para conservarla entera.

**¿Puede imprimir archivos WebP o HEIC?** Sí, si Windows puede abrirlos. No hace falta convertirlos antes.

**Los archivos SVG, TGA o de Word no se abren.** Guárdalos antes como JPG, PNG o PDF.

**La opción sin bordes aparece en gris o dice que la impresora no puede.** Eso depende del controlador. Instala el del fabricante, no solo el que añade Windows, o elige otro papel.

**¿Sube mis fotos a internet?** No. El código no se conecta a internet y solo lee tus fotos.

**La ventana no responde mientras imprime.** Si hay muchas hojas, espera hasta que todo se haya enviado a la impresora. Déjala abierta.

## Más herramientas gratuitas

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.es.md): Copia tarjetas SD a dos discos y verifica cada archivo
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.es.md): Exposición y balance de blancos por lotes en Lightroom Classic, aprendidos de tus propias ediciones
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.es.md): Reduce las fotos JPG entregadas a cerca de un tercio, con opción de deshacer
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.es.md): Copia fotos de un móvil Android al PC por USB, con verificación

## Contribuir

Abre un [issue](../../issues) con el modelo de tu impresora, el papel, la versión de Windows y lo que muestra `-Simulate`. No publiques fotos privadas.

¿Tienes una pregunta o una idea? Escríbela en [Discussions](../../discussions).

## Licencia

[PolyForm Noncommercial 1.0.0](LICENSE). Gratis, también para tus propios trabajos de foto y vídeo pagados. Si quieres venderlo, ofrecerlo como servicio o incluirlo en un producto comercial, pregunta antes en un [issue](../../issues). Proyecto independiente, sin relación con Epson, Brother ni Microsoft. Úsalo bajo tu propia responsabilidad.

El banner usa dos fotos de Pixabay ([foto principal](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/), [pulgar hacia arriba](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)), que siguen sujetas a la [licencia de contenido de Pixabay](https://pixabay.com/service/license-summary/). Las fotos de ejemplo de la ventana también son de Pixabay.
