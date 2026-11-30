#!/bin/bash
# Double-click to build and install Sophia on the iPad.
cd "$(dirname "$0")" || exit 1
./scripts/install-ipad.sh "$@"
status=$?
echo
if [ $status -eq 0 ]; then echo "Done."; else echo "Install failed (exit $status)."; fi
read -n 1 -s -r -p "Press any key to close..."
exit $status
