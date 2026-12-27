from notechain import *
import sys
# Adding notes leaves the index unchanged. Update notes= only when moving the collection.
# One master per object (Gray et al., The Dangers of Replication and a Solution, 1996, §7).
# Inspired by Plan 9 and Brave Sync pairing (brave/brave-core@89d76a2c, HandleSetSyncCode).
to=sys.argv[1]
if old==local and not to:print("Ubuntu");sys.exit()
from notepublish import *
def tip(ref='HEAD'):return read([*git,'rev-parse',ref])[:40].decode()
def head():return read(['rclone','cat','--count=128',dest],timeout=6 if to=='check' else 90).decode()
dest=old or local
rev=''
if dest!=local:
 path=head() if re.fullmatch(prefix+r'[a-f0-9]{24}\.head',dest) else dest
 if not re.fullmatch(prefix+r'[a-f0-9]{40}-[a-f0-9]{10}\.age',path):sys.exit('Unknown Notes master')
 rev=path[len(prefix):][:40]
 if to=='check':read(['rclone','lsjson','--stat',path],timeout=6)
 elif to=='local' or tip()!=rev:
  download(path)
  run([*git,'fetch','-q',bundle,'notes'])
  if tip('FETCH_HEAD')!=rev:sys.exit('Drive changed')
  run([*git,'merge','--ff-only','-q','FETCH_HEAD'])
elif to=='check':
 if not old or not Path(old.split(':',1)[1]).samefile('.'):sys.exit('Wrong master')
 with tempfile.TemporaryFile(dir='.'):pass
if to=='local':dest=local
elif (to=='drive' or not to and rev) and tip()!=rev:
 if not dest.endswith('.head'):dest=prefix+os.urandom(12).hex()+'.head'
 path=publish()
 read(['rclone','rcat',dest],input=path.encode())
 if head()!=path:sys.exit('Drive head changed')
 rev=path[len(prefix):][:40]
if old!=dest:save(dest)
print('Ubuntu' if dest==local else 'Google Drive · '+rev[:10])
