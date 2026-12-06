#!/bin/bash
set -euo pipefail

# needs Universal Ctags (-L); missing, or the Emacs/BSD ctags on the server
ctags --version 2>/dev/null | grep -q "Universal Ctags" || exit 0

rm -f tags && git ls-files . --cached --exclude-standard --others | ctags -L -
