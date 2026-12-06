#!/bin/bash
set -euo pipefail

# not installed everywhere (server)
command -v ctags >/dev/null || exit 0

rm -f tags && git ls-files . --cached --exclude-standard --others | ctags -L -
