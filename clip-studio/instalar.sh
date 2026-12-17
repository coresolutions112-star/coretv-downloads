#!/usr/bin/env bash
# Instalador de Clip Studio para Arch Linux: descarga, instala y crea el icono del escritorio.
set -euo pipefail
URL="https://raw.githubusercontent.com/coresolutions112-star/coretv-downloads/main/clip-studio"
DIR="$HOME/clip-studio"
echo "==> Instalando programas necesarios (te pedirá tu contraseña)..."
sudo pacman -Syu --needed --noconfirm ffmpeg ttf-dejavu uv unzip curl xdg-utils deno
# cierra una versión anterior abierta para que arranque la nueva
pkill -f "uvicorn app:app --host 127.0.0.1 --port 8000" 2>/dev/null || true
echo "==> Descargando Clip Studio..."
TMP=$(mktemp -d)
curl -fL --progress-bar -o "$TMP/clip-studio.zip" "$URL/clip-studio.zip"
curl -fsSL -o "$TMP/clip-studio.svg" "$URL/clip-studio.svg"
mkdir -p "$DIR"
# conserva tus datos (carpeta data) si ya estaba instalado
unzip -oq "$TMP/clip-studio.zip" -d "$HOME"
cp "$TMP/clip-studio.svg" "$DIR/icono.svg"
rm -rf "$TMP"
cd "$DIR"
echo "==> Preparando Python e instalando componentes (unos minutos)..."
uv venv --allow-existing --python 3.12 .venv
uv pip install --python .venv -r requirements.txt
echo "==> Creando el lanzador..."
cat > "$DIR/abrir.sh" <<'LAUNCH'
#!/usr/bin/env bash
cd "$HOME/clip-studio"
# YouTube cambia a menudo: se actualiza el descargador al abrir (si falla, se sigue igual)
timeout 90 uv pip install --quiet --python .venv -U "yt-dlp[default,curl-cffi]" >/dev/null 2>&1 || true
# Último recurso para YouTube: tu propia sesión del navegador (nunca sale de tu equipo)
for b in chrome:google-chrome chromium:chromium brave:BraveSoftware/Brave-Browser vivaldi:vivaldi; do
  [ -d "$HOME/.config/${b#*:}" ] && export CLIP_YTDLP_COOKIES_BROWSER="${b%%:*}" && break
done
[ -z "${CLIP_YTDLP_COOKIES_BROWSER:-}" ] && [ -d "$HOME/.mozilla/firefox" ] && export CLIP_YTDLP_COOKIES_BROWSER=firefox
if ! curl -fs http://127.0.0.1:8000/healthz >/dev/null 2>&1; then
  nohup .venv/bin/uvicorn app:app --host 127.0.0.1 --port 8000 > "$HOME/clip-studio/registro.log" 2>&1 &
  for i in $(seq 1 30); do curl -fs http://127.0.0.1:8000/healthz >/dev/null 2>&1 && break; sleep 1; done
fi
xdg-open http://localhost:8000 >/dev/null 2>&1 &
LAUNCH
cat > "$DIR/cerrar.sh" <<'STOP'
#!/usr/bin/env bash
pkill -f "uvicorn app:app --host 127.0.0.1 --port 8000" && echo "Clip Studio cerrado."
STOP
chmod +x "$DIR/abrir.sh" "$DIR/cerrar.sh"
DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
mkdir -p "$DESK" "$HOME/.local/share/applications"
ENTRY="[Desktop Entry]
Type=Application
Name=Clip Studio
Comment=Cortos verticales para redes (Support Core Solutions)
Exec=$DIR/abrir.sh
Icon=$DIR/icono.svg
Terminal=false
Categories=AudioVideo;Video;"
printf '%s\n' "$ENTRY" > "$HOME/.local/share/applications/clip-studio.desktop"
printf '%s\n' "$ENTRY" > "$DESK/clip-studio.desktop"
chmod +x "$DESK/clip-studio.desktop" "$HOME/.local/share/applications/clip-studio.desktop"
gio set "$DESK/clip-studio.desktop" metadata::trusted true 2>/dev/null || true
echo
echo "==> ¡Listo! Clip Studio está instalado."
echo "    Icono en el escritorio y en el menú de aplicaciones: 'Clip Studio'."
echo "    Abriéndolo ahora..."
"$DIR/abrir.sh"
