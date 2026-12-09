#!/bin/bash

# Do it only for debug configurations
if [ "${CONFIGURATION}" != "Debug" ]; then
    exit 0
fi

registered_checkout_ip() {
  local root
  root=$(git rev-parse --show-toplevel 2>/dev/null) || return
  head -n 1 "$root/.muun-stack-address" 2>/dev/null
}

# Determine the IP address based on the target device
if [ "${PLATFORM_NAME}" == "iphonesimulator" ]; then
  IP_ADDRESS=$(registered_checkout_ip)
  if [ -z "$IP_ADDRESS" ] || [ "$IP_ADDRESS" == "127.0.0.1" ]; then
    IP_ADDRESS="localhost"
  fi
else
  IP_ADDRESS=$(ipconfig getifaddr en0)
fi

RESOURCES_DIR="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"
HOST_FILE="$RESOURCES_DIR/muun-local-host.txt"

if [ "$(cat "$HOST_FILE" 2>/dev/null)" == "$IP_ADDRESS" ]; then
  echo "Kept IP address $IP_ADDRESS in $HOST_FILE"
  exit 0
fi

mkdir -p "$RESOURCES_DIR" || exit 1
echo "$IP_ADDRESS" > "$HOST_FILE" || exit 1
echo "Wrote IP address $IP_ADDRESS to $HOST_FILE"
