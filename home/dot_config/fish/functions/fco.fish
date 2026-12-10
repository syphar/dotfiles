# fco - checkout git branch (including remote branches), sorted by most recent commit
# remote branches are checked out as a new local branch if they don't exist
function fco
    set -l branch (
    git for-each-ref --sort=-committerdate refs/heads refs/remotes --format="%(refname:short)" |
    fzf \
      --no-sort \
      --preview="git --no-pager branchdiff -150 '..{}'"
  )
    and if git show-ref --verify --quiet "refs/remotes/$branch"
        # remote/name: switch to the local branch if it exists, else create it tracking the remote one
        set -l local (string split -m1 / -- $branch)[2]
        if git show-ref --verify --quiet "refs/heads/$local"
            git switch -- $local
        else
            git switch --track $branch
        end
    else
        git switch -- $branch
    end

    commandline -f repaint
end
