# desktop notification (shown by ghostty, via OSC 777) when a long command finishes;
# replaces franciscolourenco/done. Works inside tmux with `allow-passthrough on`.
# shortcut: notifies even when the terminal is focused, add focus detection if that gets annoying
status is-interactive; or exit

set -g notify_long_commands_after 10000 # ms
set -g notify_long_commands_exclude nvim vim ssh tmux man less btm gitui yazi watch

function __notify_long_command --on-event fish_postexec
    set -l exit_status $status
    test "$CMD_DURATION" -ge $notify_long_commands_after; or return
    set -l cmd (string split -f1 ' ' -- $argv[1])
    contains -- $cmd $notify_long_commands_exclude; and return

    set -l title (test $exit_status -eq 0; and echo "✓ done"; or echo "✗ failed ($exit_status)")
    set -l body (string sub -l 80 -- (string replace -a ';' ',' -- $argv[1]))" ("(math -s0 $CMD_DURATION / 1000)"s)"
    set -l seq (printf '\e]777;notify;%s;%s\a' $title $body)
    if set -q TMUX
        # tmux passthrough: wrap in DCS and double every ESC
        set seq (printf '\ePtmux;%s\e\\' (string replace -a \e \e\e -- $seq))
    end
    printf '%s' $seq
end
