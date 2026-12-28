# QA-обёртка: bash q_qa.sh ТЕСТ СЕК ПАРА - проверяет чужие noita.exe, запускает q_run.sh, складывает журналы в qa2/<тест>_<номер>
H="$(cd "$(dirname "$0")" && pwd)"; S=${STAND:-$HOME/noita_stand}; export STAND=$S
alien=$(powershell -NoProfile -Command "Get-Process noita -ErrorAction SilentlyContinue | ForEach-Object { \$_.Path }" | grep -vi 'scratchpad' | tr -d '\r' | grep .)
[ -n "$alien" ] && { echo "ЧУЖАЯ КОПИЯ: $alien"; exit 9; }
n=1; while [ -d $S/${QA:-qa2}/$1_$n ]; do n=$((n+1)); done; D=$S/${QA:-qa2}/$1_$n; mkdir -p $D
bash "$H/q_run.sh" "$1" "$2" "$3" > $D/out.txt 2>&1
for r in ${ROLES:-H C}; do cp $S/t$3$r/ex_test.log $D/ex_$r.log; cp $S/t$3$r/logger.txt $D/logger_$r.txt; done
bad=$(cat $D/ex_*.log | grep -cE "FAIL|LUA-ERROR"); tb=$(grep -l "stack traceback" $D/logger_*.txt | wc -l); done_=$(cat $D/ex_*.log | grep -c " DONE$")
[ "$bad" != 0 -o "$tb" != 0 -o "$done_" = 0 ] && for r in ${ROLES:-H C}; do cp -r $S/shots$3$r $D/shots_$r; done
echo "## $1_$n: FAIL=$bad traceback=$tb DONE=$done_ PASS=$(cat $D/ex_*.log | grep -c PASS)"; grep -E "HUNG|REAL-SAVES|^END" $D/out.txt
