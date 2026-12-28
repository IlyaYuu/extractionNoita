# Три этапа q_profile в одной копии (пара $1; LATE=true - одиночная брошена посреди вылазки)
H="$(cd "$(dirname "$0")" && pwd)"; S=${STAND:-$HOME/noita_stand}; export STAND=$S; X=$1; K=$S/${QA:-qa2}/prof_keep_$X; mkdir -p $K
SOLO=1 ROLES=H KEEP="rm -f t${X}H/prof_solo.txt" bash "$H/q_qa.sh" q_profile 80 $X
cp $S/t${X}H/save00/mod_settings.bin $S/t${X}H/prof_solo.txt $K/
KEEP="for r in H C; do cp $K/mod_settings.bin t${X}\$r/save00/; cp $K/prof_solo.txt t${X}\$r/; done" bash "$H/q_qa.sh" q_profile 100 $X
cp $S/t${X}H/save00/mod_settings.bin $K/after_online.bin
SOLO=1 ROLES=H KEEP="cp $K/after_online.bin t${X}H/save00/mod_settings.bin; cp $K/prof_solo.txt t${X}H/; sed -i '1a TT_SOLOCHECK = true' t${X}H/mods/extraction/files/_test.lua; echo 'QA_AT_LOAD = ModSettingGet( \"extraction.profile\" )' >> t${X}H/mods/extraction/init.lua" bash "$H/q_qa.sh" q_profile 60 $X
