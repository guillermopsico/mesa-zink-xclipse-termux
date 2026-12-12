# mesa-zink-xclipse-termux

OpenGL **acelerado por la GPU real** (Zink → Vulkan propietario de Samsung) en
**Termux:X11 nativo** (sin proot) sobre el **Samsung Xclipse 940** — probado en un
Galaxy S25 FE (SM-S731B, Exynos 2400, Android 17), AArch64, **sin root**.

Incluye el Mesa 26.2.3 ya compilado para Termux (bionic/aarch64) con el Zink
parcheado para que pueda **presentar a Termux:X11**, más el script de build y el
instalador.

## Por qué existe

El Zink que trae Termux **no presenta** a Termux:X11 en este equipo:

- GLX → `glXChooseFBConfig() failed`
- EGL → `DRI3 error: Could not get DRI3 device`

Porque Termux:X11 no expone un render node DRI3 y el Xclipse sólo tiene el Vulkan
propietario de Samsung (no RADV/Turnip). La solución es un Zink parcheado que, cuando
**no hay Kopper/swapchain**, entrega el frame al X11 por `sw_winsys`
(`flush_frontbuffer`), y que deja de exigir `VK_KHR_maintenance5`.

## Resultados (glmark2, native Termux:X11, Xclipse 940)

| backend                | livianas (2D) | pesadas (fill/shader) |
|------------------------|:-------------:|:---------------------:|
| llvmpipe (software)    | 198           | 83                    |
| virgl / ANGLE          | 179           | 128                   |
| **Zink-HW (este repo)**| **256**       | **176**               |

Zink-HW gana en todo: **+29% / +112%** vs software y **+43% / +38%** vs virgl.
Renderer: `zink Vulkan 1.3 (Samsung Xclipse 940 (SAMSUNG_PROPRIETARY))`, `Accelerated: yes`.

## Requisitos

- GPU Samsung Xclipse 940 (u otro Xclipse con Vulkan propietario; sólo probado en 940).
- Termux + Termux:X11, AArch64, Android con `/system/lib64/libvulkan.so`.
- No requiere root.

## Instalar (binarios precompilados)

```sh
git clone https://github.com/guillermopsico/mesa-zink-xclipse-termux
cd mesa-zink-xclipse-termux
bash install.sh
```

Deja los `.so` en `~/mesa-zink-xclipse/` y crea los wrappers `~/.bin/zink` y
`~/.bin/zink-dri3`.

## Usar

Con Termux:X11 abierto en `:0`:

```sh
zink glxinfo -B        # verificar renderer
zink glmark2           # benchmark
zink <app-GL>          # p.ej.  zink vlc   /   zink firefox
```

- `zink` → camino estable (presentación por `sw_winsys`, `LIBGL_KOPPER_DISABLE=true`).
- `zink-dri3` → experimental (DRI3/dma-buf), requiere un Termux:X11 modificado.

Para apps 2D livianas comunes (terminal, editores) el software a secas alcanza; `zink`
conviene para carga GL pesada (3D, shaders, escalado de video, WebGL).

## Recompilar desde fuente

`build.sh` compila Mesa 26.2.3 desde el repo oficial de freedesktop, aplica los
patches de Termux y los parches de Zink, e instala en `zink-install/`:

```sh
JOBS=3 bash build.sh
```

(~15-20 min en el S25 FE; compila sólo el driver Zink, `-Dllvm=disabled`.)

## Créditos y licencia

- **Mesa 3D** — licencia MIT (upstream: https://gitlab.freedesktop.org/mesa/mesa).
- Parches de Zink para Xclipse 940 basados en el trabajo de
  **denilksongolvink-debug/mesa_zink_xclipse**.
- Scripts de este repo: MIT (ver `LICENSE`).
