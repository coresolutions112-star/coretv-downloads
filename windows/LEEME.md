# Core TV Premium 2.0.0 para Windows (64 bits)

## Instalar (recomendado)
1. Descarga **CoreTV-Premium-Setup-2.0.0.exe** y ábrelo.
2. Windows SmartScreen puede decir *"Windows protegió su PC"* porque el instalador aún no lleva firma digital.
   Pulsa **Más información → Ejecutar de todas formas**.
3. Sigue el asistente (en español). No pide permisos de administrador: se instala en
   `%LOCALAPPDATA%\Programs\Core TV Premium` y crea accesos directos en el Escritorio y el menú Inicio.

Para desinstalar: *Configuración → Aplicaciones → Core TV Premium → Desinstalar*.

## Versión portátil
Descomprime **CoreTV-Premium-2.0.0-windows-x64-portable.7z** (con 7-Zip o el Explorador de Windows 11)
y abre `Core TV Premium.exe`. No necesita instalación.

## Requisitos
- Windows 10 u 11 de 64 bits.
- No hace falta instalar Java ni VLC: ambos van incluidos.

## Teclas
| Tecla | Acción |
|---|---|
| Flechas / Tab | Moverse por la interfaz |
| Intro | Aceptar / Reproducir |
| Esc o botón Atrás del ratón | Volver |
| Espacio o K | Pausa |
| F o F11, doble clic | Pantalla completa |
| M | Silencio |
| + / − o rueda del ratón | Volumen |
| Re Pág / Av Pág | Canal anterior / siguiente |
| ← / → | Retroceder / avanzar 10 s |

## Verificar la descarga
En PowerShell:
```
Get-FileHash .\CoreTV-Premium-Setup-2.0.0.exe -Algorithm SHA256
```
Compara el resultado con `SHA256SUMS.txt`.
