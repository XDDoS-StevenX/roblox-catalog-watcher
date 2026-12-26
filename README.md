# roblox-catalog-watcher

Vigila una categoria del catalogo de Roblox, avisa por Discord cuando aparece
un item nuevo o cuando uno se retira de venta, y empuja el cambio en vivo a
tu juego via Open Cloud MessagingService.

## 1. Consigue el `CATALOG_QUERY`

1. Abre https://www.roblox.com/catalog en tu navegador
2. Filtra por la categoria/subcategoria que quieres vigilar (ej. Sombreros)
3. Abre las DevTools del navegador (F12) -> pestana **Network**
4. Recarga la pagina o cambia el filtro, busca una peticion a
   `catalog.roblox.com/v1/search/items/details?...`
5. Copia todo lo que va despues del `?` en la URL — eso es tu `CATALOG_QUERY`
   (ejemplo: `category=11&subcategory=9&sortType=3&limit=30`)

## 2. Variables de entorno

Copia `.env.example` a `.env` y completa:

- `ROBLOX_API_KEY` — tu Open Cloud API Key (permiso Messaging Service > Publish)
- `UNIVERSE_ID` — el Universe ID de tu experiencia
- `DISCORD_WEBHOOK_URL` — el webhook del canal de Discord
- `CATALOG_QUERY` — lo que sacaste en el paso 1
- `POLL_INTERVAL_MS` — cada cuanto revisa (45000 = 45s es un buen default,
  no lo bajes demasiado para no pegarle muy fuerte a la API publica)

## 3. Correr localmente (para probar)

```bash
npm install
npm start
```

Deberias ver logs de "Nuevo item detectado" o simplemente el ciclo corriendo
sin cambios si nada nuevo aparecio.

## 4. Desplegar en Render

1. Sube esta carpeta a un repo de GitHub (privado esta bien)
2. En Render: **New +** -> **Background Worker** (NO "Web Service" — este
   proceso no escucha peticiones HTTP entrantes, solo hace polling saliente)
3. Conecta el repo
4. Build command: `npm install`
5. Start command: `npm start`
6. En **Environment**, agrega las mismas variables del `.env` (nunca subas
   el `.env` al repo — agrega un `.gitignore` con `.env` y `state.json`)
7. Deploy

### Sobre la persistencia (`state.json`)

Un Background Worker de Render sin disco persistente tiene filesystem
efimero: si Render reinicia el proceso (deploy nuevo, restart, etc.) el
archivo `state.json` se pierde y el bot va a "redescubrir" todos los items
como si fueran nuevos una vez, generando notificaciones duplicadas.

Para evitarlo, cuando quieras pasar esto a produccion en serio:
- Agrega un **Render Disk** (Persistent Disk) montado en `/data`, y cambia
  `STATE_FILE` en `index.js` a `/data/state.json`, o
- Migra el estado a una key-value store externa (ej. Upstash Redis, tiene
  capa gratuita y es sencillo de integrar)

Para una primera version / pruebas, dejarlo como esta (archivo local) es
suficiente.

## 5. Lado Roblox

Los scripts del juego (`CatalogUpdateListener` y el resto) viven solo en Roblox
Studio, dentro del place "Roblox Sale Place". Ya no se guarda una copia aca:
la que habia estaba desactualizada por meses y podia pisar el script real si
alguien la pegaba en Studio. El juego recibe los avisos del bot por
MessagingService (topic `ItemCatalogUpdate`) y lee el estado de Upstash con un
token de solo lectura.

## Título en vivo

Apagado por defecto: el nombre se queda en `Sale Place`. Con la variable de GitHub `LIVE_TITLE=on`, el bot cambia el nombre del juego a `Sale Place [3 NEW ITEMS]` mientras haya accesorios nuevos de las últimas 24 horas, y lo devuelve a `Sale Place` cuando no queda ninguno. Cambia como mucho una vez cada 30 minutos.

- La API key `ROBLOX_API_KEY` necesita el permiso **universe.place:write** sobre el juego (Creator Dashboard > Open Cloud > API Keys).
- `LIVE_TITLE_DRY_RUN=true` solo escribe en el log el nombre que pondría.
- `LIVE_TITLE_BASE` cambia el nombre base (por defecto `Sale Place`).
- Roblox responde 409 mientras el lugar está abierto en Team Create; el bot reintenta en el job siguiente.

## Videos automáticos de sombreros

`videos/` graba un video vertical narrado de cada accesorio importante de Roblox (1.000 Robux o más, o Limited, nuevo o que vuelve a la venta) y lo publica en TikTok y YouTube Shorts con [Buffer](https://buffer.com). Corre en su propio workflow, `Videos de sombreros`: del bot solo lee el estado, así que un fallo aquí no toca la detección ni los avisos.

**No publica nada** hasta que exista el secreto `BUFFER_API_KEY`, la clave de Buffer, que dura un año como máximo. Desde ese momento publica solo.

Variables opcionales:

- `VIDEOS`: con el valor `off` apaga los videos.
- `VIDEOS_IDIOMAS`: `en,es` (por defecto, dos videos), `en`, `es` o `both` (uno en inglés con los dos subtítulos).
- `VIDEOS_CUENTA_ES`: usuario de la cuenta en español (por defecto `salearchiveespanol`). Los videos en español van solo a esa cuenta y los demás a las otras.

Cada 10 corridas del bot (unos 20 minutos) mira si hay algo nuevo, con un máximo de un video cada 20 horas. Antes de publicar vuelve a consultar el catálogo: si cambió el precio, el nombre o la venta, no publica. Un objeto se anota como hecho antes de enviarlo, para no repetirlo nunca, y se deja después de tres intentos fallidos. Lo suyo se guarda en la clave de Upstash `roblox-catalog-watcher:videos`.

- **Probar sin publicar:** Actions > Videos de sombreros > Run workflow, con el número del objeto. El video queda como archivo descargable de esa corrida.
- **Datos:** el catálogo oficial y, solo si el número y el precio coinciden, las fechas de roblox.fandom.com. Si falta un dato, la historia sigue sin esa frase. Si el modelo 3D es privado, se usa la imagen oficial.
- **Familias:** si el sombrero es de una familia conocida (Valkyrie, Dominus...), cuenta cuál fue el primero, el más caro, uno de los más raros y su puesto por precio. El puesto solo sale si se pudieron mirar todos los de la familia.
- **Voz:** narra Kokoro, gratis. Con el secreto `ELEVENLABS_API_KEY` y una voz elegida en `videos/voces.json` (`chosen`), narra ElevenLabs; si la clave falta, falla o se acaban los créditos, vuelve Kokoro y la corrida deja un aviso. Para comparar voces: Actions > Muestras de voces > Run workflow, y se descarga el archivo `voces`.
- **Luz:** solo se usan cielos clásicos claros y con color (`videos/cielos.json`).
- **Fiel al original:** antes de grabar, cada objeto 3D se compara con su imagen oficial del catálogo. Si el color o el brillo se alejan demasiado, sale la imagen oficial en lugar del 3D y la corrida deja un aviso. Las comparaciones quedan junto al video descargable.
- **Efectos:** la voz solo nombra los que trae el modelo (nieve, fuego, niebla, transparencia...).
- **Reglas:** `cd videos && npm install && npm test`.
- GitHub apaga los horarios de un repositorio público tras 60 días sin cambios; se reactivan en la pestaña Actions.

## Aviso diario a jugadores

Roblox entrega como mucho un aviso por día por jugador, así que el bot manda uno solo por día (UTC), con el lanzamiento más caro:

- R$ 10.000 o más: sale en el acto.
- De R$ 1.000 a R$ 9.999: espera 15 minutos por si llega algo mejor.
- Menos de R$ 1.000: espera 60 minutos.

Los tiempos y precios están al principio de `drop-alerts.js`.

## Notas

- La API publica de `catalog.roblox.com` no requiere API key para
  busquedas/lectura, pero no tiene SLA garantizado — puede cambiar sin aviso.
  Si Render te reporta errores 403/429 seguidos, baja la frecuencia
  (`POLL_INTERVAL_MS`) o agrega un `User-Agent` mas especifico.
- La deteccion de "retirado de venta" hace una llamada extra de
  confirmacion antes de avisar, para evitar falsos positivos por paginacion.
- Node 18+ trae `fetch` nativo, no hace falta instalar `node-fetch`.
