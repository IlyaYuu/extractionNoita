# bash qa.sh ТЕСТ СЕК ПАРА - run.sh со сводкой и журналами в $STAND/${QA:-qa}/<тест>_<номер>; снимки окон остаются только у прогонов с ошибками
H="$(cd "$(dirname "$0")" && pwd)"; S=${STAND:-$HOME/noita_stand}; export STAND=$S; R=${ROLES:-H C}
n=1; mkdir -p "$S/${QA:-qa}"; while ! mkdir "$S/${QA:-qa}/$1_$n" 2>/dev/null; do n=$((n+1)); done; D=$S/${QA:-qa}/$1_$n
bash "$H/run.sh" "$1" "$2" "$3" > $D/out.txt 2>&1; rc=$?; [ $rc = 9 ] && { cat $D/out.txt; exit 9; }
for r in $R; do cp $S/t$3$r/ex_test.log $D/ex_$r.log; cp $S/t$3$r/logger.txt $D/logger_$r.txt; done
bad=$(cat $D/ex_*.log | grep -cE "FAIL|LUA-ERROR"); tb=$(grep -l "stack traceback" $D/logger_*.txt | wc -l); done_=$(cat $D/ex_*.log | grep -c " DONE$")
[ "$bad" != 0 -o "$tb" != 0 -o "$done_" = 0 ] && for r in $R; do cp -r $S/shots$3$r $D/shots_$r; done
echo "## $1_$n: FAIL=$bad traceback=$tb DONE=$done_ из $(echo $R | wc -w) PASS=$(cat $D/ex_*.log | grep -c PASS)"; grep -aE "HUNG|REAL-SAVES|^END|^relay" $D/out.txt; cat $D/ex_*.log | grep -E "FAIL|LUA-ERROR"
