from migrate_snapshot import *
import subprocess as sp
peer=sp.call(['git','--git-dir=local/notes.git','config','--get','notes.primary'],stdout=-3)==0
data,r,t=snapshot()
m=sys.argv[1];where=''
for k,s in zip('dpns',('Docs','Prompts','Notes','SSH files')):
 if peer and k!='n':continue
 x={} if peer else files(a,k);y=files(b,k);u=k.upper();v=u in m;q=k in m;z=y if v or q else x
 n=len(x.items()&y.items());e=len(y.keys()-x.keys())
 label='Local test' if q else 'Local' if v else 'a-git'
 diff='Identical' if x==y else 'a-git only' if not y else f'{n}/{len(x)} match'+(f' · {e} outside a-git' if e else '')
 def btn(c,l):return f'<button onclick="mt(\'{c}\',\'{s}\',{int(q)})">{l}</button>'
 act='' if v and n==len(x) else btn(u,'Keep local as master' if q else 'Copy to local')
 if v or q:act+=btn(k,'Use a-git')
 if k=='n' and v and Path('local/notes.git/config').exists():
  from notechain import old
  cloud=old.startswith('a-gdrive2:')
  label='Drive' if cloud else 'Ubuntu'
  act=btn('R','Sync notes')
  if not peer:act+=btn('L','Use Ubuntu') if cloud else btn('G','Use Drive')
  where='<details><summary>Notes master</summary>'+escape(old)+'</details>'
 if peer:diff=f'{len(y)} cached files'
 count='See Ubuntu' if peer else f'{len(z.items()&data.items())} / {len(z)}'
 print(f'<tr><td>{s}<td>{label}<td>{count}<tr><td colspan=3>{diff}<aside>{act}</aside>',end='')
print('</table>'+where+('' if peer else stamp(r,t)))
