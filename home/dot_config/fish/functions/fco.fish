# fco - checkout git branch (including remote branches), sorted by most recent commit
# origin branches are checked out as a local branch, other remotes (forks, for reviews) detached
function fco
    set -l branch (
    git for-each-ref --sort=-committerdate refs/heads refs/remotes --format="%(refname:short)" |
    fzf \
      --no-sort \
      --preview="git --no-pager branchdiff -150 '..{}'"
  )
    and if git show-ref --verify --quiet "refs/remotes/$branch"; and not string match -q 'origin/*' -- $branch
        git switch --detach $branch
    else
        git switch (string replace -r '^origin/' '' -- "$branch")
    end

    commandline -f repaint
end
