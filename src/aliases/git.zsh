# This file contains git related aliases

alias gs="git status"
alias gb="git branch"

## Functions

function ga(){
  if [[ -z "$1" ]]; then
    print -u2 "ERROR: Commit is required!"
    return 1
  fi

  git add -A
  git commit -m "$1"
  git push
}
