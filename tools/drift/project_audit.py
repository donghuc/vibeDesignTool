import json,os,glob,collections,re,sys
R=os.path.abspath(os.path.join(os.path.dirname(__file__),'..','..')); P=os.path.join(os.path.dirname(R),'projects',sys.argv[1])
LIB=R+'/design-system/products/kinsense/screens'
C=collections.Counter
headless=set(f[:-5] for f in os.listdir(R+'/design-system/systems/headless/components'))|set(f[:-5] for f in os.listdir(R+'/design-system/products/kinsense/components'))
prim={c['name']:bool(c.get('layout')) for c in json.load(open(R+'/design-system/foundation/primitives.json'))['components']}
cls=lambda u:'component' if u in headless else ('layout' if prim.get(u) else 'primitive')
def nodes(body):
    out={}
    def walk(ns,parent):
        for n in ns:
            if not isinstance(n,dict) or 'use' not in n: continue
            p=(parent+'/' if parent else '')+n.get('id','?'); out[p]=n
            if isinstance(n.get('children'),list): walk(n['children'],p)
            for sn,sv in (n.get('slots') or {}).items():
                if isinstance(sv,list): walk(sv,p+'/'+sn)
    walk(body,''); return out
own=lambda n:{k:v for k,v in n.items() if k not in('children','slots')}
# library override vocabulary: (component,key,value)
vocab=set(); libnodes={}
for f in glob.glob(LIB+'/*/*.json'):
    d=json.load(open(f)); ns=nodes(d.get('body',[])); libnodes[f]=ns
    for n in ns.values():
        for k,v in (n.get('overrides') or {}).items(): vocab.add((n['use'],k,json.dumps(v)))
proj=json.load(open(P+'/project.json')); pulled={p['to']:p['from'] for p in proj.get('pulled',[])}
print('pulled records:',len(pulled))
tot=C(); added_all=[]; seen=set()
rows=[]
for f in sorted(glob.glob(P+'/screens/*/*.json')):
    rel=os.path.relpath(f,P+'/screens'); d=json.load(open(f)); ns=nodes(d.get('body',[]))
    # origin: pulled file, else the library screen of same name (any state) with most shared ids
    cand=[l for l in libnodes if os.path.relpath(l,LIB).split('@')[0]==rel.split('@')[0]]
    if rel in pulled: cand=[LIB+'/'+pulled[rel]]
    best=max(cand,key=lambda l:len(set(libnodes[l])&set(ns)),default=None)
    base=libnodes.get(best,{})
    new=[(p,n) for p,n in ns.items() if p not in base]
    changed=[(p,n) for p,n in ns.items() if p in base and json.dumps(own(n),sort_keys=True)!=json.dumps(own(base[p]),sort_keys=True)]
    removed=[p for p in base if p not in ns]
    rows.append((rel, os.path.relpath(best,LIB) if best else 'NONE', len(ns), len(new), len(changed), len(removed), 'pulled' if rel in pulled else 'built'))
    for p,n in new:
        key=(rel.split('@')[0],p,json.dumps(own(n),sort_keys=True))
        if key in seen: continue
        seen.add(key); added_all.append((rel,p,n))
for r in rows: print(r)
print('\nDISTINCT ADDED NODES',len(added_all))
print(C(cls(n['use']) for _,_,n in added_all)); print(C(n['use'] for _,_,n in added_all).most_common())
inst=[x for x in added_all if cls(x[2]['use'])=='component']
ov=[(n['use'],k,json.dumps(v)) for _,_,n in inst for k,v in (n.get('overrides') or {}).items()]
print('instances',len(inst),'with overrides',sum(1 for _,_,n in inst if n.get('overrides')))
print('override pairs',len(ov),'seen in library',sum(1 for o in ov if o in vocab),'new',[o for o in ov if o not in vocab])
lit=[];num=[]
def scan(rel,p,o,path=''):
    for k,v in o.items():
        if k in('id','use','on','text','title','label','when','each','src','image','name'): continue
        if isinstance(v,dict): scan(rel,p,v,path+k+'.')
        elif isinstance(v,str) and re.match(r'^#[0-9a-fA-F]{3,8}$',v): lit.append((rel,p,path+k,v))
        elif isinstance(v,(int,float)) and not isinstance(v,bool): num.append((rel,p,path+k,v))
for rel,p,n in added_all: scan(rel,p,own(n))
print('literal colours',len(lit),C(v for *_,v in lit).most_common()); print('literal numbers',len(num),C((k,v) for *_,k,v in num).most_common(20))
print('\nADDED NODE LIST')
for rel,p,n in added_all: print(' ',rel.split('/')[-1][:44].ljust(44),p[-46:].ljust(46),n['use'],json.dumps({k:v for k,v in own(n).items() if k not in('id','use','on')})[:150])
# flow
fl=json.load(open(P+'/flows/main.json')); keys={}
for f in glob.glob(P+'/screens/*/*.json'):
    d=json.load(open(f)); keys[d['screen']+'@'+d['state']]=f
reach={fl['start']}; ch=True
while ch:
    ch=False
    for l in fl['links']:
        if l['from'] in reach and l['to'] not in reach: reach.add(l['to']); ch=True
linked=set(l['from'] for l in fl['links'])|set(l['to'] for l in fl['links'])
print('\nscreens',len(keys),'links',len(fl['links']),'reached from start',len(reach))
print('in no link at all:',sorted(k for k in keys if k not in linked))
print('dangling links:',[l for l in fl['links'] if l['from'] not in keys or l['to'] not in keys])
# events: does emitting node exist
for l in fl['links']:
    if l['on'].startswith('after:'): continue
    d=json.load(open(keys[l['from']])); 
    if '"emit": "%s"'%l['on'] not in json.dumps(d): print('NO EMITTER', l)
