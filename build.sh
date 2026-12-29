#!/bin/bash
# Builds bin/Ramp.prg on a Mac. Needs Java, and Garmin's Connect IQ SDK
# plus the Forerunner 970 device files (both from Garmin's SDK Manager).
set -e
cd "$(dirname "$0")"
CFG="$HOME/Library/Application Support/Garmin/ConnectIQ/current-sdk.cfg"
SDK="${CIQ_SDK:-$( [ -f "$CFG" ] && cat "$CFG" )}"
if [ ! -x "$SDK/bin/monkeyc" ]; then
  echo "Connect IQ SDK not found. Install it with SDK Manager, or set CIQ_SDK to its folder."; exit 1
fi
if [ ! -f developer_key.der ]; then
  openssl genrsa -out developer_key.pem 4096
  openssl pkcs8 -topk8 -inform PEM -outform DER -in developer_key.pem -out developer_key.der -nocrypt
fi
mkdir -p bin
"$SDK/bin/monkeyc" -f monkey.jungle -d fr970 -o bin/Ramp.prg -y developer_key.der -l 0 -r
echo "Built bin/Ramp.prg"
