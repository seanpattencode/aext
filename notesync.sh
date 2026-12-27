set -eu
umask 077
PATH=$HOME/.local/bin:$HOME/micromamba/bin:$PATH
d=${A_SDIR:-$HOME/a}/adata
cd "$d/primary/git/notes"
g(){ git --git-dir="$d/local/notes.git" "$@"; }
grep -q N ../.source
op=${1-}
if [ "$op" = check ];then
 test -w . && test -w "$d/local/notes.git" && test ! -e "$d/local/notes.git/index.lock" || exit 1
else
 g add -fA .
 g diff --cached --quiet || g commit -qm Notes
fi
if peer=$(g config notes.primary);then
 export GIT_SSH_COMMAND="ssh -oBatchMode=yes -oStrictHostKeyChecking=yes -oConnectTimeout=5 -oServerAliveInterval=5 -oServerAliveCountMax=1"
 send(){ $GIT_SSH_COMMAND -nT "$peer" '~/.local/bin/a notesync' "$@"; }
 if [ "$op" = check ];then result=$(send check)
 else
  result=$(send)
  url=$peer:a/adata/local/notes.git
  g fetch -q "$url" notes
  g merge-tree --write-tree HEAD FETCH_HEAD >/dev/null
  g merge -q --no-edit FETCH_HEAD
  if [ "$(g rev-list -1 FETCH_HEAD..)" ];then
   g push -q "$url" HEAD:notes
   result=$(send)
  fi
 fi
else
 result=$(flock -F . python3 "$HOME/aext/noteplace.py" "$op")
fi
[ "$op" = check ] || sh "$HOME/aext/notecommit.sh"
rev=$(g rev-parse --short=10 HEAD)
[ "$result" != Ubuntu ] || result="Ubuntu · $rev"
status=$(g --no-optional-locks status --porcelain)
if [ -z "$status" ] && [ "${result##* }" = "$rev" ];then echo "$result"
elif [ "$op" = check ];then echo 'Master reachable · run a sync'
else exit 1;fi
