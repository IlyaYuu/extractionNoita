# Готовит рабочую папку стенда ($STAND, иначе ~/noita_stand). Уже готовое не трогает. SOLO=1 - Entangled Worlds не нужен.
S=${STAND:-$HOME/noita_stand}; G=${GAME:-/c/Program Files (x86)/Steam/steamapps/common/Noita}; mkdir -p "$S"
# чистая копия игры: без модов, сейвов и журналов; steam_appid.txt не даёт ей перезапуститься через Steam без наших флагов
[ -f "$S/noita_test/steam_appid.txt" ] || { [ -f "$G/noita.exe" ] || { echo "Нет игры в $G, укажи GAME="; exit 1; }
 mkdir -p "$S/noita_test"; for f in "$G"/*; do case "${f##*/}" in mods|crashes|logger.txt|save*) ;; *) cp -r "$f" "$S/noita_test/";; esac; done; printf 881100 > "$S/noita_test/steam_appid.txt"; }
[ -n "$SOLO" ] || [ -f "$S/ew_dl/proxy/noita_proxy.exe" -a -f "$S/ew_dl/mod/init.lua" ] || {
 echo "Для тестов по сети распакуй Entangled Worlds 1.6.8 (github.com/IntQuant/noita_entangled_worlds/releases): прокси в $S/ew_dl/proxy, мод quant.ew в $S/ew_dl/mod"; exit 1; }
