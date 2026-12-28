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
    if test (string split -f1 . $version) -ge 4
        fzf_configure_bindings --directory=\cf
    else
        # shortcut: fish 3 doesn't know fzf.fish's "ctrl-r" key names; drop once the server has fish 4
        fzf_configure_bindings --directory=\cf --git_log=\e\cl --git_status=\e\cs \
            --history=\cr --processes=\e\cp --variables=\cv
        # puffer-fish needs fish 4 (`commandline --search-field`): drop its bindings
        # and the handler that would re-add them when fish_key_bindings changes
        functions -e _puffer_fish_key_bindings
        bind -M insert -e . ! '$' '*'
        # autopair needs fish 4 too; its keys are only bound at the first prompt, so
        # dropping the handler is enough
        functions -e _autopair_key_bindings
        # fish 3 has no `commandline --tokens-expanded`; --tokenize doesn't expand ~ and variables
        functions _fzf_search_directory | string replace -- --tokens-expanded --tokenize | source
    end

    set -Ux CARAPACE_BRIDGES 'zsh,fish,bash,inshellisense' # optional
    carapace _carapace | source

    direnv hook fish | source

    zoxide init fish --cmd cd | source

    # upgrade open-file limit for vim & docs.rs
    ulimit -n 10000
end

# vim: et ts=4 sts=4 sw=4
