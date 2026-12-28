# bash duo.sh ТЕСТ СЕК [пара] : прогон вдвоём. Пара - буква набора копий (a, b, c...), чтобы гонять несколько сценариев сразу
H="$(cd "$(dirname "$0")" && pwd)"; P="${H%/dev/online}"; S=${STAND:-$HOME/noita_stand}; export STAND=$S; cd $S; X=${3:-a}
k=$(( $(printf '%d' "'$X") - 97 )); PORT=$((5123+k)); NP=$((21251+k*10)); R=${ROLES:-H C}
for r in $R; do [ -d p$X$r ] || { mkdir p$X$r; cp ew_dl/proxy/* p$X$r/; }; n=$([ $r = H ] && echo Host || echo "Client$r"); [ $r = C ] && n=Client; echo "(app:(nickname:Some(\"$n\"),spacewars:false${GS}),audio:(disabled:true))" > p$X$r/proxy.ron; done
{ echo "TT_PFX = \"$X\""; cat "$P/dev/online/duo_lib.lua" "$P/dev/online/$1.lua"; } > _duo$X.lua
PFX=t$X ROLES="$R" bash "$H/deploy_duo.sh" _duo$X.lua "${ADD-$P/src_online/extraction_online}"
[ -n "$KEEP" ] && eval "$KEEP"
[ -n "$NET" ] && { perl "$H/relay.pl" $((PORT+500)) $PORT $NET ${2:-100} > $S/relay_$X.txt 2>&1 & RP=$!; }
o=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$H/duo.ps1")" -s "$(cygpath -w $S)" -secs ${2:-100} -pfx $X -port $PORT -np $NP -rolelist "$(echo $R | tr ' ' ',')" ${NET:+-lport $((PORT+500))} 2>&1 | grep -aE "HUNG|exited|xception")
echo "##### $1 [$X] $o"
[ -n "$NET" ] && { kill -INT $RP 2>/dev/null; wait $RP 2>/dev/null; cat $S/relay_$X.txt; }
for r in $R; do echo "=== $r"; cat t$X$r/ex_test.log; grep -aE "stack traceback|Error|attempt to|\[extraction|\.lua:[0-9]+:" t$X$r/logger.txt | grep -vE "DeleteFileImp|empty.lua|LoadSpriteTo|discovering biome" | sort | uniq -c | sort -rn | head -12; done
diff -rq ~/AppData/LocalLow/Nolla_Games_Noita $S/saves_ref9 && echo REAL-SAVES-UNTOUCHED
