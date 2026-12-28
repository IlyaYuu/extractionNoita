# QA3: bash q_qa3.sh ТЕСТ СЕК ПАРА - q_qa.sh с журналами в qa3/<тест>_<номер>
H="$(cd "$(dirname "$0")" && pwd)"; QA=qa3 bash "$H/q_qa.sh" "$@"
