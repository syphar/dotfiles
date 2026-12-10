function claude-last-message --description 'Run claude with stdin and print its reply'
    argparse m/model= h/help -- $argv
    or return 2

    if set -q _flag_help
        echo "Usage: claude-last-message [--model MODEL]"
        echo "  Reads the prompt from stdin and prints the model's reply"
        return 0
    end

    set -l model haiku
    if set -q _flag_model
        set model "$_flag_model"
    end

    # read stdin first: a piped-in function's stdin doesn't reach commands inside (...)
    read -lz prompt

    # no settings/hooks/plugins/MCP/tools: a plain one-shot completion
    set -l message (printf '%s' "$prompt" | command claude -p \
        --model "$model" \
        --setting-sources "" \
        --strict-mcp-config \
        --tools "" \
        --disable-slash-commands \
        --no-session-persistence | string collect)
    or begin
        set -l exit_code $status
        echo "claude-last-message: claude failed" >&2
        return $exit_code
    end

    if test -z "$message"
        echo "claude-last-message: claude returned an empty message" >&2
        return 1
    end

    printf '%s\n' "$message"
end
