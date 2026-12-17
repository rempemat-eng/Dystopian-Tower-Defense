from pathlib import Path
from collections import Counter
import json,csv,sys
from field_search import sample, relief_watch
src=Path('src/regional/line')
jobs=json.JSONDecoder().raw_decode((src/'book.gd').read_text().split('const ISSUE:=')[1])[0]
names=json.JSONDecoder().raw_decode((src/'trade.gd').read_text().split('const NAMES:=')[1])[0]
sites='deadwater limekiln salt coast canal mill dock thaw'.split()
chapters='Deadwater Pass|Limekiln Cut|Salt Exchange|Low Tide Works|Ropewalk|Rag mill|Dry Dock 12|The thaw line'.split('|')
out=Path(sys.argv[1]);out.mkdir(exist_ok=True,parents=True)
# Usage: python3 tools/field_report.py <output folder> plans.jsonl RUN [RUN...]
plans=[json.loads(s) for s in Path(sys.argv[2]).read_text().splitlines()]
pool=[r for k in sys.argv[3:] for r in map(json.loads,open(k))]
expected={x["id"]:x for plan in plans for x in [*sample(plan,171,3), *relief_watch(plan,171)]}
assert len(expected)==len(pool)==728
assert len(set(r["id"] for r in pool))==len(pool)
for row in pool:
 assert row["candidate"]==expected[row["id"]]
 if row["phase"]=="invalid":
  assert row["error"].startswith("No legal ground"),row
  continue
 assert row["phase"] in ("won","lost"),row["id"]
 assert row["sales"]==int(row["posts"][0]!="repeater")*45
 assert len(set(row["kit"]))<=next(plan["capacity"] for plan in plans if plan["site"]==row["site"])
 for post in row["installed"]:
  assert post["job"]==row["posts"][post["slot"]]
  assert post["slot"]==0 or post["job"] in row["kit"]
 if int(row["id"].split("-")[2])>=3:
  assert set(row["jobs"]).isdisjoint({"repeater","mortar"})
def early_score(x,j):
 return sum(t["damage"]+t["support"] for t in x["installed"] if t["job"]==j and t["first"]<=x["wave"]*2//3)
def replay(x):
 return any(jobs[j]>sites.index(x["site"]) for j in x["kit"])
pool.sort(key=lambda x:(sites.index(x['site']),x['id']))
complete=[x for x in pool if x['phase'] in ('won','lost')]
won=[x for x in pool if x['phase']=='won']
def credit(x,j):
 h=x['jobs'].get(j,{});return h.get('damage',0)+h.get('support',0)
def used(x,j):
 return early_score(x,j)>=1000
def card(x):
 return f"{x['id']} ({x['water']} left)"
def fraction(hit,total):
 return f"{hit}/{total} · {100*hit/max(1,total):.0f}%"
def summary():
 report=['# What the replay search found','',
 'The search changed actual crew orders, then played them to defeat or the final machine at 1×. No training, spells, extra scrap or enemy adjustments. Each trial uses a returning player’s unlocked roster, the usual limit on slots and the same site checks as the player. Selling the opening Ratchet pays its actual refund. A crew in the loadout without a paid or issued post earns no credit.','',
 f'**{len(won)} wins in {len(complete)} finished shifts.** We retained all {len(pool)} attempts in the raw records, including {len(pool)-len(complete)} refused by the placement survey. The first two passes nominated each job for an early paid slot on every stop, alongside sampled alternatives for the fast gun, blast slot and refit sides. The third pass varies a paid post and a refit around the original defence. These three passes require a Ratchet, Cloudburst or Gun nest among the first five slots. The last two passes sell the supplied gun and exclude both Ratchet and Stovepipe, trying Gun nest with Pitch pot or Long sight and rotating the other early hire. A probe can replace part of that pairing or may be unaffordable before defeat. The order search uses seed 171. Positions, tool timing and the buying clock come from the pilots. That choice limits the search to tactics compatible with these positions.','',
 '[Candidate orders](search/Orders.jsonl) · [All results, including losses](search/Outcomes.jsonl) · [Every credited win](search/Wins.csv) · [Generator](../../../tools/field_search.py) · [Game driver](../../../test/frontier/line/search.gd)','',
 '## Results by stop','','| Stop | Broad search wins | Neighbouring builds won | Neither allowed | Wins without Ratchet | Wins without Stovepipe | Best remaining |','|---|---:|---:|---:|---:|---:|---:|']
 for i,site in enumerate(sites):
  group=[x for x in complete if x['site']==site];wins=[x for x in group if x['phase']=='won']
  local=lambda x:min(2,max(0,int(x['id'].split('-')[2])-1))
  frac=lambda n:f"{sum(1 for x in wins if local(x)==n)}/{sum(1 for x in group if local(x)==n)}"
  report+=[f"| {chapters[i]} | {frac(0)} | {frac(1)} | {frac(2)} | {sum('repeater' not in x['jobs'] for x in wins)} | {sum('mortar' not in x['jobs'] for x in wins)} | {max([x['water'] for x in group]+[0])} |"]
 report+=['','## Starter dependence','','The free Ratchet counts when retained. The paid column counts only an extra Ratchet. The last two passes deliberately test a gap, so the first three are shown on their own. Every percentage below uses winning orders in that row.','','| Search | Wins / attempts | Ratchet | Paid Ratchet | Stovepipe | Neither fielded |','|---|---:|---:|---:|---:|---:|']
 for label,passes in [('Broad',{0,1}),('Nearby',{2}),('First three',{0,1,2}),('Both excluded',{3,4}),('All',{0,1,2,3,4})]:
  trials=[x for x in complete if int(x['id'].split('-')[2]) in passes]
  successes=[x for x in trials if x['phase']=='won']
  ratio=lambda fn:fraction(sum(fn(x) for x in successes),len(successes))
  report.append('| '+label+' | '+str(len(successes))+'/'+str(len(trials))+' | '+' | '.join(ratio(fn) for fn in [lambda x:'repeater' in x['jobs'],lambda x:any(t['job']=='repeater' and t['slot']>0 for t in x['installed']),lambda x:'mortar' in x['jobs'],lambda x:set(x['jobs']).isdisjoint({'repeater','mortar'})])+' |')
 report+=['','## Away from the issuing stop','',
 'A credit requires at least 1,000 combined points from posts already installed by the end of the middle third. Support uses the best-post formula for braking, marks, assisted damage, rescues and salvage. This excludes late passengers. The two examples must be on different roads outside the home stop. A star marks an order whose kit includes at least one crew unlocked later. Every run uses a profile that has already cleared all eight stops. Crews introduced near the end cannot have two later campaign stops. Inclusion measures this search alone.','',
 '| Crew | Fielded in wins | Credited wins | Other roads | Later roads | Example orders |','|---|---:|---:|---:|---:|---|']
 ok=0
 for j,k in jobs.items():
  credited=[x for x in won if used(x,j)]
  candidates=[x for x in credited if sites[k]!=x['site']]
  diff=sorted(set(x['site'] for x in candidates),key=lambda s:(sites.index(s)<k,-max(credit(x,j) for x in candidates if x['site']==s)))
  witnesses=[max([x for x in candidates if x['site']==s],key=lambda x:early_score(x,j)) for s in diff[:2]]
  examples=' · '.join(card(x)+(' ★' if replay(x) else '') for x in witnesses) or 'None'
  report.append(f"| {names[j]} | {fraction(sum(j in x['jobs'] for x in won),len(won))} | {len(credited)} | {len(diff)} | {sum(sites.index(s)>k for s in diff)} | {examples} |")
  if len(diff)>1:ok+=1
  else:print('MISS',j,diff)
 report+=['',f'**{ok} of {len(jobs)} jobs** cleared the two-road test. Filtering out the original post from a win says less than rerunning that defence with the slot empty. [Roster](Roster.md) reports the separate paid-absence checks.','']
 assert ok==len(jobs)
 base=[x for x in won if int(x["id"].split("-")[2])<3]
 for j,k in jobs.items():
  strict={x['site'] for x in base if sites[k]!=x['site'] and sum(t['damage']+t['support']-250*t['marks'] for t in x['installed'] if t['job']==j and t['first']<=x['wave']*2//3 and t['slot']>0)>=1000}
  assert len(strict)>=2,(j,strict)
 report+=["## Where the evidence is weakest","","All 19 jobs still meet the away test in the first 456 attempts alone, even after excluding the starter slot and the 250 points awarded per mark. The later-roads column counts only stops after issue. Checkweigher, Mooring post, Gritter and Condenser need return visits to show two different roads. Calling those first visits would overstate the result.","","Salt and Low Tide are sensitive to the opening. The two first-visit alternatives can drop one starter apiece. No dedicated replacement attempt won there with both gone. By contrast, a Ratchet-only order still clears all eight roads but earns three stars on just two. This remains a reliable fallback. The sampled percentages describe the search space, including the two deliberately restricted passes. They do not estimate human pick rates.",""]
 report+=['## Reproduce' ,'','Use Godot 4.7.2 and the [workflow](../../../.github/workflows/find-orders.yml). Generate the plans once, then play the baseline and replacement searches separately. The result rows include the input candidate for every trial. The report validates all 728 IDs against the seed, each initial sale, the desk limit and the crew attached to each paid slot. The shots field resets each wave. The contribution test uses cumulative damage and support.','','```sh','godot --headless -s test/frontier/line/search.gd -- plans plans.jsonl','python3 tools/field_report.py /tmp/search plans.jsonl review/pass/1.7.1/search/Outcomes.jsonl','```','']
 print(len(pool),len(complete),len(won),ok)
 return '\n'.join(report)
(out/'Search.md').write_text(summary())
d=out/'search';d.mkdir(exist_ok=True)
for f,rows in [('Orders',[x['candidate'] for x in pool]),('Outcomes',pool)]:
 (d/(f+'.jsonl')).write_text(''.join(json.dumps(r,separators=(',',':'))+'\n' for r in rows))
with (d/'Wins.csv').open('w') as f:
 w=csv.writer(f,lineterminator='\n');w.writerow(['order','stop','reserve','crew','debut','paid or issued by','damage','support credit','away','requires replay'])
 for x in won:
  i=sites.index(x['site'])
  for j,d in x['jobs'].items():
   if used(x,j):w.writerow([x['id'],chapters[i],x['water'],names[j],chapters[jobs[j]],d['first'],d['damage'],d['support'],jobs[j]!=i,replay(x)])
