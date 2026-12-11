function git --description 'Use ghq for simple interactive Git clones'
    if status is-interactive
        and test (count $argv) -eq 2
        and test "$argv[1]" = clone
        and string match -rq '^(https?://[^/]+/[^/]|ssh://[^/]+/[^/]|[^@/:]+@[^/:]+:.+)' -- "$argv[2]"
        and command -q ghq
        command ghq get --vcs git --no-recursive -- "$argv[2]"
    else
        command git $argv
    end
end
