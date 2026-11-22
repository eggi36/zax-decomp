#!/bin/sh
# Create or update the persistent Ghidra project of Zax.exe in out/ghidra/.
#   tools/ghidra.sh           create the project (if needed, ~1 min analysis), import names, export functions
#   tools/ghidra.sh --new     discard the project and create it again
# Names come from docs/ (exe_symbols.csv, classes.csv, fields.csv) via tools/ghidra_names.py.
# Open in the GUI: ghidraRun, then out/ghidra/Zax.gpr.
set -e
cd "$(dirname "$0")/.."
ROOT=$(pwd)
EXE=$(python3 -I tools/game_paths.py exe 1308) || exit 1   # the build 1308 exe (tools/game_paths.py; ZAX_EXE first)
export GHIDRA_INSTALL_DIR=${GHIDRA_INSTALL_DIR:-/opt/homebrew/opt/ghidra/libexec}
export JAVA_HOME=${JAVA_HOME:-/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home}
HEADLESS="$GHIDRA_INSTALL_DIR/support/analyzeHeadless"
mkdir -p out/ghidra
[ "$1" = "--new" ] && rm -rf out/ghidra/Zax.gpr out/ghidra/Zax.rep
.venv/bin/python -I tools/ghidra_names.py "$EXE"
# The arguments as a list (review 5 P49-1: the exe's folder has spaces, "-import $EXE" unquoted split it), and
# analyzeHeadless's exit status kept: its output goes to out/ghidra/headless.log, the lines of interest to the terminal
if [ -f out/ghidra/Zax.gpr ]; then
  set -- -process Zax.exe -noanalysis
else
  set -- -import "$EXE"
fi
STATUS=0
"$HEADLESS" "$ROOT/out/ghidra" Zax "$@" -scriptPath "$ROOT/tools/ghidra" \
  -postScript ZaxNames.java "$ROOT" -postScript ZaxFunctions.java "$ROOT" > out/ghidra/headless.log 2>&1 || STATUS=$?
grep -E "ZaxNames|ZaxFunctions|ERROR|Exception|named|Class structures|exported|no function" out/ghidra/headless.log || true
if [ "$STATUS" != 0 ]; then
  echo "ghidra.sh: analyzeHeadless failed (exit $STATUS), see out/ghidra/headless.log" >&2
  exit "$STATUS"
fi
