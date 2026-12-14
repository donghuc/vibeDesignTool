import json,re,os,collections,sys
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..'))
# Inputs and output live in DRIFT_DIR (default ~/scratch/drift): files.txt, val.txt -> out.json
D=os.environ.get('DRIFT_DIR',os.path.expanduser('~/scratch/drift'))
S=R+'/design-system/products/kinsense/screens'
C=collections.Counter
tok=json.load(open(R+'/tools/token-generator/out/resolved-kinsense-light.json'))
hex2tok=collections.defaultdict(list)
for k,v in list(tok['sem'].items())+list(tok['ramps'].items()):
    if isinstance(v,str): hex2tok[v.lower()[:7]].append(k)
spacing=set(tok['spacing'].values()); radius=set(tok['radius'].values())
headless=set(f[:-5] for f in os.listdir(R+'/design-system/systems/headless/components'))
local=set(f[:-5] for f in os.listdir(R+'/design-system/products/kinsense/components'))
prim={c['name']:bool(c.get('layout')) for c in json.load(open(R+'/design-system/foundation/primitives.json'))['components']}
def cls(u):
    if u in headless: return 'headless'
    if u in local: return 'local'
    if u in prim: return 'layout' if prim[u] else 'primitive'
    return '?'
files=[l.strip() for l in open(os.path.join(D,'files.txt')) if '/specimen/' not in l]
# node walk
pathuse={}  # (file,path)->node
allnodes=[]; seen=set(); uniq=[]
def walk(nodes,parent,file,screen):
    for n in nodes:
        if not isinstance(n,dict) or 'use' not in n: continue
        p=(parent+'/' if parent else '')+n.get('id','?')
        pathuse[(file,p)]=n
        own={k:v for k,v in n.items() if k not in('children','slots')}
        key=(screen,p,json.dumps(own,sort_keys=True))
        allnodes.append(n)
        if key not in seen: seen.add(key); uniq.append((screen,p,n))
        if isinstance(n.get('children'),list): walk(n['children'],p,file,screen)
        for sn,sv in (n.get('slots') or {}).items():
            if isinstance(sv,list): walk(sv,p+'/'+sn,file,screen)
            elif isinstance(sv,dict): walk([sv],p+'/'+sn,file,screen)
meta={}
for f in files:
    d=json.load(open(R+'/'+f)); rel=f.split('/screens/')[1]
    screen=rel.split('@')[0]; meta[f]=d
    walk(d.get('body',[]),'',f,screen)
out={}
out['files']=len(files); out['layout_files']=sum(1 for d in meta.values() if 'layoutFrom' not in d)
out['modes']=C(d.get('mode') for d in meta.values())
out['areas']=C(f.split('/screens/')[1].split('/')[0] for f in files)
tot=C(n['use'] for n in allnodes); un=C(n['use'] for _,_,n in uniq)
out['nodes_total']=len(allnodes); out['nodes_uniq']=len(uniq)
out['by_class_total']=C(); out['by_class_uniq']=C()
for u,c in tot.items(): out['by_class_total'][cls(u)]+=c
for u,c in un.items(): out['by_class_uniq'][cls(u)]+=c
out['use']={u:[cls(u),tot[u],un[u]] for u in tot}
out['headless_unused']=sorted(headless-set(tot))
# overrides (unique instances)
ov=collections.defaultdict(lambda:{'inst':0,'with':0,'keys':collections.defaultdict(C)})
for sc,p,n in uniq:
    u=n['use']
    if cls(u) not in('headless','local'): continue
    ov[u]['inst']+=1
    o=n.get('overrides') or {}
    if o: ov[u]['with']+=1
    for k,v in o.items(): ov[u]['keys'][k][json.dumps(v)]+=1
out['overrides']={u:{'inst':d['inst'],'with':d['with'],'keys':{k:c.most_common(8)+[('__distinct',len(c)),('__n',sum(c.values()))] for k,c in d['keys'].items()}} for u,d in ov.items()}
# screens spread per override key
spread=collections.defaultdict(set)
for sc,p,n in uniq:
    for k,v in (n.get('overrides') or {}).items(): spread[(n['use'],k,json.dumps(v))].add(sc)
out['spread']=sorted([(len(s),)+k for k,s in spread.items()],reverse=True)[:45]
# validator literals
cur=None; lit=set(); 
for line in open(os.path.join(D,'val.txt')):
    m=re.match(r'^ok\s+(\S+)',line)
    if m: cur=m.group(1); continue
    m=re.match(r'^\s+warning (.+?): (literal colour (#\w+)|literal (-?[\d.]+)); use',line)
    if not m or cur is None or '/specimen/' in cur: continue
    path=m.group(1); np=path.split('.')[0]; prop=path[len(np)+1:]
    n=pathuse.get((cur,np)); use=n['use'] if n else ('<screen>' if '/' not in np and not n else '?')
    screen=cur.split('/screens/')[1].split('@')[0]
    lit.add((screen,path,use,prop,m.group(3) or '', m.group(4) or ''))
cols=[l for l in lit if l[4]]; nums=[l for l in lit if l[5]]
out['lit_col_uniq']=len(cols); out['lit_num_uniq']=len(nums)
def norm(h):
    h=h.lower()
    return h
cc=C(norm(l[4]) for l in cols)
def match(h):
    base=h[:7]; a=h[7:9]
    t=hex2tok.get(base,[])
    return ('token' if (a in('','ff') and t) else 'token+alpha' if t else 'none', t[:3])
out['col_values']=[(h,c)+match(h) for h,c in cc.most_common(60)]
out['col_distinct']=len(cc)
mk=C(); 
for l in cols: mk[match(norm(l[4]))[0]]+=1
out['col_match']=mk
out['col_by_use_prop']=C((l[2],l[3]) for l in cols).most_common(40)
out['num_by_use_prop']=C((l[2],l[3]) for l in nums).most_common(50)
# numeric: spacing-ish props on/off scale
def kind(prop):
    p=prop.split('.')[-1].lower()
    if p in('x','y','bottom','top','left','right'): return 'position'
    if p in('width','height','size','iconsize') or 'width' in p or 'height' in p or 'size' in p: return 'size'
    if 'radius' in p: return 'radius'
    if 'gap' in p or 'padding' in p or 'pad' in p or 'inset' in p or 'spacing' in p: return 'spacing'
    return 'other:'+p
kc=C(); onscale=C(); offvals=collections.defaultdict(C)
for l in nums:
    k=kind(l[3]); kc[k]+=1; v=float(l[5])
    if k=='spacing':
        if v in spacing: onscale['spacing_on']+=1
        else: onscale['spacing_off']+=1; offvals['spacing'][v]+=1
    if k=='radius':
        if v in radius: onscale['radius_on']+=1
        else: onscale['radius_off']+=1; offvals['radius'][v]+=1
out['num_kind']=kc; out['scale']=onscale; out['off']={k:c.most_common(15) for k,c in offvals.items()}
out['num_other']=C(l[3].split('.')[-1] for l in nums if kind(l[3]).startswith('other')).most_common(20)
# text
ts=C(); tw=C(); tcol=C()
for sc,p,n in uniq:
    if n['use'] in('RawText','Text'):
        ts[(n['use'],str(n.get('style')))]+=1
        if 'color' in n: tcol[str(n['color'])]+=1
out['text_styles']=ts.most_common(40); out['text_colors']=tcol.most_common(25)
# icons
pi=set(json.load(open(R+'/design-system/products/kinsense/icons/icons.json'))['icons'])
hi=set(json.load(open(R+'/design-system/systems/headless/icons/icons.json'))['icons'])
ic=C()
def icons(o):
    if isinstance(o,dict):
        for k,v in o.items():
            if isinstance(v,str) and (v in pi or v in hi) and k not in('id','text','label','title'): ic[v]+=1
            else: icons(v)
    elif isinstance(o,list):
        for v in o: icons(v)
for sc,p,n in uniq: icons({k:v for k,v in n.items() if k not in('children','slots')})
out['icons']={'product_pack':len(pi),'headless_pack':len(hi),'product_used':len([i for i in ic if i in pi]),'headless_used':len([i for i in ic if i in hi and i not in pi]),
 'product_refs':sum(c for i,c in ic.items() if i in pi),'headless_refs':sum(c for i,c in ic.items() if i in hi and i not in pi),
 'product_top':[(i,c) for i,c in ic.most_common(200) if i in pi][:25],'product_unused':sorted(pi-set(ic))}
# images
im=C(n.get('src','').split('/')[0] for sc,p,n in uniq if n['use']=='Image')
out['images']=im.most_common()
# primitives: Stack as box, Free
out['stack_box']=sum(1 for sc,p,n in uniq if n['use']=='Stack' and ('background' in n or 'radius' in n)); out['stack']=un['Stack']
# per area drift
ar=collections.defaultdict(C)
for sc,p,n in uniq:
    a=sc.split('/')[0]; c=cls(n['use']); ar[a][c]+=1
    if c in('headless','local'):
        ar[a]['inst']+=1
        if n.get('overrides'): ar[a]['ovr']+=1
for l in cols: ar[l[0].split('/')[0]]['litcol']+=1
for l in nums: ar[l[0].split('/')[0]]['litnum']+=1
out['area']={a:dict(c) for a,c in ar.items()}
json.dump(out,open(os.path.join(D,'out.json'),'w'),indent=1,default=lambda o: dict(o) if isinstance(o,(C,dict)) else list(o))
print('unmatched paths', sum(1 for l in lit if l[2]=='?'))
