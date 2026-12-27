from migrate_snapshot import *
import subprocess as sp
k=sys.argv[1];x=files(a,k);y=files(b,k)
if not x or any(x[f]!=y[f] for f in x.keys()&y.keys()) or k.islower() and x!=y:sys.exit(2)
if k.isupper():
 if not x.items()<=snapshot()[0].items():
  sp.check_output(['bash',sys.argv[2],'reuse'])
  if not x.items()<=snapshot()[0].items():sys.exit(3)
 for f in x.keys()-y.keys():
  p=Path(b,f);p.parent.mkdir(parents=True,exist_ok=True)
  with p.open('xb') as w:w.write(x[f])
 def git(*cmd):return sp.check_output(['git','--literal-pathspecs','-C',b,*cmd,'--',*x])
 git('add','-f')
 if git('diff','--cached','--name-only'):git('commit','-qm','Import from a-git')
if x!=files(a,k) or (not x.items()<=files(b,k).items() if k.isupper() else x!=files(b,k)):sys.exit(3)
print(len(x))
