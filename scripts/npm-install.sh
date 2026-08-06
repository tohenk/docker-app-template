#!/bin/bash

if [ -n "${NODE_APP_DIR}" ]; then
  for DIR in ${NODE_APP_DIR}; do
    cd "${DIR}"
    if [ ! -d node_modules ]; then
      npm update --ignore-scripts
    fi
  done
fi
