<div align="center">

# 🎖️ Call of Duty Online — Offline Edition

**Bringing a closed online game back as an offline game you open with one click.**
**Un juego en línea que cerró, de vuelta sin conexión y con un solo clic.**

![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011-0078D6)
![Game](https://img.shields.io/badge/Game-3.19.26.22-1f6feb)
![Server](https://img.shields.io/badge/Local%20server-CODOL%20Ember-E25822)
![Code](https://img.shields.io/badge/Code-PowerShell%20%2B%20C%23%20%2B%20GSC-5391FE)
![Language](https://img.shields.io/badge/Language-Espa%C3%B1ol-8A2BE2)
![Status](https://img.shields.io/badge/Status-Active%20development-success)

<img src="capturas/portada.jpg" alt="Call of Duty Online, prueba de versión v0.01, proyecto de fans no oficial" width="100%">

[🇬🇧 English](#-english) · [🇪🇸 Español](#-español)

</div>

---

## 🇬🇧 English

### 📖 What is this?

_Call of Duty Online_ was a PC game released only in mainland China. Its servers closed in 2021. The community project **CODOL Ember** runs a local server that lets the 3.19.26.22 client start again.

This project builds on top of it: a **playable story mission**, a clearer menu, a player profile screen, a **single desktop icon** and an installer. No server window, no commands.

> 🎯 **In one sentence:** double-click the icon and play offline, with a campaign mission included.

<img src="capturas/lobby.jpg" alt="Lobby" width="100%">

<sub><i>The lobby, in Spanish, with a fresh level 1 profile.</i></sub>

### ✨ What's new

- **Story mission “Zona del accidente” (Crash Site):** five objectives on the Crash map, opened from the Campaign menu.
- **One icon:** starts the local server hidden and opens the game directly.
- **Player profile:** pick your name, start from zero or with everything unlocked, and choose whether to play the tutorial.
- **Unavailable modes** show a padlock and “PRÓXIMAMENTE” (coming soon) instead of failing.
- **Loading screen, intro video and full screen** on every start.
- **Installer and repack:** a classic wizard that can pack everything into verified `.bin` files.

### 🪖 The mission

<img src="capturas/mision.jpg" alt="Zona del accidente" width="100%">

<sub><i>Step 5 of 5: get to the roof.</i></sub>

| Step | Objective |
|---|---|
| 1 | Reach the office on the second floor |
| 2 | Connect the device to the computer |
| 3 | Defend the area while the data downloads |
| 4 | Return to the crashed helicopter and plant the explosives |
| 5 | Climb to the roof and hold until the rescue arrives |

It runs on top of the Survival mode: the waves provide the enemies and our script provides the objectives.

### 🧩 The technical problem

| Obstacle | Solution |
|---|---|
| **The story missions don't run on the local server** | A new GSC script rebuilds one on top of a Survival match. |
| **Ember checks its files when it starts** | The mission is loaded after that check and the originals are restored on exit. |
| **The menu is compiled Flash (GFX / ActionScript 3)** | A small bytecode editor adds the campaign entry, the padlocks and shorter names. |
| **Starting the game takes several windows** | A script presses the start button and hides the launcher. |
| **Paths are fixed to one folder** | The installer rewrites them, so the copy works on its own. |

```mermaid
flowchart LR
    I["🖱️ CODOL icon"] --> H["historia.ps1"]
    H -->|"starts hidden"| S["Ember local server"]
    H -->|"opens"| J["Game client"]
    S <-->|"127.0.0.1"| J
    H -.->|"on exit"| O["Original files restored"]
```

### 🎮 Screens

<table>
  <tr>
    <td width="50%" valign="top"><img src="capturas/perfil.jpg" alt="👤 Player profile"><br><sub><b>👤 Player profile</b> — shown the first time you play.</sub></td>
    <td width="50%" valign="top"><img src="capturas/instalador.jpg" alt="📦 Installer"><br><sub><b>📦 Installer</b> — packs and verifies the .bin files.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="capturas/modos.jpg" alt="🔒 Game modes"><br><sub><b>🔒 Game modes</b> — unavailable ones are marked.</sub></td>
    <td width="50%" valign="top"><img src="capturas/zombis.jpg" alt="🧟 Zombies"><br><sub><b>🧟 Zombies</b> — one of the modes of the original game.</sub></td>
  </tr>
</table>

### ✅ Status

| Feature | Status |
|---|---|
| One-click start and Spanish menu | ✅ Working |
| Mission, steps 1 to 4 | ✅ Played in the game |
| Mission, roof and ending | 🧪 Being tested |
| Profile, intro video and full screen | 🧪 Being tested |
| Installer and `.bin` repack | 🧪 Being tested |

### 📁 What's in this repository

| Folder | Contents |
|---|---|
| [`codigo/mision/`](codigo/mision) | The mission script (GSC) |
| [`codigo/juego/`](codigo/juego) | One-click start, loading screen, intro and profile |
| [`codigo/menu/`](codigo/menu) | Menu bytecode tools (Python) |
| [`codigo/instalador/`](codigo/instalador) | Installer, repack and uninstaller |
| `capturas/` | Screenshots |

**This repository does not contain the game**, the Ember server, the video or any save file. The code works on a copy you already have.

### 🗺️ Roadmap

- Finish testing the ending of the mission.
- Next mission: “Contacto”, on the Favela map.
- Recommended graphics settings for each PC.
- Open more of the modes marked “coming soon”.

### 🙏 Credits & thanks

- **CODOL Ember (余火工坊)** and its contributors — the local server that makes this possible. It has its own **non-commercial** license.
- **[nucleur16/cod-offline-1.1.1.13](https://github.com/nucleur16/cod-offline-1.1.1.13)** — reference for the original mission locations.
- _Call of Duty Online_ was developed by **Raven Software** and **Activision Shanghai** and published by **Tencent**. All rights to the game, its art and trademarks belong to their owners.

### ⚖️ Legal & preservation note

This is a **non-profit fan project** for **preservation and study**. It is not affiliated with or endorsed by Activision or Tencent. It must not be sold.

---

## 🇪🇸 Español

### 📖 ¿Qué es esto?

_Call of Duty Online_ fue un juego de PC que solo salió en China continental. Sus servidores cerraron en 2021. El proyecto de la comunidad **CODOL Ember** crea un servidor local que permite volver a abrir el cliente 3.19.26.22.

Este proyecto se apoya en él y agrega una **misión de historia jugable**, un menú más claro, una pantalla de perfil, **un solo icono en el escritorio** y un instalador. Sin ventanas del servidor y sin comandos.

> 🎯 **Resumen en una frase:** doble clic en el icono y a jugar sin conexión, con una misión de campaña incluida.

<img src="capturas/lobby.jpg" alt="Lobby" width="100%">

<sub><i>El lobby en español, con un perfil nuevo de nivel 1.</i></sub>

### ✨ Novedades

- **Misión de historia “Zona del accidente”:** cinco objetivos en el mapa Crash, desde el menú Campaña.
- **Un solo icono:** inicia el servidor local oculto y abre el juego directo.
- **Perfil del jugador:** eliges tu nombre, si empiezas desde cero o con todo desbloqueado, y si quieres el tutorial.
- **Los modos no disponibles** muestran un candado y “PRÓXIMAMENTE” en vez de fallar.
- **Pantalla de carga, video de inicio y pantalla completa** cada vez que abres.
- **Instalador y reempaquetado:** un asistente clásico que puede juntar todo en archivos `.bin` comprobados.

### 🪖 La misión

<img src="capturas/mision.jpg" alt="Zona del accidente" width="100%">

<sub><i>Paso 5 de 5: llegar a la azotea.</i></sub>

| Paso | Objetivo |
|---|---|
| 1 | Llegar a la oficina del segundo piso |
| 2 | Conectar el equipo a la computadora |
| 3 | Defender la zona mientras se descargan los datos |
| 4 | Volver al helicóptero caído y poner los explosivos |
| 5 | Subir a la azotea y aguantar hasta el rescate |

Funciona sobre el modo Supervivencia: las oleadas ponen a los enemigos y nuestro guion pone los objetivos.

### 🧩 El problema técnico

| Obstáculo | Solución |
|---|---|
| **Las misiones de historia no funcionan en el servidor local** | Un guion GSC nuevo reconstruye una sobre una partida de Supervivencia. |
| **Ember revisa sus archivos al iniciar** | La misión se carga después de esa revisión y al salir vuelven los originales. |
| **El menú es Flash compilado (GFX / ActionScript 3)** | Un pequeño editor de bytecode agrega la campaña, los candados y nombres más cortos. |
| **Abrir el juego pide pasar por varias ventanas** | Un guion aprieta el botón de inicio y oculta el lanzador. |
| **Las rutas están fijas a una carpeta** | El instalador las reescribe para que la copia funcione sola. |

```mermaid
flowchart LR
    I["🖱️ Icono CODOL"] --> H["historia.ps1"]
    H -->|"inicia oculto"| S["Servidor local Ember"]
    H -->|"abre"| J["Cliente del juego"]
    S <-->|"127.0.0.1"| J
    H -.->|"al salir"| O["Vuelven los archivos originales"]
```

### 🎮 Pantallas

<table>
  <tr>
    <td width="50%" valign="top"><img src="capturas/perfil.jpg" alt="👤 Perfil del jugador"><br><sub><b>👤 Perfil del jugador</b> — sale la primera vez que juegas.</sub></td>
    <td width="50%" valign="top"><img src="capturas/instalador.jpg" alt="📦 Instalador"><br><sub><b>📦 Instalador</b> — arma y comprueba los .bin.</sub></td>
  </tr>
  <tr>
    <td width="50%" valign="top"><img src="capturas/modos.jpg" alt="🔒 Modos de juego"><br><sub><b>🔒 Modos de juego</b> — los no disponibles están marcados.</sub></td>
    <td width="50%" valign="top"><img src="capturas/zombis.jpg" alt="🧟 Zombis"><br><sub><b>🧟 Zombis</b> — uno de los modos del juego original.</sub></td>
  </tr>
</table>

### ✅ Estado

| Función | Estado |
|---|---|
| Inicio con un clic y menú en español | ✅ Funciona |
| Misión, pasos 1 al 4 | ✅ Jugados en el juego |
| Misión, azotea y final | 🧪 En prueba |
| Perfil, video de inicio y pantalla completa | 🧪 En prueba |
| Instalador y reempaquetado `.bin` | 🧪 En prueba |

### 📁 Qué hay en este repositorio

| Carpeta | Contenido |
|---|---|
| [`codigo/mision/`](codigo/mision) | El guion de la misión (GSC) |
| [`codigo/juego/`](codigo/juego) | Inicio con un clic, pantalla de carga, video y perfil |
| [`codigo/menu/`](codigo/menu) | Herramientas para el bytecode del menú (Python) |
| [`codigo/instalador/`](codigo/instalador) | Instalador, reempaquetado y desinstalador |
| `capturas/` | Imágenes |

**Este repositorio no contiene el juego**, ni el servidor Ember, ni el video, ni partidas guardadas. El código trabaja sobre una copia que ya tengas.

### 🗺️ Hoja de ruta

- Terminar de probar el final de la misión.
- Próxima misión: “Contacto”, en el mapa Favela.
- Gráficos recomendados para cada PC.
- Abrir más modos de los que dicen “próximamente”.

### 🙏 Créditos y agradecimientos

- **CODOL Ember (余火工坊)** y sus colaboradores — el servidor local que hace posible todo esto. Tiene su propia licencia **no comercial**.
- **[nucleur16/cod-offline-1.1.1.13](https://github.com/nucleur16/cod-offline-1.1.1.13)** — referencia para los puntos de la misión original.
- _Call of Duty Online_ fue desarrollado por **Raven Software** y **Activision Shanghai**, y publicado por **Tencent**. Todos los derechos del juego, su arte y sus marcas pertenecen a sus dueños.

### ⚖️ Nota legal y de preservación

Este es un **proyecto de fans, sin ánimo de lucro**, con fines de **preservación y estudio**. No está afiliado a Activision ni a Tencent, ni cuenta con su respaldo. No se puede vender.

<div align="center">

**Made with ❤️ so a great game isn't lost · Hecho con ❤️ para que un gran juego no se pierda.**

</div>
