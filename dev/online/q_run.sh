# QA: bash q_run.sh ТЕСТ СЕК ПАРА. ROLES="H C D" - трое; SOLO=1 - без Entangled Worlds; RESTART=new|cont WHO=C|H - игрок WHO, написавший QUIT, закрывается и запускается снова с ролью R: cont - продолжает забег (-gamemode 0 при живом сохранении), new - новая игра, newp и contp - вместе с его прокси; LATE=true - уйти ещё с базы (q_leave); GS - добавка в proxy.ron; KEEP - команда после раскладки
H="$(cd "$(dirname "$0")" && pwd)"; P="${H%/dev/online}"; S=${STAND:-$HOME/noita_stand}; export STAND=$S; cd $S; X=$3
k=$(( $(printf '%d' "'$X") - 97 )); PORT=$((5123+k)); NP=$((21251+k*10)); R=${ROLES:-H C}
for r in $R; do [ -d p$X$r ] || { mkdir p$X$r; cp ew_dl/proxy/* p$X$r/; }; echo "(app:(nickname:Some(\"P$r\"),spacewars:false${GS}),audio:(disabled:true))" > p$X$r/proxy.ron; done
{ echo "TT_PFX, TT_ROLES, TT_R, TT_LATE = \"$X\", \"$R\", \"${WHO:-C}\", ${LATE:-false}"; cat "$H/q_lib.lua" "$H/$1.lua"; } > _duo$X.lua
PFX=t$X ROLES="$R" bash "$H/deploy_duo.sh" _duo$X.lua "$P/src_online/extraction_online"
[ -n "$KEEP" ] && eval "$KEEP"
# NET="задержка дрожание потери" - как в duo.sh, только для двоих
[ -n "$NET" ] && { [ $(echo $R | wc -w) = 2 ] || { echo "NET только для двоих"; exit 2; }; perl "$H/relay.pl" $((PORT+500)) $PORT $NET $((${2:-100}+40)) > $S/relay_$X.txt 2>&1 & RP=$!; }
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$H/q_run.ps1")" -s "$(cygpath -w $S)" -secs ${2:-100} -pfx $X -port $PORT -np $NP -rolelist "$(echo $R | tr ' ' ',')" -restart "$RESTART" -who "${WHO:-C}" -solo "$SOLO" ${NET:+-lport $((PORT+500))} 2>&1 | grep -aE "HUNG|exited|xception|restart|killed|END"
[ -n "$NET" ] && { kill -INT $RP 2>/dev/null; wait $RP 2>/dev/null; cat $S/relay_$X.txt; }
echo "##### $1 [$X]"
for r in $R; do echo "=== $r"; cat t$X$r/ex_test.log; grep -aE "stack traceback|Error|attempt to|\[extraction|\.lua:[0-9]+:" t$X$r/logger.txt | grep -vE "DeleteFileImp|empty.lua|LoadSpriteTo|discovering biome" | sort | uniq -c | sort -rn | head -12; done
diff -rq ~/AppData/LocalLow/Nolla_Games_Noita $S/saves_ref9 && echo REAL-SAVES-UNTOUCHED
