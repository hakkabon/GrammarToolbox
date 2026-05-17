#!/bin/bash

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <argument>"
  exit 1
fi

swift build -c release --product $1
BINARY_PATH=$(swift build -c release --show-bin-path)
cp "${BINARY_PATH}/$1" /usr/local/bin
