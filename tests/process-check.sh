#!/bin/sh
# process-check.sh PROGRAM FOLDER: the program of examples prints its line, and says so if it cannot. Its files go into FOLDER.
set -eu
"$1" >"$2/line"
printf '%s\n' 'level=info event="request.complete" status=200 path="/health" token="[REDACTED]"' >"$2/expected"
cmp "$2/line" "$2/expected"
code=0; "$1" >&- 2>"$2/errors" || code=$?
[ "$code" = 1 ]                                   # no output at all
if [ -c /dev/full ]; then
  code=0; "$1" >/dev/full 2>"$2/errors" || code=$?
  [ "$code" = 1 ]                                 # a full disk, on Linux
fi
printf '%s\n' 'All calls gave what they should.'
