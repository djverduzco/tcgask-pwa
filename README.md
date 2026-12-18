# TCGask PWA (demo)

Demo de una PWA que consume la [API de TCGask](https://github.com/djverduzco/TCGask-API).
Es un cliente aparte: la API no se modifica.

Diseño simple inspirado en LocalSend (Material 3), en claro u oscuro según el sistema. En Chrome
instalado en escritorio (Windows, macOS, Linux, ChromeOS) toma el color de acento del sistema
(`AccentColor`); en Android Chrome todavía no lo expone, así que ahí usa una paleta rosa/vino tipo LocalSend.

HTML, CSS y JavaScript sin dependencias ni compilación. Se puede instalar desde Chrome
(computadora y Android) y funciona sin conexión para lo que ya se cargó; la API siempre va a la red.

![Pantallas](docs/pantallas.png)

## Pantallas

- **Mis cartas**: colección guardada en el dispositivo (localStorage), con cantidades, valor total
  (TCGplayer USD y aproximado en Cardmarket EUR), filtro, orden y actualización de precios.
- **Búsqueda**: por nombre, por id de carta (`base1-4` abre la carta directo), por expansión y número;
  lista de expansiones. El detalle muestra ataques y precios, y permite agregar a Mis cartas.
- **Escanear**: cámara con marco del tamaño de una carta; recorta la zona del marco y la envía a
  `POST /api/v1/cards/scan`. También acepta fotos de la galería (si pasan de 5 MB se reducen en el navegador),
  linterna donde el equipo la soporta y escaneos recientes con su valor total.
- **Ajustes**: registro (`POST /api/v1/clients`), llave del dispositivo, crear, listar y revocar llaves,
  preferencias (idioma, agregar lo escaneado automáticamente), estado de la API, exportar e importar la colección.

### Pantallas de error

Cada error muestra el código HTTP, el código de la API (`unauthorized`, `low_confidence`, `rate_limited`…),
qué pasó en palabras simples, el detalle del servidor, el `X-Request-ID` y la acción que corresponde
(reintentar, ir a Ajustes, tomar otra foto; en 429 espera el `Retry-After`). Cubre 400, 401, 404, 413, 422,
429, 5xx, sin internet y API inalcanzable.


## Cómo funciona con la API

La app y la API comparten origen: nginx sirve la app y reenvía `/api/`, `/docs` y `/openapi.json` al gateway
de TCGask. Así la API no necesita CORS ni cambios. El encabezado `CF-Connecting-IP` de Cloudflare pasa tal cual,
por lo que el límite de registros por IP del gateway sigue funcionando.

```
Navegador ──HTTPS──> Cloudflare Tunnel ──> nginx :8250 ──/api/──> gateway TCGask :8240
                                              └── archivos de la PWA (public/)
```

## Desplegar en el servidor de la API

En el mismo servidor donde corre la API (con `GATEWAY_BIND=127.0.0.1`):

```bash
git clone https://github.com/djverduzco/tcgask-pwa.git ~/tcgask-pwa
cd ~/tcgask-pwa
docker compose up -d --build
curl -s http://127.0.0.1:8250/api/v1/health   # debe responder el gateway
```

El contenedor usa la red del host: escucha en `127.0.0.1:8250` y llega al gateway en `127.0.0.1:8240`.
Variables (en `.env` o en el entorno): `PWA_LISTEN` (por defecto `127.0.0.1:8250`) y
`API_UPSTREAM` (por defecto `http://127.0.0.1:8240`).

Luego, en Cloudflare Zero Trust, agregue al túnel un *public hostname* nuevo, por ejemplo
`tcgask-app.nodewaypoint.com` → `http://localhost:8250`. La cámara y la instalación requieren HTTPS,
que pone Cloudflare.

## Probar en local

- **Con Docker, contra la API de producción**:
  ```bash
  docker build -t tcgask-pwa .
  docker run --rm -p 8250:80 -e API_UPSTREAM=https://tcgask.nodewaypoint.com tcgask-pwa
  ```
  y abrir `http://localhost:8250` (en `localhost` la cámara funciona sin HTTPS).
- **Contra la API local** (`python scripts/run_local.py` en el repo de la API): `docker compose up --build`
  en Linux, o `docker run` con `-e API_UPSTREAM=http://host.docker.internal:8240` en Windows/macOS.

## Estructura

```
public/            la PWA (index.html, styles.css, app.js, sw.js, manifest.json, icons/)
nginx/             plantilla de configuración de nginx (sirve la app y reenvía la API)
Dockerfile         imagen nginx:alpine
docker-compose.yml despliegue junto a la API
docs/              capturas
```

Proyecto escolar sin relación con The Pokémon Company ni Nintendo. Datos de [TCGdex](https://tcgdex.dev).

## Licencia

MIT. Ver [LICENSE](LICENSE).
