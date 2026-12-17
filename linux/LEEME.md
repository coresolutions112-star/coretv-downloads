# Core TV Premium 2.0.0 para Linux

Programa nativo de escritorio con la misma interfaz que la app de TV: Destacados, Canales,
Películas, Series, Adultos con PIN, Buscar y Cuenta. Reproduce con VLC dentro de la ventana.

## Qué archivo usar

| Sistema | Archivo | Cómo instalar |
|---|---|---|
| **Arch Linux**, Manjaro, EndeavourOS | `arch/PKGBUILD` | `makepkg -si` en la carpeta del PKGBUILD (descarga el resto solo) |
| Cualquier distribución (sin instalar) | `CoreTV-Premium-2.0.0-x86_64.AppImage` | `chmod +x` y doble clic |
| Cualquier distribución (instalar para tu usuario) | `CoreTV-Premium-2.0.0-linux-x86_64.tar.gz` | descomprimir y `./instalar.sh` |
| Ubuntu, Debian, Mint, Pop!_OS | `coretv-premium_2.0.0_amd64.deb` | `sudo apt install ./coretv-premium_2.0.0_amd64.deb` |
| Fedora, openSUSE | `coretv-premium-2.0.0-1.x86_64.rpm` | `sudo dnf install ./coretv-premium-2.0.0-1.x86_64.rpm` |

Requisito: **VLC** del sistema (el `.deb`, el `.rpm` y el PKGBUILD lo instalan solos).
Con el AppImage o el `.tar.gz`: Arch `sudo pacman -S vlc` · Ubuntu `sudo apt install vlc` ·
Fedora `sudo dnf install vlc`. Si falta, la app lo avisa al reproducir.

Java va incluido (no hace falta instalarlo). Funciona en equipos x86_64 con glibc 2.17 o más
nueva (prácticamente cualquier distribución actual), en X11 y en Wayland (vía XWayland).

## Teclas

- Flechas: moverse · Intro: elegir · Esc: volver · Tab: siguiente campo
- Reproductor: Espacio pausa · F / F11 / doble clic pantalla completa · M silencio ·
  rueda o + / − volumen · ← / → 10 segundos · Re Pág / Av Pág cambiar canal

## Comprobado

- 39 pruebas automáticas (cliente Xtream, sesión, biblioteca, PIN, idiomas) en verde.
- Recorrido completo con teclado real en una demostración con proveedor simulado:
  inicio de sesión, Destacados con carátulas, canales, reproducción en vivo con guía,
  películas con dos idiomas de audio y subtítulos, PIN parental, búsqueda, pantalla completa 1080p.
- `.deb` instalado y abierto; AppImage abierto; VLC probado dentro del Java incluido.
- La dirección del servicio no aparece legible en ningún paquete.

No comprobado aquí: tu cuenta real (sin credenciales en este entorno) y `makepkg` en Arch
(el PKGBUILD se validó, pero esta máquina es Ubuntu).

## Sumas SHA-256

Ver `paquetes/SHA256SUMS.txt`.
