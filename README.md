# forest-dot

<p align="center">
  <strong>Un entorno de escritorio personalizado para Arch Linux</strong><br>
  <sub>Hyprland · Waybar · QuickShell · Neovim · Shell tooling</sub>
</p>

<p align="center">
  <img alt="Arch Linux" src="https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white">
  <img alt="Hyprland" src="https://img.shields.io/badge/WM-Hyprland-58E1FF?logo=hyprland&logoColor=111111">
  <img alt="Lua" src="https://img.shields.io/badge/Config-Lua-2C2D72?logo=lua&logoColor=white">
  <img alt="QML" src="https://img.shields.io/badge/UI-QML-41CD52?logo=qt&logoColor=white">
</p>

**forest-dot** reúne mis configuraciones (*dotfiles*), herramientas y pequeños componentes propios para construir un entorno de trabajo sobre **Arch Linux**. El proyecto combina una experiencia visual coherente —inspirada en una paleta forestal— con controles de escritorio, automatizaciones y herramientas orientadas al desarrollo.

No es únicamente una colección de temas: incluye configuración del gestor de ventanas, panel, notificaciones, lanzador de aplicaciones, terminal, editor y un centro de control desarrollado con QML y Python.

## Objetivos

- Mantener un entorno Linux personalizado, consistente y cómodo para el trabajo diario.
- Centralizar configuraciones para facilitar su mantenimiento, versionado y reutilización.
- Integrar herramientas nativas de Wayland con scripts para automatizar tareas del escritorio.
- Desarrollar componentes propios cuando la configuración estándar no cubre una necesidad.

## Componentes principales

| Área | Herramienta | Responsabilidad |
|---|---|---|
| Gestor de ventanas | **Hyprland** | Composición Wayland, ventanas, workspaces, reglas, animaciones y atajos. |
| Panel | **Waybar** | Estado del sistema, workspaces, reloj, batería, red, audio y controles rápidos. |
| Centro de control | **QuickShell** | Interfaz propia en QML para energía, brillo, sonido, Wi-Fi y Bluetooth. |
| Notificaciones | **SwayNC** | Notificaciones y centro de control con widgets multimedia y de volumen. |
| Lanzador | **Wofi** | Búsqueda y ejecución de aplicaciones. |
| Bloqueo e inactividad | **Hyprlock / Hypridle** | Pantalla de bloqueo y bloqueo automático por inactividad. |
| Terminal | **Kitty** | Emulador de terminal con tipografía y paleta personalizadas. |
| Shell | **Zsh + Oh My Zsh** | Shell interactiva con plugins de Git, autocompletado sugerido y resaltado de sintaxis. |
| Prompt | **Starship** | Prompt contextual con información de Git y lenguajes/herramientas de desarrollo. |
| Editor | **Neovim** | Entorno de edición modular en Lua, gestionado con lazy.nvim. |
| Información del sistema | **Fastfetch** | Resumen del equipo con identidad visual propia. |
| Listado de archivos | **Eza** | Listados y árbol de directorios con tema de colores personalizado. |

## Funcionalidades

### Hyprland y sesión gráfica

La configuración principal se encuentra en `hypr/hyprland.lua` y está preparada para **Hyprland 0.56.2**.

Incluye:

- Layout Dwindle, separación entre ventanas y bordes personalizados.
- Esquinas redondeadas, sombras, transparencia y desenfoque.
- Curvas y animaciones personalizadas para ventanas y workspaces.
- Distribución de teclado latinoamericano.
- Reglas específicas para Waypaper y capas de SwayNC.
- Atajos para abrir Kitty, Wofi y Thunar; cerrar ventanas; cambiar de workspace; bloquear la sesión y controlar brillo y volumen.
- Inicio automático de Waybar, SwayNC, Waypaper, Hypridle, QuickShell, Hyprsunset y el agente de autenticación.

La sesión también contempla bloqueo automático después de 15 minutos de inactividad y una configuración independiente para Hyprlock y Hyprsunset.

### Waybar: información y controles del escritorio

El panel se organiza en tres zonas:

- **Izquierda:** indicador de Arch Linux, aplicaciones abiertas y workspaces.
- **Centro:** reproductor multimedia, visualizador de audio basado en CAVA y reloj.
- **Derecha:** batería, memoria, red, Bluetooth, volumen, notificaciones y acceso al centro de control.

Los módulos multimedia utilizan scripts propios en Bash para presentar información del reproductor y transformar la salida de CAVA en un visualizador para el panel.

### QuickShell: centro de control propio

`quickshell/donosty-power/` contiene una interfaz desarrollada con **QML**. Su estructura separa la composición de la interfaz, el tema visual y controles especializados.

Entre sus componentes versionados se encuentran:

- `shell.qml`: interfaz principal.
- `Theme.qml`: identidad visual.
- `BrightnessControl.qml`: control de brillo.
- `SoundControl.qml`: control de audio.
- `PowerButton.qml` y `ControlButton.qml`: controles de acciones.
- Scripts Python para gestionar funciones de Wi-Fi y Bluetooth.

El objetivo es disponer de un punto de acceso visual a controles frecuentes del equipo, integrado con la sesión Hyprland.

### Notificaciones y lanzador

SwayNC utiliza un tema CSS propio y configura widgets para título, reproductor MPRIS, volumen, modo No Molestar y notificaciones. Wofi proporciona un lanzador centrado con búsqueda e iconos de aplicaciones.

### Terminal y herramientas de desarrollo

La experiencia de terminal combina:

- **Kitty:** JetBrainsMono Nerd Font, transparencia, colores ANSI y pestañas personalizadas.
- **Zsh:** Oh My Zsh con plugins de Git, zsh-autosuggestions y zsh-syntax-highlighting.
- **Starship:** prompt de dos líneas con usuario, directorio, estado de Git y detección de tecnologías como Python, Node.js, Rust, Go, Lua, Java, Kubernetes y Docker.
- **Eza:** tema YAML para distinguir directorios, ejecutables, enlaces, archivos y permisos.
- **Fastfetch:** resumen del sistema con módulos de hardware, software, red y paleta de colores.

### Neovim

La configuración está organizada en Lua y utiliza **lazy.nvim** como gestor de plugins. Incluye configuración de tema propio y módulos para:

- Bufferline, para navegación entre buffers.
- Lualine, para la barra de estado.
- Neo-tree, para explorar archivos.
- Telescope, para búsqueda de archivos, texto, buffers y documentación.
- Iconos para la interfaz del editor.

El tema `forest-anime` define grupos de resaltado para sintaxis, selección, ventanas flotantes, diagnósticos y Git.

## Identidad visual

El tema **Forest / Emerald / Cream** mantiene una paleta compartida entre Hyprland, Kitty, Starship, Fastfetch, Eza, Wofi, SwayNC y Neovim.

| Color | Código | Uso |
|---|---|---|
| Negro bosque | `#0B1710` | Fondos principales |
| Gris bosque | `#304638` | Bordes y superficies |
| Verde oscuro | `#3F7E4D` | Acentos y separadores |
| Verde principal | `#7FBE5B` | Elementos activos |
| Verde claro | `#B6D87A` | Resaltados |
| Beige | `#D8C77A` | Acento secundario |
| Blanco cálido | `#F2F3E8` | Texto principal |

## Automatizaciones y scripts

| Archivo | Función |
|---|---|
| `battery-alert/battery-alert.sh` | Supervisa el nivel de batería y envía notificaciones al 20% y 10%. |
| `waybar/scripts/player.sh` | Obtiene información del reproductor multimedia para Waybar. |
| `waybar/scripts/cava_dynamic.sh` | Adapta la visualización de CAVA al módulo personalizado del panel. |
| `quickshell/donosty-power/scripts/wifi.py` | Funcionalidad de red Wi-Fi para QuickShell. |
| `quickshell/donosty-power/scripts/bluetooth.py` | Funcionalidad Bluetooth para QuickShell. |

El script de batería consulta UPower y evita repetir la misma alerta mientras el equipo continúa descargándose. Al detectar carga, restablece el estado de las alertas.

## Estructura del repositorio

```text
forest-dot/
├── battery-alert/          # Alertas de batería
├── eza/                    # Tema de colores para Eza
├── fastfetch/              # Configuración de Fastfetch
├── hypr/                   # Hyprland, Hyprlock, Hypridle y Hyprsunset
├── kitty/                  # Configuración del terminal
├── nvim/                   # Neovim: Lua, tema y plugins
├── quickshell/
│   └── donosty-power/      # Centro de control QML y scripts Python
├── swaync/                 # Centro de notificaciones y estilos
├── waybar/                 # Panel, estilos y scripts
├── wofi/                   # Lanzador y estilos
├── .zshrc                  # Shell Zsh
├── starship.toml           # Prompt Starship
├── dependencies.txt        # Inventario de paquetes del sistema
└── dependencies-aur.txt    # Paquetes adicionales
```

## Instalación y adaptación

El repositorio funciona como una base versionada de configuraciones personales; **no incluye todavía un instalador automático**. Los archivos deben revisarse y adaptarse antes de aplicarlos a otro equipo.

1. Clonar el repositorio:

   ```bash
   git clone https://github.com/donosty/forest-dot.git
   cd forest-dot
   ```

2. Respaldar las configuraciones existentes antes de copiar archivos a `~/.config` o reemplazar `~/.zshrc`.

3. Consultar `dependencies.txt` y `dependencies-aur.txt`, e instalar manualmente los paquetes necesarios desde los repositorios de Arch Linux o AUR. La disponibilidad y los nombres de paquetes pueden cambiar.

4. Copiar las carpetas de configuración a sus ubicaciones correspondientes dentro de `~/.config`:

   | Repositorio | Destino |
   |---|---|
   | `hypr/` | `~/.config/hypr/` |
   | `kitty/` | `~/.config/kitty/` |
   | `waybar/` | `~/.config/waybar/` |
   | `wofi/` | `~/.config/wofi/` |
   | `swaync/` | `~/.config/swaync/` |
   | `quickshell/donosty-power/` | `~/.config/quickshell/donosty-power/` |
   | `nvim/` | `~/.config/nvim/` |
   | `fastfetch/` | `~/.config/fastfetch/` |
   | `eza/theme.yml` | `~/.config/eza/theme.yml` |
   | `starship.toml` | `~/.config/starship.toml` |

5. Instalar `.zshrc` en el directorio personal y revisar los comandos externos referenciados por las configuraciones.

6. Cerrar sesión o reiniciar los componentes correspondientes para validar la configuración.

### Consideraciones antes de desplegar

- La configuración de Hyprland está escrita en Lua y se desarrolló para Hyprland 0.56.2; verifica la compatibilidad de la versión instalada.
- Algunas acciones invocan utilidades o scripts personales ubicados en `~/.local/bin`, por ejemplo `screenshot`, `lock-weather` y `lock-music`. Esos archivos no forman parte del inventario actual de este repositorio.
- El script de batería presupone una ruta de dispositivo UPower llamada `battery_BAT0`; puede ser necesario ajustarla según el hardware.
- El archivo `wofi/config` debe revisarse antes de desplegarse: la versión actual contiene marcadores de bloques Markdown alrededor de las opciones INI, que deben retirarse para que Wofi lo interprete correctamente.
- `.zshrc` presupone que Oh My Zsh y los plugins `zsh-autosuggestions` y `zsh-syntax-highlighting` ya estén instalados.
- Revisa rutas, comandos, permisos, dispositivos y dependencias antes de iniciar la sesión con estas configuraciones.
- El contenido de los manifiestos de dependencias debe validarse con el sistema destino; no sustituyen una comprobación de compatibilidad.

## Tecnologías utilizadas

`Arch Linux` · `Wayland` · `Hyprland` · `Lua` · `QML` · `Python` · `Bash` · `CSS` · `JSONC` · `Neovim` · `Zsh` · `PipeWire`

## Alcance

forest-dot es un proyecto personal de personalización y automatización del entorno Linux. Se mantiene como un espacio de experimentación, aprendizaje y mejora continua sobre administración de sistemas, scripting, configuración de herramientas y desarrollo de interfaces de escritorio.

---

<p align="center">
  <sub>Configurado y mantenido por <a href="https://github.com/donosty">donosty</a> · Arch Linux / Forest Anime</sub>
</p>
