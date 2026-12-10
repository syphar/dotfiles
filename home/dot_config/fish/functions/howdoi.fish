function howdoi --description 'Ask Claude for a shell command and print only the command'
    argparse m/model= h/help -- $argv
    or return 2

    if set -q _flag_help; or test (count $argv) -eq 0
        echo "Usage: howdoi [--model MODEL] QUESTION..."
        echo "  e.g. howdoi find files changed in the last day"
        return 0
    end

    set -l model_args
    if set -q _flag_model
        set model_args --model "$_flag_model"
    end

    printf '%s\n' "You are a CLI reference. Answer with exactly one shell command that does what the user asks, ready to paste and run.
Output only the command: no explanation, no markdown, no code fences, no backticks, no leading \$.
Prefer long option names (--recursive, not -r) wherever the tool supports them.
If several commands are needed, join them on one line with && or a pipe.
Use $(uname -s) conventions and fish shell syntax where the shell matters.

Task: $argv" | claude-last-message $model_args
end
