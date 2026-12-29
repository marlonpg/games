"""Generates data/catalog.json and every file in data/levels.  Run: python tools/gen_levels.py
Deterministic (fixed seeds). Placement uses the real sprites, so every pile is legible:
reachable objects are >=70% visible and buried ones always peek out."""
import json, os, random, glob
import numpy as np
from PIL import Image
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); D=os.path.join(ROOT,'data')
N_ORG,N_FIND=40,20
I={'book_red':('books','Livro vermelho','Red book'),'book_green':('books','Livro verde','Green book'),'book_blue':('books','Livro azul','Blue book'),'notebook':('books','Caderno','Notebook'),'magazine':('books','Revista','Magazine'),'book_stack':('books','Livros empilhados','Stacked books'),'comic':('books','Gibi','Comic'),'atlas':('books','Atlas','Atlas'),
'toy_car':('toys','Carrinho','Toy car'),'plush':('toys','Pelúcia','Plush lamb'),'yoyo':('toys','Ioiô','Yo-yo'),'ball':('toys','Bola','Ball'),'blocks':('toys','Blocos','Blocks'),'robot':('toys','Robô','Robot'),'duck':('toys','Patinho','Duck'),'top':('toys','Pião','Spinning top'),
'tshirt':('clothes','Camiseta azul','Blue T-shirt'),'sock':('clothes','Meia listrada','Striped sock'),'coat':('clothes','Casaco','Coat'),'cap':('clothes','Gorro','Beanie'),'scarf':('clothes','Cachecol','Scarf'),'shorts':('clothes','Shorts','Shorts'),'dress':('clothes','Vestido','Dress'),'gloves':('clothes','Luvas','Gloves'),
'camera':('misc','Câmera','Camera'),'mug':('misc','Caneca','Mug'),'key':('misc','Chave','Key'),'headphones':('misc','Fones','Headphones'),'glasses':('misc','Óculos','Glasses'),'watering_can':('misc','Regador','Watering can')}
T=lambda p,e:{'pt_BR':p,'en':e}
def dump(path,obj): json.dump(obj,open(os.path.join(D,path),'w',encoding='utf8',newline='\n'),ensure_ascii=False,indent=1)
dump('catalog.json',{'categories':{'books':T('Livros','Books'),'toys':T('Brinquedos','Toys'),'clothes':T('Roupas','Clothes'),'misc':T('Achados','Finds')},
 'destinations':{'BIN-BOOKS':{'sprite':'books','accepts':['books'],'name':T('Estante','Bookcase')},'BIN-TOYS':{'sprite':'toys','accepts':['toys'],'name':T('Baú','Toy chest')},'BIN-CLOTHES':{'sprite':'clothes','accepts':['clothes'],'name':T('Cesto','Basket')}},
 'items':{k:{'category':v[0],'sprite':k,'name':T(v[1],v[2])} for k,v in I.items()}})
MASK={k:np.array(Image.open(f'{ROOT}/assets/art/items/{k}.png').convert('RGBA'))[:,:,3]>127 for k in I}
CAT={c:[k for k,v in I.items() if v[0]==c] for c in ('books','toys','clothes','misc')}
PRE={'books':'BOOK','toys':'TOY','clothes':'CLOTH','misc':'FIND'}; BIN={'books':'BIN-BOOKS','toys':'BIN-TOYS','clothes':'BIN-CLOTHES'}
SLOT={'A':(66,458),'B':(180,432),'C':(290,440),'D':(122,484),'E':(238,484),'F':(290,392),'G':(128,412),'BED':(95,292)}
TIMES=['morning','afternoon','evening','night']
def visible(objs):
    own=np.full((700,480),-1,int)
    for i,(it,x,y,z) in sorted(enumerate(objs),key=lambda t:t[1][3]):
        m=MASK[it]; own[y-24+60:y+24+60,x-28+60:x+28+60][m]=i
    return [(own==i).sum()/MASK[o[0]].sum() for i,o in enumerate(objs)]

def pile(rng,slot,stack):
    """stack is top->bottom. Try offsets until the top is clear and each buried object still peeks out."""
    best=None
    for _ in range(400):
        x,y=SLOT[slot]; pos=[]; side=rng.choice([-1,1])
        for d in range(len(stack)):
            pos.append((x+(0 if d==0 else side*rng.randint(3,13)),y)); side=-side; y-=rng.randint(7,12)
        objs=[(it,*pos[len(stack)-1-i],len(stack)-i) for i,it in enumerate(stack)]
        v=visible(objs); s=min(min(q,.35) for q in v)
        if best is None or s>best[0]: best=(s,objs)
        if s>=.3: break
    return best[1]

def solvable(objs):
    """objs still use indexes. Greedy is exact here: storing something never blocks anything else."""
    done=set(); locked=any(o['item']=='key' for o in objs); key=next((i for i,o in enumerate(objs) if o['item']=='key'),None)
    while True:
        nxt=[i for i,o in enumerate(objs) if i not in done and all(b in done for b in o['blockers']) and (not locked or key in done or I[o['item']][0]!='toys')]
        if not nxt: return len(done)==len(objs)
        done.update(nxt)

def organize(n,stacks,time,cross=(),names=None,lock=False,seed=0):
    for attempt in range(60):
        rng=random.Random(n*1000+attempt+seed); cnt={}; objs=[]; ids={}; raw=[]
        for rank,sl in enumerate(sorted(stacks,key=lambda s:SLOT[s][1])):
            prev=None
            for i,(it,x,y,z) in enumerate(pile(rng,sl,stacks[sl])):
                raw.append((it,x,y,rank*5+z)); ids[(sl,i)]=len(raw)-1
                objs.append({'item':it,'position':[x,y],'layer':rank*5+z,'blockers':[prev] if prev is not None else []}); prev=len(raw)-1
        for a,b in cross: objs[ids[b]]['blockers'].append(ids[a])
        if not solvable(objs): raise SystemExit(f'BED-{n:03d}: unsolvable')
        v=visible(raw)
        if all(q>=(.7 if not o['blockers'] else .12) for q,o in zip(v,objs)): break
    else: raise SystemExit(f'BED-{n:03d}: no legible layout {[(o["item"],round(float(q),2)) for q,o in zip(v,objs)]}')
    # ids in reading order of the piles as authored
    order=[ids[(sl,i)] for sl in stacks for i in range(len(stacks[sl]))]
    for k in order:
        o=objs[k]; c=I[o['item']][0]; cnt[c]=cnt.get(c,0)+1; o['object_id']=f'{PRE[c]}-{cnt[c]:02d}' if c!='misc' else 'KEY-01'; o['valid_destination_ids']=[BIN.get(c,'BIN-TOYS')]
    for o in objs: o['blockers']=[objs[b]['object_id'] for b in o['blockers']]
    out=[{k:objs[i][k] for k in ('object_id','item','position','layer','blockers','valid_destination_ids')} for i in order]
    dump(f'levels/BED-{n:03d}.json',{'level_id':f'BED-{n:03d}','name':T(*(names or (f'Quarto {n}',f'Bedroom {n}'))),'environment':'bedroom','mode':'organize','time_of_day':time,'destinations':list(BIN.values()),'locks':{'BIN-TOYS':'KEY-01'} if lock else {},'tutorial':n==1,'objects':out})

for f in glob.glob(D+'/levels/*.json'): os.remove(f)
HAND=[ # the first level is the PRD one; the rest introduce one idea at a time
(('Primeiro dia de organização','First tidy day'),'afternoon',{'A':['book_red','tshirt','toy_car'],'B':['plush','book_green','sock'],'C':['coat','yoyo','notebook']},(),False),
(('Manhã de sábado','Saturday morning'),'morning',{'A':['ball','magazine'],'B':['cap','book_blue','robot'],'C':['shorts','blocks'],'BED':['book_red','scarf']},(),False),
(('Depois da escola','After school'),'evening',{'A':['notebook','coat','yoyo'],'B':['tshirt','toy_car'],'D':['comic','sock'],'C':['duck','magazine','cap']},(),False),
(('Boa noite, bagunça','Good night, mess'),'night',{'D':['scarf','book_green'],'B':['robot','shorts','book_red'],'C':['magazine','blocks'],'BED':['tshirt','top']},(),False),
(('O baú trancado','The locked chest'),'morning',{'A':['book_red','key'],'B':['book_stack','toy_car','cap'],'C':['gloves','robot'],'BED':['dress','duck']},(),True),
(('Dia de lavar roupa','Laundry day'),'afternoon',{'A':['tshirt','sock','book_blue'],'B':['coat','shorts','yoyo'],'C':['scarf','ball'],'BED':['gloves','notebook'],'D':['blocks']},(),False),
(('Hora de brincar','Playtime'),'evening',{'A':['blocks','ball','scarf'],'B':['toy_car','robot','book_green'],'E':['yoyo','duck'],'BED':['plush','shorts'],'F':['comic']},(),False),
(('Um puxa o outro','One leads to another'),'night',{'A':['plush','notebook','gloves'],'B':['cap','book_stack','toy_car'],'D':['yoyo','book_red'],'C':['ball','scarf','magazine']},((('B',0),('D',0)),(('B',0),('C',0))),False),
(('Quarto de visitas','Guest room'),'morning',{'A':['shorts','robot','book_green'],'B':['magazine','scarf','blocks'],'C':['toy_car','tshirt'],'BED':['cap','duck'],'E':['notebook','sock']},(),False),
(('Quem escondeu a chave?','Who hid the key?'),'afternoon',{'A':['atlas','sock','key'],'B':['dress','book_red','robot'],'C':['comic','shorts','duck'],'BED':['tshirt','ball']},(),True),
(('Véspera de viagem','Night before the trip'),'night',{'A':['coat','book_blue','top'],'B':['scarf','toy_car','book_stack'],'C':['cap','magazine','yoyo'],'D':['shorts','ball'],'BED':['notebook','sock']},((('B',1),('D',0)),),False),
(('O quarto dos sonhos','Dream bedroom'),'evening',{'A':['robot','scarf','book_green'],'B':['book_red','dress','blocks'],'C':['tshirt','notebook','ball'],'E':['yoyo','magazine'],'BED':['comic','shorts','toy_car']},((('B',0),('E',0)),),False)]
for i,(nm,t,st,cr,lk) in enumerate(HAND): organize(i+1,st,t,cr,nm,lk)
for n in range(len(HAND)+1,N_ORG+1):
    for seed in range(40):
        rng=random.Random(9000+n*77+seed*1009); p=(n-13)/(N_ORG-13)
        breather=n%5==1                       # every fifth level is a short, easy one
        total=9 if breather else round(11+p*8+rng.randint(-1,1)); total=min(total,20)
        lock=not breather and n%3==1; slots=rng.sample(list(SLOT),min(8,max(4,round(total/2.7))))
        per=[total//3]*3
        for k in range(total%3): per[k]+=1
        rng.shuffle(per); bag=sum((rng.sample(CAT[c],min(k,8)) for c,k in zip(('books','toys','clothes'),per)),[]); rng.shuffle(bag)
        st={s:[] for s in slots}
        for k,it in enumerate(bag): st[slots[k%len(slots)]].append(it)
        cross=[]
        if lock:
            s=max(st,key=lambda s:len(st[s])); st[s].insert(rng.randint(1,len(st[s])),'key')
        if max(map(len,st.values()))>4: continue
        if n>=16 and not breather:             # one pile leaning on another: opens two things at once
            a,b=rng.sample(slots,2); cross=[((a,0),(b,0))]
        try: organize(n,st,TIMES[n%4],cross,None,lock,seed); break
        except SystemExit: continue
    else: raise SystemExit(f'level {n} failed')

ZONES=[(44,300,430,486)]*6+[(106,190,398,426)]*2+[(272,306,388,398),(74,132,280,304),(74,132,280,304),(170,186,236,242),(18,24,264,268)]
FN=[('Cadê a chave?','Where is the key?'),('Fones perdidos','Lost headphones'),('Lanterna na mão','Flashlight in hand'),('O fotógrafo','The photographer'),('Leitura da tarde','Afternoon reading'),('Barulho no escuro','A noise in the dark')]
for n in range(1,N_FIND+1):
    p=(n-1)/(N_FIND-1); dark=n%3==0; nt=min(6,3+n//5); total=round(9+p*10)-(3 if dark else 0)
    for seed in range(4000):
        rng=random.Random(500+n*131+seed*7919)
        tg=rng.sample(CAT['misc'],min(len(CAT['misc']),(nt+1)//2)); tg+=rng.sample([k for k in I if k not in CAT['misc']],nt-len(tg))
        if n==1: tg=['key','camera','mug']
        rest=rng.sample([k for k in I if k not in tg],total-nt); its=tg+rest; rng.shuffle(its); objs=[]
        for it in its:
            for _ in range(60):
                z=rng.choice(ZONES); x,y=rng.randint(*z[:2]),rng.randint(*z[2:])
                if all(abs(x-o[1])+1.5*abs(y-o[2])>(24 if total<14 else 20) for o in objs): break
            else: break
            objs.append((it,x,y,0))
        if len(objs)<total: continue
        objs.sort(key=lambda o:o[2]); objs=[(a,x,y,i) for i,(a,x,y,_) in enumerate(objs)]; v=visible(objs)
        tv=[q for q,o in zip(v,objs) if o[0] in tg]
        if min(tv)>=.5 and min(v)>=.25 and (n<3 or min(tv)<.95): break
    else: raise SystemExit(f'FIND {n} failed')
    out=[{'object_id':f'ITEM-{i+1:02d}','item':o[0],'position':[o[1],o[2]],'layer':o[3],'blockers':[],'valid_destination_ids':[]} for i,o in enumerate(objs)]
    dump(f'levels/FIND-{n:03d}.json',{'level_id':f'FIND-{n:03d}','name':T(*(FN[n-1] if n<=len(FN) else (f'Procura {n}',f'Search {n}'))),'environment':'bedroom','mode':'find','time_of_day':'night' if dark else TIMES[n%3],'flashlight':dark,'destinations':[],'targets':[next(o['object_id'] for o in out if o['item']==t) for t in tg],'objects':out})
print('levels:',len(glob.glob(D+'/levels/*.json')))
