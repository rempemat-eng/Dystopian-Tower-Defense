"""Rebuild the early-stop comparison from the archived paid orders."""
import argparse, csv, gzip, json, re
from collections import Counter
from pathlib import Path

PACK=Path('review/pass/2.0.1')
RAW=PACK/'Alternatives'

def read_const(path,key):
    text=Path(path).read_text().split('const '+key+':=')[1]
    return json.JSONDecoder().raw_decode(re.sub(r',\s*}', '}', text))[0]

BOOK=Path('src/regional/line/book.gd')
NAMES=read_const('src/regional/line/trade.gd','NAMES')
ISSUE=read_const(BOOK,'ISSUE')
SLOTS=read_const(BOOK,'SLOTS')
SITES=read_const(BOOK,'IDS')[:8]
LABEL=read_const(BOOK,'NAMES')[:8]
ROTAS=read_const(Path(__file__).with_name('orders.gd'),'ROTAS')
YARDS=read_const(Path(__file__).with_name('grounds.gd'),'YARDS')
SPACING=read_const(Path(__file__).with_name('grounds.gd'),'SPACING')
OPENERS=['deadwater-1','limekiln-4','salt-s1','coast-7','canal-12','mill-s19','dock-g6','thaw-7']

def dump_csv(name, cols, rows):
    with (RAW/name).open('w', newline='') as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(cols)
        writer.writerows(rows)

def load(path):
    with gzip.open(path,'rt') as f:return [json.loads(line) for line in f]

def metric(r):
    waves=r['waves']
    return (sum(60<=w[1]<=80 for w in waves),
            sum(w[3] for w in waves)*600/sum(w[0] for w in waves))

def places(r):
    c=Counter(m['job'] for m in r['installed'])
    return ', '.join(NAMES[j]+(' ×'+str(v) if v>1 else '') for j,v in c.items())

def order_no(r):
    return int(r['id'].split('-')[1].lstrip('gs'))

def validate(items, plans, suffix=''):
    checked=set()
    for r in items:
        i=SITES.index(r['site'])
        assert r['id'] not in checked
        checked.add(r['id'])
        assert r['phase'] in ['won','lost'] and not r['replay'] and r['sales']==45
        assert len(r['waves'])==r['wave']==len(r['reserve'])
        assert r['water']==r['reserve'][-1] and (r['water']>0)==(r['phase']=='won')
        assert set(r['posts']).issubset(r['kit']) and all(ISSUE[j]<=i for j in r['kit'])
        assert len(r['kit'])==len(set(r['kit']))==min(SLOTS[i],sum(x<=i for x in ISSUE.values()))
        assert r['stars']==sum(r['water']>=n for n in (1,12,18))
        assert all(0<=previous-held<=6 for previous,held in zip([20]+r['reserve'],r['reserve']))
        assert r['spent']==sum(w[5] for w in r['waves'])
        assert sum(m['stage'] for m in r['installed'])==sum(len(w[6]) for w in r['waves'])
        for m in r['installed']:
            assert m['job'] in r['kit'] and m['job'] not in ('repeater','nest')
            assert r['posts'][m['slot']]==m['job'] and m['stage'] in range(1,7)
            if m['stage']>3:assert r['side'][m['slot']]==m['branch']
        spec=plans[r['site']][order_no(r)-1]
        assert r['rota']==(spec[0] if suffix else spec)
    assert checked=={f'{site}-{suffix}{n+1}' for site in plans for n in range(len(plans[site]))}

def purchase(code):
    job,tier=code.split()
    return NAMES[job]+' '+tier.replace('Q','L').replace('E','R')

def export(items):
    def rows():
        for r in items:
            band,quiet=metric(r)
            yield [r['id'],r['phase'],r['stars'],r['water'],len(r['waves']),band,round(quiet,2),r['sales'],r['spent'],r['scrap'],places(r),' '.join(r['kit'])]
    dump_csv('Orders.csv',['Order','Result','Stars','Reserve','Waves','In band','Quiet %','Starter refund','Spent','Scrap left','Paid posts','Crew list in order'],rows())
    def waves():
        for r in items:
            prev=20
            for n,(w,held) in enumerate(zip(r['waves'],r['reserve']),1):
                frames,reach,left,quiet,scrap,spent,orders=w
                yield [r['id'],n,frames,reach,left,prev-held,held,round(quiet/10,1),spent,scrap,' · '.join(purchase(x) for x in orders)]
                prev=held
    dump_csv('Waves.csv',['Order','Wave','Frames at 60 Hz','Reach %','Closest m','Lost','Reserve','Quiet seconds','Spent','Scrap left','Purchases'],waves())
    def posts():
        for r in items:
            for p in r['installed']:
                stage=p['stage']
                tier=['','I','II','III'][stage] if stage<4 else 'LR'[p['branch']]+str(stage-3)
                yield [r['id'],p['slot']+1,NAMES[p['job']],tier,*p['at'],p['first'],p['tick']/10,p['damage'],p['kills'],p['support'],p['braking']]
    dump_csv('Posts.csv',['Order','Post','Job','Tier','X','Z','First wave','Seconds','Damage','Kills','Support score','Braking seconds'],posts())

def verify_offers(items):
    # Compare the actual game cards to first-visit legal lineups. Stop 1
    # retains its familiar teaching order. Its test is a replay exercise.
    plans=read_const(BOOK.with_name('relief_orders.gd'),'PLANS')
    by_id={r['id']:r for r in items}
    chosen=[]
    for i,order in enumerate(OPENERS):
        row=by_id[order]
        assert row['site']==SITES[i] and row['phase']=='won' and row['sales']==45
        assert row['wave']==(18 if i<4 else 22)
        if i:
            assert row['kit']==plans[SITES[i]][0], order
            assert row['installed'][0]['job']==row['kit'][0], order
        else:
            assert set(row['kit'])=={'mortar','winch','repeater'}
        chosen.append(row)
    (RAW/'Pilots.json').write_text(json.dumps(chosen,ensure_ascii=False,indent=2)+'\n')

def main():
    a=argparse.ArgumentParser()
    a.add_argument('--input',type=Path,help='Folder of decompressed EARLY output files, one per stop')
    a.add_argument('--grounds',type=Path,help='Follow-up EARLY logs with revised locations')
    a.add_argument('--spacing',type=Path,help='Replayed Salt and mill position logs')
    args=a.parse_args()
    RAW.mkdir(parents=True,exist_ok=True)
    items=[]
    for filename,folder,plans,suffix in [('Trials',args.input,ROTAS,''),('Grounds',args.grounds,YARDS,'g'),
                                         ('Spacing',args.spacing,SPACING,'s')]:
        store=RAW/(filename+'.jsonl.gz')
        if folder:
            batch=[]
            for site in plans:
                rows=[json.loads(x[6:]) for x in (folder/site).read_text().splitlines() if x.startswith('EARLY ')]
                batch.extend(sorted(rows,key=order_no))
            validate(batch,plans,suffix)
            store.write_bytes(gzip.compress(''.join(json.dumps(r,separators=(',',':'))+'\n' for r in batch).encode(),mtime=0))
        batch=load(store)
        validate(batch,plans,suffix)
        items.extend(batch)
    verify_offers(items)
    export(items)
    for i,site in enumerate(SITES):
        wins=[r for r in items if r['site']==site and r['phase']=='won']
        print(LABEL[i],len(wins),'/',len(ROTAS[site])+len(YARDS.get(site,[]))+len(SPACING.get(site,[])))
        for r in wins:print(r['id'],r['water'],metric(r)[0],round(metric(r)[1],1),r['scrap'],places(r))

if __name__=='__main__':main()
