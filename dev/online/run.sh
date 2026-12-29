H="$(cd "$(dirname "$0")" && pwd)"; P="${H%/dev/online}"; S=${STAND:-$HOME/noita_stand}; export STAND=$S; X=${3:-a}
alien=$(powershell -NoProfile -Command "Get-Process noita -ErrorAction SilentlyContinue | ForEach-Object { \$_.Path }" | tr -d '\r' | grep -viF "$(cygpath -w "$S")" | grep .)
[ -n "$alien" ] && { echo "YOUR OWN NOITA IS RUNNING: $alien"; exit 9; }
T="$H/$1.lua"; [ -f "$T" ] || { T="$P/dev/$1.lua"; export SOLO=1; ADD=${ADD-}; }; ADD=${ADD-$P/src_online/extraction_online}
[ -f "$T" ] || { echo "no test $1"; exit 1; }
bash "$H/setup.sh" && cd "$S" || exit 1
SAVES=~/AppData/LocalLow/Nolla_Games_Noita; REF=$S/saves_ref_$X; rm -rf "$REF"; cp -r $SAVES "$REF"; export REF
k=$(( $(printf '%d' "'$X") - 97 )); PORT=$((5123+k)); NP=$((21251+k*10)); R=${ROLES:-H C}
[ -z "$SOLO" ] && for r in $R; do [ -d p$X$r ] || { mkdir p$X$r; cp ew_dl/proxy/* p$X$r/; }; echo "(app:(nickname:Some(\"P$r\"),spacewars:false${GS}),audio:(disabled:true))" > p$X$r/proxy.ron; done
{ [ "$T" = "$H/$1.lua" ] && { echo "TT_PFX, TT_ROLES, TT_R, TT_LATE = \"$X\", \"$R\", \"${WHO:-C}\", ${LATE:-false}"; cat "$H/lib.lua"; }; cat "$T"; } > _test$X.lua
PFX=t$X ROLES="$R" bash "$H/deploy.sh" _test$X.lua "$ADD"
[ -n "$KEEP" ] && eval "$KEEP"
[ -n "$NET" ] && { [ $(echo $R | wc -w) = 2 ] || { echo "NET needs exactly two players"; exit 2; }; perl "$H/relay.pl" $((PORT+500)) $PORT $NET $((${2:-100}+40)) > relay_$X.txt 2>&1 & RP=$!; }
powershell -NoProfile -ExecutionPolicy Bypass -File "$(cygpath -w "$H/run.ps1")" -s "$(cygpath -w "$S")" -secs ${2:-100} -pfx $X -port $PORT -np $NP -rolelist "$(echo $R | tr ' ' ',')" -restart "$RESTART" -who "${WHO:-C}" -solo "$SOLO" ${NET:+-lport $((PORT+500))} 2>&1 | grep -aE "HUNG|exited|xception|restart|killed|END"
[ -n "$NET" ] && { kill -INT $RP 2>/dev/null; wait $RP 2>/dev/null; cat relay_$X.txt; }
echo "##### $1 [$X]"
for r in $R; do echo "=== $r"; cat t$X$r/ex_test.log; grep -aE "stack traceback|Error|attempt to|\[extraction|\.lua:[0-9]+:" t$X$r/logger.txt | grep -vE "DeleteFileImp|empty.lua|LoadSpriteTo|discovering biome" | sort | uniq -c | sort -rn | head -12; done
diff -rq $SAVES "$REF" && echo REAL-SAVES-UNTOUCHED
