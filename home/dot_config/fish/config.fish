# the server's login shell is fish 3, but the plugins need fish 4: continue in the one from mise.
# Runs it once first, a broken binary must not lock us out.
set -l mise_fish ~/.local/share/mise/installs/fish/latest/fish
if status is-interactive; and test (string split -f1 . $version) -lt 4; and $mise_fish --version &>/dev/null
    status is-login; and exec $mise_fish --login
    exec $mise_fish
end

source $__fish_config_dir/aliases.fish
source $__fish_config_dir/key_bindings.fish
source $__fish_config_dir/environment.fish
# theme files with [dark]/[light] sections need fish >= 4.3; older fish (server) keeps its defaults
if test (string split -f1 . $version) -ge 4
    fish_config theme choose kanagawa --color-theme=dark 2>/dev/null
end

# before starship/zoxide, which are installed via mise
mise activate fish | source

starship init fish | source

# hide greeting
set -g fish_greeting

if status --is-interactive
    fzf_configure_bindings --directory=\cf

    set -Ux CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense' # optional
    carapace _carapace | source

    direnv hook fish | source

    zoxide init fish --cmd cd | source

    # upgrade open-file limit for vim & docs.rs
    ulimit -n 10000
end

# vim: et ts=4 sts=4 sw=4
