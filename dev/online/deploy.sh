# bash deploy.sh ТЕСТ.lua [путь к дополнению] : готовит по копии игры на каждую роль, зовёт его run.sh. SOLO=1 - без Entangled Worlds
SP=$STAND; cd "$SP"
PR="$(cd "$(dirname "$0")/../.." && pwd)"; T="$1"; ADD="$2"
for r in ${ROLES:-H C}; do D=$SP/${PFX:-t}$r
 [ -d "$D/data" ] || { mkdir -p "$D"; cp -rl $SP/noita_test/* "$D/"; }
 rm -rf "${D:?}/save00" "${D:?}/save_shared" "${D:?}/mods"; rm -f "$D/ex_test.log" "$D/logger.txt"; mkdir -p "$D/save00" "$D/mods"
 cp -r "${MOD:-$PR/src/extraction}" "$D/mods/extraction"; cp "$T" "$D/mods/extraction/files/_test.lua"
 sed -i 's/request_no_api_restrictions="0"/request_no_api_restrictions="1"/' "$D/mods/extraction/mod.xml"
 cat >> "$D/mods/extraction/init.lua" <<'Y'
local _tick = OnWorldPostUpdate
local _err, _died = {}, OnPlayerDied
local function _safe( f, ... ) local ok, e = pcall( f, ... ); if not ok and not _err[e] then _err[e] = true; local h = io.open( "ex_test.log", "a" ); h:write( GameGetFrameNum() .. " LUA-ERROR " .. tostring( e ) .. "\n" ); h:close() end end
function OnPlayerDied( p ) _safe( _died, p ) end
function OnWorldPostUpdate() _safe( _tick ); if ready then dofile_once( "mods/extraction/files/_test.lua" ); _safe( TT_tick ) end end
Y
 E='<Mod enabled="1" name="extraction" settings_fold_open="0" workshop_item_id="0" ></Mod>'
 if [ -z "$SOLO" ]; then cp -r $SP/ew_dl/mod "$D/mods/quant.ew"; E='<Mod enabled="1" name="quant.ew" settings_fold_open="0" workshop_item_id="0" ></Mod>'"$E"; fi
 [ -n "$SOLO" ] && case $r in M|MD) # сегмент с сейвом и модами игрока
  cp -r "$REF/save00/." "$D/save00/"; W="/c/Program Files (x86)/Steam/steamapps/workshop/content/881100"
  for m in "2007569462:Get a perk" "1975079109:gkbrkn_noita" "2182627060:edit_wands_always"; do cp -r "$W/${m%%:*}" "$D/mods/${m#*:}"; E="$E<Mod enabled=\"1\" name=\"${m#*:}\" settings_fold_open=\"0\" workshop_item_id=\"0\" ></Mod>"; done;; esac
 if [ -n "$ADD" ]; then cp -r "$ADD" "$D/mods/extraction_online"; E="$E"'<Mod enabled="1" name="extraction_online" settings_fold_open="0" workshop_item_id="0" ></Mod>'; fi
 cp -r "$REF/save_shared" "$D/"
 echo "<Mods>$E</Mods>" > "$D/save00/mod_config.xml"; echo $r > "$D/seg.txt"; : > "$D/logger.txt"
 # у autotest16 язык - в имени сегмента: Len, Lde...
 case ${r:1} in fr|es) L=${r:1}-${r:1};; pt) L=pt-br;; zh) L=zh-cn;; ja) L=jp;; en|ru|de|it|pl|ko) L=${r:1};; *) L=${LANGX:-ru};; esac
 sed -i 's/pause_when_unfocused="1"/pause_when_unfocused="0"/; s/fullscreen="[0-9]"/fullscreen="0"/; s/backbuffer_height="[0-9]*"/backbuffer_height="720"/; s/backbuffer_width="[0-9]*"/backbuffer_width="1280"/; s/window_h="[0-9]*"/window_h="720"/; s/window_w="[0-9]*"/window_w="1280"/; s/music_volume="[^"]*"/music_volume="0"/; s/effects_volume="[^"]*"/effects_volume="0"/; s/mods_sandbox_enabled="1"/mods_sandbox_enabled="0"/; s/mods_sandbox_warning_done="0"/mods_sandbox_warning_done="1"/; s/language="[^"]*"/language="'$L'"/' "$D/save_shared/config.xml"
done
