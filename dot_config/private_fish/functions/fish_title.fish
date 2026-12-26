function fish_title
    set -l sbx
    set -q IS_IN_BWRAP_SANDBOX && set sbx "[SBX]"

    # If we're connected via ssh, we print the hostname.
    set -l ssh
    set -q SSH_TTY && set ssh "["(prompt_hostname | string sub -l 10 | string collect)"]"

    set -l cmd
    if set -q argv[1]
        # An override for the current command is passed as the first parameter.
        # This is used by `fg` to show the true process name, among others.
        set cmd $argv[1]
    else
        set cmd (status current-command)
        # Don't print "fish" because it's redundant
        test "$cmd" = fish && set cmd
    end

    echo -- $sbx $ssh (string sub -l 20 -- $cmd) (prompt_pwd -d 1 -D 1)
end
