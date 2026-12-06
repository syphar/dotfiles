# fco - checkout git branch (including remote branches), sorted by most recent commit
# remote branches are checked out as a new local branch if they don't exist
function fco
  set -l branch (
    git for-each-ref --sort=-committerdate refs/heads refs/remotes --format="%(refname:short)" |
    fzf \
      --no-sort \
      --preview="git --no-pager branchdiff -150 '..{}'"
  ); \
  and git switch (string replace -r '^origin/' '' -- "$branch");

  commandline -f repaint
end
