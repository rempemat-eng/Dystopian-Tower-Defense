"""Rebuild Crew checks from live profile orders and full trial receipts."""
import argparse
import csv
import gzip
import json
from pathlib import Path

BASE=Path('review/pass/2.0.0')
DATA=BASE/'Crews'
ORDER=('good','a','b','weak')
SUB=('repeater','pitch','flak','mortar')
def const(key,file='book'):
    text=Path('src/regional/line/'+file+'.gd').read_text()
    return json.JSONDecoder().raw_decode(text.split('const '+key+':=')[1])[0]

SITES=const('IDS')
TITLES=const('NAMES')
ISSUE=const('ISSUE')
LABEL=const('NAMES','trade')
NUM=lambda site:SITES.index(site)+1

def raw(filename):
    with gzip.open(filename,'rt') as f:return [json.loads(line) for line in f]

def csv_out(name,cols,rows):
    with (DATA/name).open('w',newline='') as f:
        sink=csv.writer(f,lineterminator="\n")
        sink.writerow(cols)
        sink.writerows(rows)

def shifts():
    orders={}
    for path in (BASE/'Pressure/Shifts.jsonl.gz',BASE/'LastEight.jsonl.gz'):
        for row in raw(path):
            player=row.get('player',row.get('order'))
            if row.get('speed',1)!=1 or player not in ORDER:continue
            site=row['site']
            stages=row['work']['stages']
            ctr={key:sum(v[0]==key for v in stages.values()) for key in ISSUE}
            assert sum(ctr.values())==len(stages)
            assert all(ISSUE[v[0]]<NUM(site) for v in stages.values())
            key=site,player
            assert key not in orders and (player=='weak' or row['phase']=='won')
            expenses={k:0 for k in ISSUE}
            if row.get('starter_paid'):
                expenses[row['opener']]+=row['starter_paid']
            for wave in row['pressure']:
                for _,post,_,_,cost in wave["receipts"]:
                    expenses[stages[str(post)][0]]+=cost
            assert row['spent']==sum(expenses.values())
            orders[key]=dict(posts=ctr,stage=stages,water=row['rows'][-1][0],stars=row['stars'],costs=expenses)
    assert len(orders)==64
    return orders

def previous(root):
    def table(rows):
        return {(r['site'],r['job'],r['policy']):r for r in rows}
    return [('1.7.1',table(map(json.loads,(root/'1.7.1/spam/Ledger.jsonl').read_text().splitlines())))] + [
        (name,table(json.loads((root/name/'Solo.json').read_text()))) for name in ('1.9.0','1.10.0')]

def code(row):
    return ('+'+str(row['water'])) if row['water'] else 'W'+str(row['wave'])

def line(site):
    return f'{NUM(site):02} · {TITLES[NUM(site)-1]}'

def table(headers):
    return ['| '+' | '.join(headers)+' |','|---|'+'---:|'*(len(headers)-1)]

def emit(values):
    return '| '+' | '.join(map(str,values))+' |'

def check(rows):
    assert len(set(r['job'] for r in rows))==22
    for r in rows:
        assert r['opening']+r.get('sales',0)+r['income']==r['scrap']+r['spent']
        assert r['phase'] in ('won','lost') and r['water']==r['reserve'][-1] and r['wave']==len(r['reserve'])
        assert r['stars']==sum(r['water']>=threshold for threshold in [1,12,18])
        assert r['installed'] and all(p['job']==r['job'] for p in r['installed'])
        assert r['job'] in r['kit'] and r['job'] in ISSUE and r['policy'] in ('Q','E','mix')
    exact={(r['site'],r['job'],r['policy']):r for r in rows}
    expected={(site,key,policy) for policy in ('Q','E') for s,site in enumerate(SITES) for key,first in ISSUE.items() if s<8 or first<=s}
    expected.update((site,'repeater','mix') for site in SITES[:8])
    assert set(exact)==expected and len(rows)==len(exact), (list(expected-set(exact))[:10],len(rows))
    return exact

def generate(archive):
    book=shifts()
    solo=check(raw(DATA/'Solo.jsonl.gz'))
    swaps=raw(DATA/'Replace.jsonl.gz')
    trial={(r['site'],r['policy'],r['job']):r for r in swaps}
    assert len(trial)==len(swaps)
    for r in swaps:
        assert 'nest' not in r['kit'] and all(t[0]!='nest' for t in r['installed'])
        assert r['opening']+r['income']==r['unspent'][-1]+r['spent']
        assert r['phase'] in ('won','lost') and r['water']==r['reserve'][-1]
        assert 0<=r['replaced']<=len(r['slots'])
    winning={k:r for k,r in book.items() if k[1]!='weak'}
    tests=[k for k,r in winning.items() if NUM(k[0])>=9 and r['posts']['nest']]
    assert set(trial)=={(s,t,k) for s,t in tests for k in SUB}
    original=[r for (site,k,policy),r in solo.items() if policy!='mix' and NUM(site)>ISSUE[k]]
    wins=[r for r in original if r['water']]
    picked=lambda item,k:item['posts'][k]>0
    labels=['GOOD','A','B','WEAK']
    csv_out('Picks.csv',['Stop','Player','Reserve','Stars']+[LABEL[k] for k in ISSUE],
            [[line(s),t.upper(),book[s,t]['water'],book[s,t]['stars']]+list(book[s,t]['posts'].values()) for s in SITES for t in ORDER])
    csv_out('Solo.csv',['Stop','Crew','Fork','Availability','Result','Wave','Reserve','Stars','Posts','Spent','Closing scrap'],
            [[line(s),LABEL[k],p,'First visit' if NUM(s)>ISSUE[k] else 'Replay',r['phase'],r['wave'],r['water'],r['stars'],len(r['installed']),r['spent'],r['scrap']]
              for (s,k,p),r in sorted(solo.items(),key=lambda a:(NUM(a[0][0]),list(ISSUE).index(a[0][1]),a[0][2]))])
    csv_out('Replace.csv',['Stop','Order','Substitute','Slots','Reached','Original','Result','Wave','Reserve','Stars','Posts','Spent','Closing scrap'],
            [[line(s),t.upper(),LABEL[k],len(r['slots']),r['replaced'],book[s,t]['water'],r['phase'],r['wave'],r['water'],r['stars'],len(r['installed']),r['spent'],r['unspent'][-1]]
             for (s,t,k),r in sorted(trial.items(),key=lambda a:(NUM(a[0][0]),ORDER.index(a[0][1]),SUB.index(a[0][2])))])
    alt={q:[k for k in SUB if trial[q+(k,)]['water']] for q in tests}
    changed=sum(bool(v) for v in alt.values())
    remaining=[f'{NUM(s):02} {t.upper()}' for (s,t),v in alt.items() if not v]
    count=lambda k:sum(picked(r,k) for r in winning.values())
    percentage=lambda a,b:f'{a}/{b} ({a/b:.0%})'
    opening=sum(r['stage'].get('1',[''])[0]=='repeater' for r in winning.values())
    total_posts=sum(len(r['stage']) for r in winning.values())
    paid=sum(sum(r['costs'].values()) for r in winning.values())
    late=[r for (s,t),r in winning.items() if NUM(s)>=9]
    nest_posts=sum(r['posts']['nest'] for r in late)
    nest_spend=sum(r['costs']['nest'] for r in late)
    nonfirst=sum(any(post!='1' and v[0]=='repeater' for post,v in r['stage'].items()) for r in winning.values())
    unfilled=sum(r['replaced']<winning[r['site'],r['policy']]['posts']['nest'] for r in swaps)
    equal=lambda key:sum(trial[q+(key,)]['water']>=winning[q]['water'] for q in tests)
    no_fast=sorted({f'{NUM(r["site"]):02} {r["policy"].upper()}' for r in swaps if r['water'] and all(t[0] not in ('repeater','nest') for t in r['installed'])})
    replay_wins=[r for r in solo.values() if r['water'] and NUM(r['site'])<=ISSUE[r['job']]]
    output=['# Crew choices across all 16 stops','',
        '[Installed posts](Crews/Picks.csv) · [Single crews](Crews/Solo.csv) · [Gun nest substitutions](Crews/Replace.csv) · [Solo receipts](Crews/Solo.jsonl.gz) · [Substitution receipts](Crews/Replace.jsonl.gz)','',
        f'**Gun nest appeared in {len(tests)} of 24 late wins.** At least one substitute won in {changed} of those {len(tests)} orders on the same sites. '+('All tested substitutes failed on '+', '.join(remaining)+'.' if remaining else 'No late order depended on it for victory.'),'',
        f'**Single crews won {len(wins)} of {len(original)} first-visit orders.** '+', '.join(f"{LABEL[r['job']]} {r['policy']} at {TITLES[NUM(r['site'])-1]} ended on {r['water']}" for r in sorted(wins,key=lambda r:NUM(r['site'])))+'.','',
        f'Ratchet and Stovepipe remain the most common choices, appearing in {count("repeater")}/48 and {count("mortar")}/48 winning plans. {opening} plans retained an opening Ratchet, including the standard starter on the first eight. {nonfirst} used one beyond the opening slot. The sample reflects scripted purchase priorities. Human play could give a different result.','',
        '## Use in the winning scripts','',
        'Counts use posts installed at the end of each run. Unused roster slots and an opening post sold before traffic do not count. Each style contributes one order per stop from the crew’s unlock onward. The pick rate combines GOOD, A and B. WEAK is shown separately. Scrap counts actual purchases and refits in the winning orders. First-issue Ratchets are free on the first eight stops. The last column counts each stop only once.','']
    output+=table(['Crew','Debut']+labels+['All four','Winning plans',f'Posts of {total_posts}','Scrap share','Winning stops'])
    for k,first in ISSUE.items():
        counts=[sum(picked(book[s,t],k) for s in SITES) for t in ORDER]
        held=sum(r['posts'][k] for r in winning.values())
        distinct=sum(any(picked(book[s,t],k) for t in ORDER[:3]) for s in SITES)
        share=sum(r['costs'][k] for r in winning.values())/paid
        output.append(emit([LABEL[k],f'{first+1:02}']+counts+[percentage(sum(counts),4*(16-first)),percentage(count(k),3*(16-first)),held,f'{share:.1%}',distinct]))
    output+=['','## Gun nest check','',
        f'On stops 09–16 the winning references held {nest_posts} Gun nests out of {sum(len(r["stage"]) for r in late)} posts. Gun nests and their refits cost {nest_spend:,} scrap, {nest_spend/sum(sum(r["costs"].values()) for r in late):.1%} of late spending. Most plans include one or two nests alongside specialised crews.','',
        'Each row keeps the original six-slot limit, site plan, upgrade branches, salvage decisions and purchase priorities. Every nest slot, including an opening one, changes to the named replacement. The buyer pays actual prices and waits when short. Pitch pot costs one scrap less than Gun nest. No spell, Training, repair or retry. The table shows reserve at victory, or the wave lost.','',
        f'{len(swaps)} paid trials. In {unfilled}, the buyer fielded fewer replacements than actual nests in the reference. A cheaper replacement can bring forward later purchases, so the outcome measures the whole order. The bottom row counts runs that matched or improved on the original reserve. Test all four replacements with [the substitution script](../../../test/season/solo/substitute.gd).','']
    output+=table(['Stop','Order','Original']+[LABEL[k] for k in SUB])
    for s,t in sorted(tests,key=lambda q:(NUM(q[0]),ORDER.index(q[1]))):
        output.append(emit([line(s),t.upper(),winning[s,t]['water']]+[code(trial[s,t,k]) for k in SUB]))
    output.append(emit(['Wins','',len(tests)]+[sum(k in v for v in alt.values()) for k in SUB]))
    output.append(emit(['Matched or better','',len(tests)]+[equal(k) for k in SUB]))
    output+=['',f'Ratchet matched or improved on Gun nest in {equal("repeater")} of these {len(tests)} orders. It therefore remains a plausible substitute at many late sites. '+('Orders '+', '.join(no_fast)+' also won at least once with neither Gun nest nor Ratchet.' if no_fast else 'Every successful substitution still fielded a Ratchet.')]
    output+=['','## One crew from first wave to finish','',
        'Each pair reads Q / E, the left and right branches. +14 means a win with 14 reserve left. W14 means defeat during wave 14. A dash means the crew was locked. Each order fully develops one post before moving to the next. Different sites or refit timing could change these results.','',
        f'{len(solo)} controls ran to completion. {sum(r["water"]>0 for r in solo.values())} won. '+', '.join(f"{LABEL[r['job']]} {r['policy']} on {TITLES[NUM(r['site'])-1]} (+{r['water']})" for r in replay_wins)+' also cleared on replay with later unlocks.','',
        'Stops 01–08 use a cleared profile with no training. The first-visit columns retain only already-issued jobs. All other runs, including replay-only hires on those eight stops and eight mixed-branch Ratchet checks, are in the CSV. The opening Ratchet is sold at its normal refund unless the order keeps Ratchet. Stops 09–16 use fresh first-visit books with no prebuilt starter. The buyer pays normal costs, uses legal sites and plays every wave to victory or defeat.','']
    for start in [0,8]:
        output+=table(['Crew']+[f'{i+1:02}' for i in range(start,start+8)])
        for k,first in ISSUE.items():
            if first>=start+8:continue
            cells=[' / '.join(code(solo[SITES[i],k,t]) for t in ('Q','E')) if first<=i else '—' for i in range(start,start+8)]
            output.append(emit([LABEL[k]]+cells))
        output+=['']
    denied=[k for k in ISSUE if not any(winning[s,t]['posts'][k] for s in SITES[ISSUE[k]+1:] for t in ORDER[:3])]
    output+=['## Risks to watch','', 'The winning references use '+', '.join(LABEL[k] for k in denied[:-1])+' and '+LABEL[denied[-1]]+' only on their debut stop. The [earlier replay search](../1.7.1/Search.md) found broader uses for the first three. Wrecking ball and Quay runner still need that evidence on unfamiliar roads. A low pick rate in fixed orders alone does not justify retiring a crew.','',
        '## Compared with the earlier surveys','']
    for label,prior in previous(archive):
        diff=[k for k,r in prior.items() if code(r)!=code(solo[k])]
        output += [f'- {label} · {len(prior)} matched controls, {len(diff)} changed outcomes.'+(' '+', '.join(f'{NUM(s):02} {LABEL[k]} {p} {code(prior[s,k,p])} to {code(solo[s,k,p])}' for s,k,p in diff)+'.' if diff else '')]
    output+=['','Sources for this build include [pressure on stops 01–08](Pressure.md), [09–16](Return.md) and the following checks.','']
    for run,meta in json.loads((DATA/'Checks.json').read_text()).items():
        output+= [f'- [{meta["tests"]} runs at {meta["sha"][:8]}](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/{run})']
    (BASE/'Roster.md').write_text('\n'.join(output)+'\n')

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--archive',type=Path,default=BASE.parent)
    generate(parser.parse_args().archive)
