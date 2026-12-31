#!/usr/bin/env just --justfile

set unstable
export SRC_DIR := home_directory() / "src"
export TMP_DIR := home_directory() / "tmp"

default:
    just --list

daily-update:
    git pull # to allow SSH key access in 1p, once, so later steps can use it
    just update-system
    just update-claude-desktop
    just backup-package-list
    just update-generated-autocompletes
    just update-cached-pypi-package-list
    just update-rust
    just prune-zoxide

    just clear-disk-space-daily

    just update-gh-extensions

    just dotfiles
    just update-bat-cache
    just update-fish
    just update-vim

    just update-tmux-plugins

    (cd "$SRC_DIR/rust-lang/docs.rs" && clean-git-remotes origin upstream guillaumegomez)

    just update-git-repos
    just update-git-worktrees

# variant of daily-update for the remote server: user-level tools only, no sudo/desktop apps
daily-update-server:
    # git pull + apply in the chezmoi source dir (this Justfile included)
    chezmoi update
    mise self-update -y
    mise upgrade
    just update-rust
    just update-bat-cache
    just update-gh-extensions
    just clear-docker-daily

    # no `fisher update`: plugin files come from the dotfiles repo, and fisher's
    # per-machine state (fish_variables) doesn't know them here
    just clean-fish
    just update-vim

    just update-tmux-plugins

    just update-git-repos
    just update-git-worktrees

update-tmux-plugins:
    ./find_repos "$HOME/.tmux/plugins" | xargs -r -n 1 sh -c 'just update-git-repo $0 || exit 255'

update-git-repos:
    ./find_repos $SRC_DIR | xargs -r -n 1 sh -c 'just update-git-repo $0 || exit 255'

garbage-collect-git-repos:
    ./find_repos $SRC_DIR | xargs -r -n 1 sh -c 'echo $0 && cd $0 && git gc --aggressive || exit 255'

update-git-worktrees:
    ./find_worktrees $SRC_DIR | xargs -r -n 1 sh -c 'just update-git-worktree $0 || exit 255'

update-bat-cache:
    bat cache --build

update-gh-extensions:
    gh extension upgrade --all

update-generated-autocompletes:
    poetry completions fish > ~/.config/fish/completions/poetry.fish
    poe _fish_completion > ~/.config/fish/completions/poe.fish

dotfiles:
    # pull back edits to copied (executable_/private_) files, symlinks need nothing
    chezmoi re-add
    # deploy new/changed files from the repo
    chezmoi apply

update-system:
    # Terra excludes 1password*, mise*, ghostty* (see repos.override.d).
    sudo dnf upgrade --refresh -y --best
    flatpak update -y
    just update-appimages
    mise upgrade
    # restart systemd services etc after update
    sudo needrestart -r a

update-appimages:
    # only apps with an update source; running apps are skipped (no --force)
    flatpak run it.mijorus.gearlever --update --all --yes || echo "appimage update failed, but ok"

update-claude-desktop:
    #!/usr/bin/env bash
    set -uo pipefail

    # unofficial installer (github.com/ajithakdev/claude-desktop-rpm), its own timer is off
    claude-desktop-rpm self-update || echo "self-update failed, but ok"

    log=$(mktemp)
    trap 'rm -f "$log"' EXIT
    # with the app open, `update` only fails when there is a new version
    until claude-desktop-rpm update 2>&1 | tee "$log"; do
        if [ -t 0 ] && grep -q "Claude Desktop is running" "$log"; then
            read -rsn1 -p "Update available: quit Claude Desktop, then press any key to continue "
            echo
        else
            echo "update failed, but ok"
            break
        fi
    done

backup-package-list:
    # Flatpak entries retain their origin for restoration; the DNF source
    # list records repositories that must be configured before restoration.
    dnf repoquery --userinstalled --qf '%{name}\n' | sort -u > dnf_package_list.txt
    flatpak list --app --columns=origin,application | sort -u > flatpak_package_list.txt
    dnf repolist --enabled > dnf_repository_list.txt

install-system-packages:
    #!/usr/bin/env bash
    set -euo pipefail

    xargs -r sudo dnf install -y < dnf_package_list.txt
    while IFS=$'\t' read -r remote app; do
        flatpak install -y "$remote" "$app"
    done < flatpak_package_list.txt

update-vim:
    rm -f ~/.local/state/nvim/*.log
    rm -f ~/.config/nvim/.nvimlog
    rm -f ~/.config/nvim/*.log

    nvim --headless '+Lazy! sync' +qa
    # install what the list has, then add parsers installed on this machine; a failed install skips the export.
    # To drop a parser, remove it from the list and :TSUninstall it.
    nvim --headless -c "lua local ts, list = require('nvim-treesitter'), 'treesitter_parser_list.txt'; assert(ts.install(vim.fn.readfile(list)):wait(300000), 'parser install failed'); local langs = ts.get_installed('parsers'); table.sort(langs); vim.fn.writefile(langs, list)" +qa
    # TSUpdate is async on nvim-treesitter main; Lazy's build hook gets killed by +qa
    nvim --headless -c "lua require('nvim-treesitter').update():wait(300000)" +qa

cargo-sweep-global:
    #!/bin/bash
    set -euo pipefail

    tmpdir="$(mktemp -d)"
    trap 'rm -rf "$tmpdir"' EXIT
    cd "$tmpdir"

    cargo init --name "some"
    just --justfile "{{ justfile() }}" cargo-sweep "$tmpdir"

cargo-sweep REPO:
    cd {{ REPO }} && \
        cargo sweep --time 30 && \
        cargo sweep --installed

update-cached-pypi-package-list:
    # regex /grep via https://unix.stackexchange.com/a/13472/388999
    curl --compressed -s "https://pypi.org/simple/" | grep -oP '(?<=/simple/)[^/]+(?=/)' > ~/.cache/pypi_packages.txt

update-rust: && build-docs-rs-mcp
    rustup update
    ensure_rustup_components_for_installed_toolchains.sh
    rustup override unset --nonexistent

build-docs-rs-mcp:
    #!/usr/bin/env bash
    set -euo pipefail
    repo="$SRC_DIR/rust-lang/docs-rs-mcp"
    if [ ! -d "$repo" ]; then
      echo "no docs-rs-mcp checkout, skipping"
      exit 0
    fi
    cd "$repo"

    if [ -n "$(git status --porcelain)" ]; then
      echo "unclean worktree"
      exit 1
    fi

    git checkout main
    git ff
    cargo install --path . --locked

prune-zoxide:
    #!/usr/bin/env nu

    ^zoxide query --list --all
    | lines
    | where { |path| not ($path | path exists) }
    | each { |path|
        ^zoxide remove $path
    }
    | ignore

update-fish: clean-fish
    # update fisher
    fish -c "fisher update"
    # fisher rewrites plugin files as plain copies: pull them into the repo, then re-symlink.
    # shortcut: files of removed plugins stay in the repo, delete them by hand
    fish -c 'string match -rg "^file=(.+)" (string split " " <~/.config/fish/fisher_records) | string unescape --style=url | string replace -r "^~" ~' | xargs chezmoi add
    fish -c 'string match -rg "^file=(.+)" (string split " " <~/.config/fish/fisher_records) | string unescape --style=url | string replace -r "^~" ~' | xargs chezmoi apply

clean-fish:
    rm -f ~/.config/fish/fishd.tmp.*
    rm -f ~/.config/fish/fish_variables*conflicted*

update-git-repo REPO:
    #!/bin/bash
    set -euo pipefail

    echo "updating {{ REPO }}"

    if [ -e "{{ REPO }}/Cargo.toml" ]; then
        just cargo-sweep "{{ REPO }}"
    fi

    cd "{{ REPO }}"

    git gc

    if [ -n "$(git remote)" ];
    then
        git fetch --all --recurse-submodules=yes --prune --force
        git fetch --all --prune --tags --force
        git merge --ff-only || echo "merge failed, but ok"
        if branch=$(git symbolic-ref --quiet --short HEAD) && git show-ref --verify --quiet "refs/remotes/upstream/$branch"; then
            if git merge --ff-only "refs/remotes/upstream/$branch"; then
                if git remote get-url origin >/dev/null 2>&1; then
                    git push origin "HEAD:refs/heads/$branch" || echo "origin push failed, but ok"
                fi
            else
                echo "upstream merge failed, but ok"
            fi
        fi
        git branch -v | grep "\[gone\]" | awk '{print $1}' | xargs -r git branch -D || echo "failed, but ok"
    fi

    ~/bin/rebuild_tags.sh

    if [ -f "{{ REPO }}/.pre-commit-config.yaml" ]; then
        # also replaces hooks that were installed by the old python pre-commit
        if ! grep -qs "File generated by prek" "{{ REPO }}/.git/hooks/pre-commit"; then
            echo "prek hook not found, installing..."
            prek install -f
        else
            echo "prek hook found"
        fi
    fi

    if [ -f "{{ REPO }}/hk.pkl" ]; then
        # with git >= 2.54 hk registers its hooks in the repo's git config, not .git/hooks
        if ! git config --get-regexp '^hook\.hk-' >/dev/null; then
            echo "hk hooks not found, installing..."
            hk install --mise
        else
            echo "hk hooks found"
        fi
    fi

    if [ -f "{{ REPO }}/.git-blame-ignore-revs" ]; then
        git config blame.ignoreRevsFile .git-blame-ignore-revs
    fi

    ln -s "{{ justfile_directory() }}"/git-hooks/* "{{ REPO }}/.git/hooks" || echo "already exists"

update-git-worktree REPO:
    #!/bin/bash
    set -euo pipefail

    cd "{{ REPO }}"

    if [ -n "$(git remote)" ];
    then
        git merge --ff-only || echo "merge failed, but ok"
        if branch=$(git symbolic-ref --quiet --short HEAD) && git show-ref --verify --quiet "refs/remotes/upstream/$branch"; then
            if git merge --ff-only "refs/remotes/upstream/$branch"; then
                if git remote get-url origin >/dev/null 2>&1; then
                    git push origin "HEAD:refs/heads/$branch" || echo "origin push failed, but ok"
                fi
            else
                echo "upstream merge failed, but ok"
            fi
        fi
    fi

    # personal (untracked) hk config from the main repo, so the shared hk hooks work here too
    main="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
    if [ -f "$main/hk.pkl" ] && [ ! -e hk.pkl ]; then
        ln -s "$main/hk.pkl" hk.pkl
    fi

    ~/bin/rebuild_tags.sh

link-docsrs-agents:
    #!/usr/bin/env nu

    let root = ($env.HOME | path join "src" "rust-lang" "docs.rs")
    let source = ($env.HOME | path join "Dropbox" "rust-lang" "docs-rs" "AGENTS.md")

    ^git -C $root worktree list --porcelain
    | lines
    | where ($it | str starts-with "worktree ")
    | each { |line|
        let wt = ($line | str replace "worktree " "")
        let dest = ($wt | path join "AGENTS.md")

        ^rm -f $dest
        ^ln -s $source $dest
        print $"Linked: ($dest) -> ($source)"
    }
    | ignore

clear-dropbox-cache:
    rm -rf ~/Dropbox/.dropbox.cache/*

clear-disk-space-daily: clear-docker-daily clean-tmp clear-trash

clear-trash:
    # clear items from trash that are sitting in there since >30d
    trash-empty -f 30

clean-tmp:
    # Trash only top-level entries that have not been modified in X days.
    fd --hidden --no-ignore --max-depth 1 --changed-before 7d . "$TMP_DIR" --exec-batch gio trash -f --
    fd --hidden --no-ignore --max-depth 1 --changed-before 1d . "$HOME/Downloads/" --exec-batch gio trash -f --

clear-disk-space: \
    clear-dropbox-cache \
    clear-logs \
    clear-docker \
    clear-cargo-cache \
    clear-go-caches \
    clear-dev-environments \
    clear-caches \
    (clear-rust-target-directories SRC_DIR) \
    (clear-rust-target-directories TMP_DIR) \
    clear-rust-disk-space \
    clear-docsrs-dev \
    garbage-collect-git-repos

clear-go-caches:
    go clean -cache
    go clean -testcache
    go clean -modcache
    go clean -fuzzcache

clear-logs:
    rm -rf ~/.local/state/nvim/lsp.log

clear-docker-daily:
    # only dangling things
    docker image prune -f
    docker builder prune -f
    docker volume prune -f
    docker network prune -f

clear-docker:
    docker container prune -f
    docker image prune -a -f
    docker builder prune -a -f
    docker volume prune -f --all
    docker network prune -f

clear-cargo-cache:
    cargo cache --autoclean

clear-rust-disk-space:
    # remove shared cargo target dir
    rm -rf ~/.cache/cargo-target/
    # remove cargo cache
    rm -rf ~/.cargo/cache
    # remove custom toolchains
    rustup toolchain list | awk '{print $1}' | grep -vE '^(stable|nightly)-[^0-9]' | xargs -r -n 1 rustup toolchain remove

clear-rust-target-directories dir=SRC_DIR:
    # clear target directories
    fd Cargo.toml "{{ dir }}" --exec rm -rf \{//\}/target

clear-caches:
    rm -rf ~/.npm/_cacache
    rm -rf ~/.cache/

clear-dev-environments:
    fd --type d --no-ignore --hidden --prune "^\.direnv$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.venv$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.zed$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.ruff_cache$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.mypy_cache$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.terraform$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "^\.tox$" "$SRC_DIR" --exec rm -rf {}
    fd --type d --no-ignore --prune node_modules "$SRC_DIR" --exec rm -rf {}

clear-docsrs-dev:
    fd --type d --no-ignore --hidden --prune "\.rustwide-docker" "$SRC_DIR/rust-lang/" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "\.workspaces" "$SRC_DIR/rust-lang/" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "\.workspace" "$SRC_DIR/rust-lang/" --exec rm -rf {}
    fd --type d --no-ignore --hidden --prune "ignored" "$SRC_DIR/rust-lang/" --exec rm -rf {}

get-all-crates:
    git -C ~/data/crates.io-index fetch
    git -C ~/data/crates.io-index reset --hard origin/master
    git -C ~/data/crates.io-index-archive fetch
    fd --type file --extension crate --size 0b . ~/data/crates --exec-batch rm
    get-all-crates --index ~/data/crates.io-index/ --out ~/data/crates/ -j 10

gvisor-install:
    #!/usr/bin/env bash
    set -euxo pipefail

    ARCH=$(uname -m)
    URL=https://storage.googleapis.com/gvisor/releases/release/latest/${ARCH}
    wget ${URL}/gvisor.tar.bz2 ${URL}/gvisor.tar.bz2.sha512
    sha512sum -c gvisor.tar.bz2.sha512
    sudo tar -xjf gvisor.tar.bz2 -C /usr/local/bin
    rm -f gvisor.tar.bz2 gvisor.tar.bz2.sha512

gvisor-register:
    sudo /usr/local/bin/runsc install
    sudo systemctl reload docker
    docker run --rm --runtime=runsc hello-world

gvisor-test:
    docker run --rm --runtime=runsc hello-world
