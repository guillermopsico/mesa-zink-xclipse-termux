#!/data/data/com.termux/files/usr/bin/bash
# Instala el Zink precompilado (Mesa 26.2.3, Xclipse 940) en Termux nativo.
# Copia los .so a ~/mesa-zink-xclipse, arma el loader Vulkan de Android y
# crea los wrappers ~/.bin/zink y ~/.bin/zink-dri3.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HOME/mesa-zink-xclipse"
VKLIB="$OUT/vklib"
BIN="$HOME/.bin"

echo ">>> Copiando artefactos a $OUT"
rm -rf "$OUT"
mkdir -p "$OUT" "$BIN"
cp -a "$HERE/prebuilt/lib"   "$OUT/lib"
cp -a "$HERE/prebuilt/share" "$OUT/share"

echo ">>> Loader Vulkan de Android (/system/lib64/libvulkan.so)"
mkdir -p "$VKLIB"
if [ ! -e /system/lib64/libvulkan.so ]; then
  echo "!! No existe /system/lib64/libvulkan.so — ¿es un dispositivo con Vulkan?" >&2
fi
ln -sf /system/lib64/libvulkan.so "$VKLIB/libvulkan.so.1"
ln -sf /system/lib64/libvulkan.so "$VKLIB/libvulkan.so"

mk_wrapper() {  # $1=nombre  $2=export extra
  cat > "$BIN/$1" <<WRAP
#!/data/data/com.termux/files/usr/bin/bash
export DISPLAY=:0 GALLIUM_DRIVER=zink LIBGL_KOPPER_DISABLE=true
$2
unset VK_ICD_FILENAMES VK_DRIVER_FILES VK_ADD_DRIVER_FILES
export LIBGL_DRIVERS_PATH="$OUT/lib/dri"
export __EGL_VENDOR_LIBRARY_FILENAMES="$OUT/share/glvnd/egl_vendor.d/50_mesa.json"
export LD_LIBRARY_PATH="$VKLIB:$OUT/lib"
exec "\$@"
WRAP
  chmod +x "$BIN/$1"
}
echo ">>> Wrappers en $BIN"
mk_wrapper zink ""                                                               # estable: sw_winsys
mk_wrapper zink-dri3 "export MESA_LOADER_DRIVER_OVERRIDE=zink MESA_SWAP_CLAMP=1" # exige Termux:X11 con DRI3

echo
echo "Listo. Probá (con Termux:X11 en :0 abierto):"
echo "  zink glxinfo -B      # renderer = zink Vulkan 1.3 (Samsung Xclipse 940 SAMSUNG_PROPRIETARY)"
echo "  zink glmark2"
echo "  zink <tu-app-GL>     # p.ej. zink vlc / zink firefox"
echo
echo "Si 'zink' no se encuentra, agregá ~/.bin al PATH:  export PATH=\"\$HOME/.bin:\$PATH\""
