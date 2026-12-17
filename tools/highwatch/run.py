"""Native uncapped High diagnosis. Execute at an imported Godot checkout."""
import argparse, csv, json, os, pathlib as p, platform, re, shutil, subprocess as sp, sys, tempfile
HERE=p.Path(__file__).resolve().parent
LIVE="deadwater limekiln salt coast canal mill dock thaw".split()
FIELD="siphon draw registry ferry".split()

def cmd(*argv):
    try:return sp.check_output(argv,text=True,stderr=sp.DEVNULL,timeout=20).strip()
    except (OSError,sp.SubprocessError):return ""

def hardware():
    mac=sys.platform=="darwin"
    metal=cmd("system_profiler","SPDisplaysDataType") if mac else ""
    return dict(release=platform.platform(),virtual_display=bool(re.search(r"virtual display|airplay|dummy|sidecar|mirror: on",metal,re.I)),apple_gpu=bool(re.search("Apple M[0-9]",metal)),
                metal=bool(re.search("Metal.*(Supported|Metal [0-9]|Family)",metal,re.I)),
                virtual=cmd("sysctl","-n","kern.hv_vmm_present") if mac else "",
                machine=cmd("sysctl","-n","hw.model") if mac else "",
                hosted=bool(os.environ.get("CI") or os.environ.get("GITHUB_ACTIONS") or os.environ.get("SSH_CONNECTION")),
                revision=cmd("git","rev-parse","HEAD"))

def eligibility(h,r,osproof,mode):
    notes=[]
    gpu=h["gpu"].lower()
    if h["arch"] not in ["arm64","arm64e"] or h["platform"]!="macOS" or not osproof["apple_gpu"] or not osproof["metal"]:
        notes.append("Requires Apple Silicon with hardware graphics and Metal support")
    mac_device=bool(re.fullmatch(r"(Mac|MacBook(Pro|Air)?|Macmini|iMac(Pro)?|MacPro)\d+,\d+",osproof["machine"]))
    if osproof["hosted"] or osproof["virtual_display"] or osproof["virtual"] not in ("0","") or not mac_device:
        notes.append("Hosted, virtual, remote or physical host unverified")
    if re.search(r"llvmpipe|swiftshader|virtual|software|softpipe|vmware|virgl|parallels",gpu) or not re.search(r"apple m[0-9]",gpu):
        notes.append("Unverified GPU or software renderer")
    if not h["release"]:notes.append("Editor or debug engine")
    if h["world"]!=[3456,2168] or h["window"]!=h["world"]:notes.append("Not at reference resolution")
    if mode!="full":notes.append("Short diagnostic only")
    if osproof.get("preinstalled_study"):notes.append("Original controls require a clean campaign tree")
    if h["vsync"] or h["cap"] or not r["valid"] or r["drawn"]<r["frames"]-1:notes.append("Invalid or throttled draw loop")
    if abs(r["simulation_s"]-{"full":60,"probe":8,"smoke":2,"maxed":8}[mode])>.25:notes.append("Incomplete or stalled sample")
    return notes

def mount_study(root,d):
    # Copy source only. Never patch a symlink to the campaign checkout.
    grey=root/"test/season/grey"
    diff=root/"test/season/siege.diff"
    if not grey.is_dir() or not diff.is_file():
        raise RuntimeError("No detached survey tree and siege patch")
    if any((root/"src/regional"/site).exists() for site in FIELD):
        raise RuntimeError("--mount needs a clean campaign checkout")
    shutil.copytree(root/"src",d/"src")
    shutil.copytree(grey,d/"src/regional",dirs_exist_ok=True)
    env={**os.environ,"GIT_CEILING_DIRECTORIES":str(d.parent)}
    patch=sp.run(["git","apply","--unidiff-zero",str(diff)],cwd=d,env=env,capture_output=True,text=True,timeout=30)
    if patch.returncode:raise RuntimeError("Detached siege patch failed: "+patch.stderr[:160])

def run(root,site,recording,out,machine,config,prior=None):
    target=out/(site+"-"+str(recording))
    missing=[x for x in ["art","src","test",".godot","project.godot","main.tscn"] if not (root/x).exists()]
    if missing:raise RuntimeError("Project incomplete. Import first. Missing "+str(missing))
    with tempfile.TemporaryDirectory(prefix="watch-",dir=out) as sandbox:
        d=p.Path(sandbox)
        for item in ["art","test",".godot","project.godot","main.tscn"]:(d/item).symlink_to(root/item)
        if site in FIELD and config.mount:mount_study(root,d)
        else:(d/"src").symlink_to(root/"src")
        if site in FIELD:
            for name in ["test/season/gate.gd","test/season/yard.gd","src/regional/"+site+"/play.gd","src/regional/"+site+"/scenery.gd"]:
                if not (d/name).is_file():raise RuntimeError("Visual controller missing: "+name)
        (d/"sampler.gd").write_text((HERE/"probe.gd").read_text())
        (d/"override.cfg").write_text(f"""[application]
run/max_fps=0
[display]
window/size/mode=0
window/size/borderless=true
window/size/initial_position_type=2
window/size/initial_screen={config.screen}
window/size/viewport_width={config.width}
window/size/viewport_height={config.height}
window/size/window_width_override={config.width}
window/size/window_height_override={config.height}
window/vsync/vsync_mode=0
""")
        invoke=[config.godot,"--path",str(d),"--windowed","--resolution",f"{config.width}x{config.height}",
                "--screen",str(config.screen),"--disable-vsync","--max-fps","0"]
        if config.mode!="full":invoke+=["--audio-driver","Dummy"]
        if config.template:
            # A release template lacks --script. Use an isolated main-loop driver.
            shutil.copy2(config.godot,d/"godot")
            invoke=[str(d/"godot")]+invoke[3:]
            (d/".godot").unlink()
            (d/".godot").mkdir()
            (d/".godot"/"imported").symlink_to(root/".godot"/"imported")
            (d/".godot"/"global_script_class_cache.cfg").write_text('list=[{\n"base": &"SceneTree",\n"class": &"HWDuty",\n"icon": "",\n"is_abstract": false,\n"is_tool": false,\n"language": &"GDScript",\n"path": "res://duty.gd"\n}]\n')
            (d/"duty.gd").write_text('class_name HWDuty\nextends "res://sampler.gd"\n')
            (d/"blank.tscn").write_text('[gd_scene format=3]\n[node name="Blank" type="Node"]\n')
            (d/"project.godot").unlink()
            (d/"project.godot").write_text((root/"project.godot").read_text().replace('run/main_scene="res://main.tscn"', 'run/main_loop_type="HWDuty"\nrun/main_scene="res://blank.tscn"'))
        else:invoke+=["-s","sampler.gd"]
        if prior:
            (d/"replay.json").write_text(json.dumps({"site":site,"dispatch":prior["dispatch"]}))
        invoke+=["--",site,config.mode,str(config.width),str(config.height),"maxed" if prior else "good"]
        print("RUN",site,recording,flush=True)
        with target.with_suffix(".log").open("w") as log:
            code=sp.run(invoke,cwd=d,stdout=log,stderr=sp.STDOUT,timeout=900,check=False).returncode
        log=target.with_suffix(".log").read_text(errors="replace")
        events={event["event"]:event["data"] for event in (json.loads(x[5:]) for x in log.splitlines() if x.startswith("HIGH "))}
        if code or "watch" not in events or "SCRIPT ERROR:" in log or re.search(r'^ERROR: (?!.*resources still in use at exit)',log,re.M):
            raise RuntimeError(str(events.get("blocked","Run failed or no row, see "+target.name+".log")))
        r,h=events["watch"],events["host"]
        events["limits"]=eligibility(h,r,machine,config.mode)
        events["site"]=site
        events["loadout"]="maxed" if prior else "good"
        events["run"]=recording
        events["machine"]=machine
        target.with_suffix(".json").write_text(json.dumps(events,indent=2)+"\n")
        print("DIAGNOSTIC",site,recording,h["gpu"],h["world"],f"{r['fps']:.2f} FPS",f"{r['low']:.2f} 1% low",f"{r['worst']:.2f} ms worst",flush=True)
        return events

def review_pair(good,maximum):
    # Encoded numbers stay compact enough to inspect in GitHub check annotations.
    # An uncapped setting on a hosted display cannot certify physical performance.
    g,m=good["kits"],maximum["kits"]
    rows=[]
    for x in (good,maximum):
        h,r,k=x["host"],x["watch"],x["kits"]
        d={key:round(r[key],3) for key in ("wave","point","fps","low","p99","worst","average","slow_ms",
                       "update_ms","frames","drawn","traffic","peak","seconds","simulation_s","over_16","streak_33",
                       "worst_at","cost_at_worst","peak_update")}
        d.update({key:h[key] for key in ("renderer","driver","gpu","world","pitch","zoom","preset","shadows","vsync","cap")})
        d.update({key:r["render"][key] for key in ("primitives","calls","objects","video","atlas")})
        d.update(site=x["site"],fit=x["loadout"],posts=len(k["posts"]),initial=k["initial_traffic"],
                 purchases=k["purchases"],grant=k["test_scrap"],valid=r["valid"],settings=r["settings_ok"],stable=r["stable"],finish_posts=r["posts"],
                 q=sum(t[2:]==[6,0] for t in k["final"]),e=sum(t[2:]==[6,1] for t in k["final"]))
        rows.append(d)
        print(("::notice::" if os.environ.get("GITHUB_ACTIONS") else "")+"STRESS "+json.dumps(d,separators=(",",":")),flush=True)
    if any(g[k]!=m[k] for k in ("posts","reserve","wallet","initial_traffic")):
        raise RuntimeError("Staging diverged before the test")
    if any(good["dispatch"][key]!=maximum["dispatch"][key] for key in ("wave","start","x","z")):
        raise RuntimeError("View or interval changed")
    if any(x["preset"]!=2 or x["vsync"] or x["cap"] or not x["settings"] for x in rows):
        raise RuntimeError("High Play settings did not hold")
    if any(t[2]!=6 or t[3]!=max(0,prior[3]) for t,prior in zip(m["final"],g["posts"])):
        raise RuntimeError("One or more fittings were not fully installed")
    if not all(x["valid"] for x in rows):
        raise RuntimeError("Sample incomplete. See draw count, traffic time or end roster.")

def main():
    cli=argparse.ArgumentParser()
    cli.add_argument("sites",help="controls, all, or comma-separated IDs")
    cli.add_argument("out",type=p.Path)
    cli.add_argument("--mode",choices=["smoke","probe","maxed","full"],default="probe")
    cli.add_argument("--width",type=int,default=1920);cli.add_argument("--height",type=int,default=1080)
    cli.add_argument("--screen",type=int,default=int(os.getenv("SCREEN","0")))
    cli.add_argument("--template",action="store_true")
    cli.add_argument("--mount",action="store_true",help="Apply study files only inside private non-campaign probes")
    cli.add_argument("--godot",default=os.getenv("GODOT","godot"))
    args=cli.parse_args()
    args.godot=str(p.Path(shutil.which(args.godot) or args.godot).resolve())
    sites=LIVE if args.sites=="controls" else (LIVE+FIELD if args.sites=="all" else args.sites.split(","))
    if not sites or set(sites)-set(LIVE+FIELD):cli.error("Unknown stop")
    out=args.out.resolve()
    out.mkdir(parents=True,exist_ok=True)
    machine=hardware()
    machine["mounted_for_study"]=args.mount
    if any((p.Path.cwd()/"src/regional"/site).exists() for site in FIELD):
        machine["preinstalled_study"]=True
    trials=[]
    blocked=[]
    for item in sites:
        try:
            if args.mode=="maxed":
                reference=run(p.Path.cwd(),item,1,out,machine,args)
                trials.append(reference)
                maximum=run(p.Path.cwd(),item,2,out,machine,args,reference)
                trials.append(maximum)
                review_pair(reference,maximum)
            else:
                for lap in range(2 if args.mode=="full" else 1):
                    trials.append(run(p.Path.cwd(),item,lap+1,out,machine,args))
        except (OSError,RuntimeError,sp.SubprocessError,KeyError,ValueError) as err:
            print("BLOCKED",item,err,flush=True)
            if os.environ.get("GITHUB_ACTIONS"):
                print("::error::"+item+" "+str(err).splitlines()[0][:360])
                for path in out.glob(item+"-*.log"):
                    lines=path.read_text(errors="replace").splitlines()
                    start=next((i for i,line in enumerate(lines) if "ERROR" in line),max(0,len(lines)-5))
                    for line in lines[start:start+5]:
                        print("::notice::"+item+" "+line[:520])
            blocked.append([item,str(err)])
    def invalid(x):return x["limits"] or x["watch"]["fps"]<60
    identities={tuple(x["host"][k] for k in ["renderer","driver","gpu","cpu","godot","game"]) for x in trials}
    if any(x["site"] in FIELD for x in trials) and not args.mount:
        for x in trials:x["limits"].append("Detached controllers already installed so control integrity is unverified")
    if len(identities)>1:
        for x in trials:x["limits"].append("Different device or engine between launches")
    repeats={}
    for site in sites:
        results=[x for x in trials if x["site"]==site]
        if len(results)!=2 or args.mode=="maxed":continue
        first,second=[x["watch"] for x in results]
        if (first["wave"],first["point"])!=(second["wave"],second["point"]):
            for x in results:x["limits"].append("Different wave or start between launches")
        hitches=[v for v in first["hitch_ms"] if any(abs(t-v)<=120 for t in second["hitch_ms"])]
        if hitches:
            repeats[site]=hitches
            for x in results:x["limits"].append("Repeated stall over 33 ms")
    controls=[x for x in trials if x["site"] in LIVE]
    ok=len(controls)==16 and {x["site"] for x in controls}==set(LIVE) and not any(invalid(x) for x in controls)
    reason="Control incomplete, unsuitable, capped or below 60 FPS" if not ok else "Review device, frame tails, repeat stalls and physical display before acceptance"
    if ok and (blocked or any(invalid(x) for x in trials)):
        reason="New stop incomplete, unsuitable or below 60 FPS"
    result={"repeat_hitches_ms":repeats,"status":"BLOCKED" if not ok or blocked or any(invalid(x) for x in trials) else "NEEDS_REVIEW","reason":reason,
            "machine":machine,"failed":blocked,"samples":trials}
    if args.mode=="maxed":
        result["status"]="BLOCKED" if blocked else "DIAGNOSTIC"
        reason="Matched samples only. No device certification."
        result["reason"]=reason
    (out/"result.json").write_text(json.dumps(result,indent=2)+"\n")
    with (out/"timing.csv").open("w") as stream:
        w=csv.writer(stream)
        w.writerow("Stop,Run,Loadout,Renderer,Driver,GPU,World,Zoom,Pitch,VSync,Cap,Wave,Start s,FPS,Mean ms,1% Low FPS,P99 ms,Worst ms,Calls,Primitives,Objects,Shadows,Atlas,VRAM bytes,Hitches,Limit".split(","))
        for x in trials:
            h,r=x["host"],x["watch"]
            w.writerow([x["site"],x["run"],x["loadout"]]+[h[k] for k in ["renderer","driver","gpu","world","zoom","pitch","vsync","cap"]]+[r["wave"],r["point"]*.1]+[round(r[k],3) for k in ["fps","average","low","p99","worst"]]+[r["render"][k] for k in ["calls","primitives","objects","sun_count","atlas","video"]]+[r["hitch_ms"]," / ".join(x["limits"])])
    print(result["status"],reason)
    # Successfully collecting diagnostic data cannot grant a release gate.
    return 2 if blocked or (args.mode=="full" and result["status"]=="BLOCKED") else 0

if __name__=="__main__":sys.exit(main())
