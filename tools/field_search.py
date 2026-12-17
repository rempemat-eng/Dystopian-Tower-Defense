"""Generate deterministic balanced replay candidates. No reference to a win table."""
import argparse
import json
import random
from pathlib import Path

def sample(plan, seed, rounds):
    crew = sorted(plan["available"])
    base = plan["posts"]
    # Draw from the whole roster, including the short-range and support
    # jobs. Independently change the single-target and area fire slots.
    single = ["repeater", "sight", "nest", "rack"]
    area = ["mortar", "pitch", "nest", "standpipe"]
    rng = random.Random(str(seed) + plan["site"])
    slot = next((i for i,k in enumerate(base) if k not in ["mortar","repeater","flak"]),2)
    for epoch in range(rounds):
        rng.shuffle(crew)
        for turn,job in enumerate(crew):
            for trial in range(200):
                swaps = {"repeater":rng.choice(single), "mortar":rng.choice(area)}
                # Neither post is forced to survive the swap. Trial jobs
                # go into an early paid slot, never a last-wave placeholder.
                if epoch==2:
                    # A separate neighbourhood keeps the original opening.
                    # Change a paid post in the first half, vary a second
                    # refit, then play out the entire remaining shift.
                    swaps = {}
                    eligible = [i for i,k in enumerate(base) if 1<i<=len(base)//2 and k!=job]
                    swaps[str(rng.choice(eligible or [slot]))] = job
                else:
                    swaps[str(slot)] = job
                picked = [swaps.get(str(i),swaps.get(k,k)) for i,k in enumerate(base)]
                desk = set(picked[1:] if picked[0]=="repeater" else picked)
                if len(desk)>plan["capacity"] or len(desk)<3:
                    continue
                if not set(picked[:5]).intersection({"repeater","nest","flak"}):
                    continue
                sides = {str(i):rng.randrange(2) for i in range(len(base))}
                if epoch==2:
                    sides = {s: sides[s] for s in swaps}
                    extra = str(rng.randrange(len(base)))
                    sides[extra] = rng.randrange(2)
                yield {"id": f'{plan["site"]}-{seed}-{epoch}-{turn:02}', "site":plan["site"],
                       "swap":swaps,"side":sides,"replay":True,"probe":job}
                break
            else:
                raise RuntimeError(f'No candidate for {plan["site"]} {job}')

def relief_watch(plan, seed):
    """Cross two replacement strategies with every remaining early hire."""
    rng = random.Random("relief" + str(seed) + plan["site"])
    crew = sorted(set(plan["available"]) - {"repeater", "mortar"})
    base = plan["posts"]
    for epoch, replacement in enumerate(("pitch", "sight"), start=3):
        for turn, job in enumerate(crew):
            swaps = {"repeater": "nest", "mortar": replacement}
            sides = {str(k): int(epoch == 4) for k,t in enumerate(base) if t=="repeater"}
            candidates = list(range(1, len(base)//2 + 1))
            rng.shuffle(candidates)
            for i in candidates:
                if swaps.get(base[i], base[i]) == job:
                    continue
                posts = [job if k == i else swaps.get(t, t) for k,t in enumerate(base)]
                if len(set(posts)) <= plan["capacity"] and len(set(posts)) >= 2:
                    swaps[str(i)] = job
                    sides[str(i)] = rng.randrange(2)
                    break
            else:
                raise ValueError((plan["site"], job, epoch))
            yield {"id": f'{plan["site"]}-{seed}-{epoch}-{turn:02}', "site":plan["site"],
                   "swap":swaps, "side":sides, "replay":True, "probe":job}


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("plans",type=Path)
    p.add_argument("site")
    p.add_argument("--seed",default=171,type=int)
    p.add_argument("--rounds",default=1,type=int)
    p.add_argument("--relief-watch", action="store_true")
    args=p.parse_args()
    for plan in map(json.loads,args.plans.read_text().splitlines()):
        if args.site in ("all",plan["site"]):
            for row in (relief_watch(plan,args.seed) if args.relief_watch else sample(plan,args.seed,args.rounds)):
                print(json.dumps(row,separators=(",",":")))
