set -eu
umask 077
s=${0%.sh}
b=${s}_backup.sh
d=${A_SDIR:-$HOME/a}/adata/primary/git
case "$*" in
backup) exec bash "$b";;
check) cd "$d";test -d .git;test -s .source;test -s common/prompts/default.txt
git fsck --connectivity-only --no-dangling;exec git log -1 --format='Verified local Git · %h';;
txt|index) cd "${d%/primary/git}/local"
t=$(mktemp -d drive.XXXXXXXXXXXX);trap 'rm -r "$t"' EXIT
if [ "$1" = txt ];then f=test.txt;echo "TEST COPY ONLY $t" >"$t/src"
else f=index.txt.enc;a sync --fetch >"$t/src";fi
r=a-gdrive2:a-$t-$f;rclone copyto --immutable "$t/src" "$r"
trap 'rm -r "$t";rclone deletefile "$r" || exit 1' EXIT
rclone copyto "$r" "$t/back";cmp "$t/src" "$t/back"
echo "Verified $f · $(wc -c <"$t/back") bytes identical";exit;;
ssh\ *) shift;bash "$b" reuse;exec python3 "${s}_ssh.py" "$@";;
table|table\ *) k=${2-};;
docs|'docs --copy') k=DP;;
*) echo 'a migrate backup | table | check | docs [--copy] | ssh NAME KEY [--copy]';exit 2;;esac
cd "${d%/primary/git}"
case $k in G|L|R)
 case $k in R)set -- sync;;G)set -- notesync drive;;L)set -- notesync local;;esac
 if a "$@" >/dev/null;then msg='Verified notes';else msg='Notes sync failed. Check a sync.';fi
 k=;;esac
if [ "$k" ];then
 case $k in DP|[dnspDNSP]);;*)exit 2;;esac
 test -d "$d/.git"||git init -qb docs "$d"
 exec 9>"$d/.git/save";flock 9
 test "$(git -C "$d" branch --show-current)$(git -C "$d" remote)" = docs
fi
m=$d/.source;v=$(cat "$m" 2>/dev/null||:)
case $v in 'TEST COPY ONLY') v=dp;;Local)v=DP;;esac
if [ "$k" ];then
 if n=$(python3 "${s}_store.py" "$k" "$b");then
  v=$(echo "$v"|tr -d "$k$(echo "$k"|tr a-zA-Z A-Za-z)")
  case $k in [A-Z]*) v=$v$k;to=Local;;*)to=a-git;;esac
  if [ "$*" = 'docs --copy' ];then v=${v%DP}dp;to='Local test';fi
  test -f "$m"||echo /.source >>"$d/.git/info/exclude"
  echo "$v" >"$d/.git/roots";mv "$d/.git/roots" "$m"
  case $k in *[Pp]) p=common/prompts/default.txt;l=$HOME/.codex/AGENTS.md
   r=$PWD/git;case $k in *P)r=$d;;esac
   case $(readlink "$l") in "$d/$p"|"$PWD/git/$p")ln -sfn "$r/$p" "$l";;esac;;esac
  msg="Verified $n files · $to active"
 else case $? in 2)msg="Copies differ";;3)msg="Readback failed";;*)msg="Backup or copy failed";;esac
  msg="$msg. Master unchanged.";fi
fi
echo "${msg-}"
if [ "$k" = DP ];then test "${msg%% *}" = Verified;exit;fi
python3 "${s}_table.py" "$v"
