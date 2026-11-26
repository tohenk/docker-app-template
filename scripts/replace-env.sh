#!/bin/bash

LOG=/var/log/replace-env.log

if [ -n "${REPLACE_ENV_FILES}" ]; then
  # generate variable replacements
  VARS=$(export | awk '/declare -x */{print substr($3,1,index($3,"=")-1)}')
  REPLACES=
  for V in ${VARS}; do
    ENV=${V}
    VAL="${!ENV}"
    REPL="-e 's#<${ENV}>#${VAL}#g'"
    if [ -n "${REPLACES}" ]; then
      REPLACES="${REPLACES} ${REPL}"
    else
      REPLACES="${REPL}"
    fi
  done
  # replace var files
  if [ -n "${REPLACES}" ]; then
    for P in ${REPLACE_ENV_FILES}; do
      IFS=':' read -ra ARR <<< "${P}"
      if [ ${#ARR[@]} -gt 1 ]; then
        CMD=
        IFS=',' read -ra FILES <<< "${ARR[1]}"
        for F in ${FILES[@]}; do
          if [ -n "${CMD}" ]; then
            CMD="${CMD} -o -name ${F}"
          else
            CMD="-name ${F}"
          fi
        done
        (echo "${ARR[0]} \( ${CMD} \) -exec echo {} \; -exec sed -i ${REPLACES} {} \;" | xargs find)>>${LOG}
      fi
    done
  fi
fi
