S=${STAND:-$HOME/noita_stand}; G=${GAME:-/c/Program Files (x86)/Steam/steamapps/common/Noita}; mkdir -p "$S"
[ -f "$S/noita_test/steam_appid.txt" ] || { [ -f "$G/noita.exe" ] || { echo "Noita not found in $G, set GAME="; exit 1; }
 mkdir -p "$S/noita_test"; for f in "$G"/*; do case "${f##*/}" in mods|crashes|logger.txt|save*) ;; *) cp -r "$f" "$S/noita_test/";; esac; done; printf 881100 > "$S/noita_test/steam_appid.txt"; }
[ -n "$SOLO" ] || [ -f "$S/ew_dl/proxy/noita_proxy.exe" -a -f "$S/ew_dl/mod/init.lua" ] || {
 echo "For network tests unpack Entangled Worlds 1.6.8 (github.com/IntQuant/noita_entangled_worlds/releases): the proxy to $S/ew_dl/proxy, the quant.ew mod to $S/ew_dl/mod"; exit 1; }
