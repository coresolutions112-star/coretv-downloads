#!/usr/bin/env bash
# Instalador de Clip Studio para Arch Linux: descarga, instala y crea el icono del escritorio.
set -euo pipefail
URL="https://raw.githubusercontent.com/coresolutions112-star/coretv-downloads/main/clip-studio"
DIR="$HOME/clip-studio"
echo "==> Instalando programas necesarios (te pedirá tu contraseña)..."
PAQUETES="ffmpeg ttf-dejavu uv unzip curl xdg-utils deno"
FALTAN="$(pacman -T $PAQUETES || true)"
if [ -n "$FALTAN" ]; then
  # si un repositorio extra (ajeno a Clip Studio) falla, se sigue con los oficiales
  if ! sudo pacman -Syu --needed --noconfirm $FALTAN; then
    echo "==> Un repositorio externo no responde; uso solo los oficiales de Arch..."
    CONF="$(mktemp)"
    awk '/^\[/{s=$0; gsub(/[][]/,"",s); keep=(s=="options"||s=="core"||s=="extra"||s=="multilib")} keep' /etc/pacman.conf > "$CONF"
    sudo pacman --config "$CONF" -Syu --needed --noconfirm $FALTAN
    rm -f "$CONF"
  fi
else
  echo "    (ya estaban instalados)"
fi
# cierra una versión anterior abierta para que arranque la nueva
systemctl --user stop clip-studio 2>/dev/null || true
pkill -f "uvicorn app:app --host" 2>/dev/null || true
echo "==> Descargando Clip Studio..."
TMP=$(mktemp -d)
curl -fL --progress-bar -o "$TMP/clip-studio.zip" "$URL/clip-studio.zip?v=$(date +%s)"
curl -fsSL -o "$TMP/clip-studio.svg" "$URL/clip-studio.svg?v=$(date +%s)"
mkdir -p "$DIR"
# conserva tus datos (carpeta data) si ya estaba instalado
unzip -oq "$TMP/clip-studio.zip" -d "$HOME"
cp "$TMP/clip-studio.svg" "$DIR/icono.svg"
rm -rf "$TMP"
cd "$DIR"
echo "==> Preparando Python e instalando componentes (unos minutos)..."
uv venv --allow-existing --python 3.12 .venv
uv pip install --python .venv -r requirements.txt
echo "==> Creando el servicio (arranca solo, sin terminal)..."
cat > "$DIR/servicio.sh" <<'SVC'
#!/usr/bin/env bash
# Lo ejecuta systemd: actualiza el descargador de YouTube y arranca Clip Studio.
cd "$HOME/clip-studio"
timeout 90 uv pip install --quiet --python .venv -U "yt-dlp[default,curl-cffi]" >/dev/null 2>&1 || true
for b in chrome:google-chrome chromium:chromium brave:BraveSoftware/Brave-Browser vivaldi:vivaldi; do
  if [ -d "$HOME/.config/${b#*:}" ]; then export CLIP_YTDLP_COOKIES_BROWSER="${b%%:*}"; break; fi
done
if [ -z "${CLIP_YTDLP_COOKIES_BROWSER:-}" ] && [ -d "$HOME/.mozilla/firefox" ]; then export CLIP_YTDLP_COOKIES_BROWSER=firefox; fi
# accesible desde el celular en la misma red wifi, pero nunca desde Internet
export CLIP_LAN_ONLY=1
# en tu computadora los clips no se borran solos (1 año); los videos originales, a los 30 días
export CLIP_RENDER_RETENTION_HOURS=8760 CLIP_SOURCE_RETENTION_DAYS=30
exec .venv/bin/uvicorn app:app --host 0.0.0.0 --port 8000
SVC
cat > "$DIR/abrir.sh" <<'LAUNCH'
#!/usr/bin/env bash
systemctl --user start clip-studio 2>/dev/null
for i in $(seq 1 120); do curl -fs http://127.0.0.1:8000/healthz >/dev/null 2>&1 && break; sleep 1; done
xdg-open http://localhost:8000 >/dev/null 2>&1 &
LAUNCH
cat > "$DIR/cerrar.sh" <<'STOP'
#!/usr/bin/env bash
systemctl --user stop clip-studio && echo "Clip Studio detenido."
STOP
chmod +x "$DIR/servicio.sh" "$DIR/abrir.sh" "$DIR/cerrar.sh"
mkdir -p "$HOME/.config/systemd/user"
cat > "$HOME/.config/systemd/user/clip-studio.service" <<UNIT
[Unit]
Description=Clip Studio (Support Core Solutions)
After=network-online.target

[Service]
ExecStart=$DIR/servicio.sh
Restart=always
RestartSec=5
TimeoutStopSec=30

[Install]
WantedBy=default.target
UNIT
# detiene cualquier copia arrancada a mano y activa el servicio
pkill -f "uvicorn app:app --host" 2>/dev/null || true
sleep 1
systemctl --user daemon-reload
systemctl --user enable --now clip-studio
# sigue funcionando aunque cierres sesión (procesos largos de video)
sudo loginctl enable-linger "$USER" || true
# si hay cortafuegos activo, deja entrar al celular por el puerto 8000
if systemctl is-active --quiet firewalld 2>/dev/null; then
  sudo firewall-cmd --permanent --add-port=8000/tcp >/dev/null && sudo firewall-cmd --reload >/dev/null || true
fi
if command -v ufw >/dev/null 2>&1 && sudo ufw status 2>/dev/null | grep -q "Status: active"; then
  sudo ufw allow 8000/tcp >/dev/null || true
fi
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
echo "    Funciona como servicio: arranca solo al encender la computadora,"
echo "    puedes cerrar esta terminal cuando quieras."
IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i=="src") print $(i+1)}')"
if [ -n "$IP" ]; then
  echo
  echo "    DESDE TU IPHONE (conectado al mismo wifi) abre en Safari:"
  echo "        http://$IP:8000"
  echo "    Luego toca Compartir > 'Agregar a inicio' y queda como una app."
  echo "    (En la computadora también verás un código QR para escanear.)"
fi
echo
echo "    Abriéndolo ahora..."
"$DIR/abrir.sh"
