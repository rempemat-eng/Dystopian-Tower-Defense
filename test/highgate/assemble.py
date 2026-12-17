#!/usr/bin/env python3
"""Build an isolated controls + study project. Neither source tree is changed."""
from pathlib import Path
import argparse,os,re,shutil,subprocess as sp
HERE=Path(__file__).resolve().parent
TRIAL='trial'
SITES=('siphon','draw','registry','ferry')
def stamp(root):
    return sp.check_output(['git','-C',str(root),'rev-parse','HEAD'],text=True).strip()
def fixup(src):
    # Existing binary meshes, textures and fonts are shared with the control.
    # The trial's classes and dynamic script paths never alias live classes.
    return re.sub(r'res://(?=(?:src|test)/)', 'res://trial/',src).replace('res://sampler.gd','res://trial/sampler.gd')
def copy_gd(src,dest):
    for path in sorted(src.rglob('*')):
        if path.suffix not in ('.gd','.gdshader','.gdshaderinc'):continue
        end=dest/path.relative_to(src)
        end.parent.mkdir(exist_ok=True,parents=True)
        shutil.copy2(path,end)
def condition(test,msg):
    if not test: raise RuntimeError(msg)
def gd_dependencies(origin,stage,seeds):
    todo=list(seeds)
    seen=set()
    while todo:
        rel=todo.pop()
        if rel in seen:continue
        seen.add(rel)
        new=stage/rel
        if not new.exists():
            new.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(origin/rel,new)
        for dep in re.findall(r'res://(test/[A-Za-z_0-9/.-]+\.gd)"',new.read_text()):
            if dep not in seen:todo.append(dep)
def instrument(src):
    def once(key,repl):
        nonlocal src
        condition(src.count(key)==1,'Check live timing sampler near '+key[:38])
        src=src.replace(key,repl)
    once('var kit:={}', '''var kit:={}
	var ticket:={}
	var path:=""
	var in_focus:=true''')
    once('print("HIGH ",JSON.stringify', '''ticket[record]=info
		if path and record in ["blocked","watch"]:
			var stream:=FileAccess.open(path,FileAccess.WRITE)
			if stream:
				stream.store_string(JSON.stringify(ticket))
				stream.close()
		print("HIGH ",JSON.stringify''')
    once('if args.size()!=5:', '''if args.size()==7 and args[5].is_valid_filename() and args[6].is_valid_int():
			path="user://"+str(args[5])+"/"+args[0]+"-"+args[6]+".json"
			ticket={"stop":args[0],"pass":int(args[6]),"mode":args[1],"revision":ProjectSettings.get_setting("application/gate/revision")}
			args=args.slice(0,5)
		if args.size()!=5:''')

    once('if window.size!=Vector2i(width,height):\n\t\t\twindow.mode=Window.MODE_WINDOWED\n\t\t\twindow.borderless=true\n\t\t\twindow.current_screen=int(OS.get_environment("SCREEN"))\n\t\t\twindow.size=Vector2i(width,height)', 'window.mode=Window.MODE_WINDOWED\n\t\twindow.borderless=true\n\t\twindow.size=Vector2i(width,height)\n\t\tvar spare:=DisplayServer.screen_get_size(window.current_screen)-window.size\n\t\twindow.position=DisplayServer.screen_get_position(window.current_screen)+Vector2i(floori(spare.x*.5),spare.y)\n\t\twindow.grab_focus()')
    once('var rate:=DisplayServer.screen_get_refresh_rate', '''window.grab_focus()
		var rate:=DisplayServer.screen_get_refresh_rate''')
    once('"goal":[width,height]', '''"screen":[DisplayServer.screen_get_size(window.current_screen).x,DisplayServer.screen_get_size(window.current_screen).y],
			"screen_index":window.current_screen,"inside":Rect2i(DisplayServer.screen_get_position(window.current_screen),DisplayServer.screen_get_size(window.current_screen)).encloses(Rect2i(window.position,window.size)),
			"audio":AudioServer.get_driver_name(),"focus":window.has_focus(),"goal":[width,height]''')
    once('if g.phase!="wave" or not intact():ok=false','''if g.phase!="wave" or not intact():ok=false
			if not window.has_focus():in_focus=false''')
    once('emit_row("watch",row)','''row["in_focus"]=in_focus
		ticket["frame_us"]=Array(periods.periods)
		emit_row("watch",row)''')
    return src
def main(root,d,quick):
    condition(root!=d and not d.is_relative_to(root),'Stage must be outside the live tree')
    condition(not d.exists(),'Use a fresh staging directory')
    condition(all(not (root/'src/regional'/site).exists() for site in SITES),'Campaign needs an unmodified control tree')
    d.mkdir(parents=True)
    private=d/TRIAL
    r=d/'src'
    for name in ['src','art','main.tscn','GODOT-NOTICES.txt']:
        orig=root/name
        if not orig.exists(): continue
        if quick: (d/name).symlink_to(orig)
        elif orig.is_dir():shutil.copytree(orig,d/name)
        else:shutil.copy2(orig,d/name)
    if quick:
        (d/'.godot').mkdir()
        cache='.godot/global_script_class_cache.cfg'
        if (root/cache).exists():shutil.copy2(root/cache,d/cache)
        (d/'.godot/imported').symlink_to(root/'.godot/imported',target_is_directory=True)
    pilots=['test/frontier/line/modes_runs.gd']+[str(x.relative_to(root)) for x in (root/'test/frontier/line').glob('*_pilot.gd')]
    gd_dependencies(root,d,pilots)
    copy_gd(r,private/'src')
    copy_gd(d/'test',private/'test')
    season=root/'test/season'
    copy_gd(season/'grey',private/'src/regional')
    scene=private/'test/season'
    scene.mkdir(exist_ok=True)
    # The detached film driver has its own entry point and must not
    # replace either the real-time sampler or the original controls.
    for name in ['gate','bench','camera','mesh_work','route','siege_frame','visual_test','yard']:
        shutil.copy2(season/(name+'.gd'),scene/(name+'.gd'))
    extra=[str(x.relative_to(private)) for x in private.glob('test/season/*.gd')]
    extra += [str(x.relative_to(private)) for x in private.glob('src/regional/*/scenery.gd')]
    extra += [str(x.relative_to(private)) for x in private.glob('src/regional/line/siege/*.gd')]
    gd_dependencies(root,private,extra)
    for site in SITES:
        for part in ['scenery','register','play','orders']:
            condition((private/'src/regional'/site/(part+'.gd')).exists(),'Missing '+site+' '+part)
    patch=root/'test/season/siege.diff'
    sp.run(['git','apply','--unidiff-zero',str(patch)],cwd=private,env={**os.environ,'GIT_CEILING_DIRECTORIES':str(d)},check=True)
    src=instrument((root/'tools/highwatch/probe.gd').read_text())
    (d/'sampler.gd').write_text(src)
    (private/'sampler.gd').write_text(src)
    binary_paths=list((root/'src').rglob('*.res'))
    for f in private.rglob('*'):
        if f.suffix in ['.gd','.gdshader','.gdshaderinc']:
            script=fixup(f.read_text())
            for item in binary_paths:
                rel=str(item.relative_to(root))
                script=script.replace('res://trial/'+rel,'res://'+rel)
            f.write_text(script)
    for f in ['launcher.gd','audit.gd','check.gd','high.tscn']:
        if (HERE/f).exists():shutil.copy2(HERE/f,d/f)
    version=stamp(root)
    settings=(root/'project.godot').read_text().replace('config/name="Dustline"',f'''config/name="Dustline High Gate"
config/use_custom_user_dir=true
config/custom_user_dir_name="Dustline High Gate"
gate/revision="{version}"''')
    settings=settings.replace('run/main_scene="res://main.tscn"','run/main_scene="res://high.tscn"').replace('window/size/mode=2','window/size/mode=0')
    settings=settings.replace('run/max_fps=60','run/max_fps=0').replace('[display]','[display]\nwindow/vsync/vsync_mode=0')
    (d/'project.godot').write_text(settings)
    preset=(root/'export_presets.cfg').read_text().replace('com.rempemat.dustline','com.rempemat.dustline.highgate').replace('script_export_mode=2','script_export_mode=0').replace('exclude_filter="test/*"','exclude_filter=""')
    condition('highgate' in preset and 'exclude_filter=""' in preset,'Unexpected export settings')
    (d/'export_presets.cfg').write_text(preset)
    print('Ready',d,version,'LOCAL ONLY' if quick else 'clean Mac packaging stage')
if __name__=='__main__':
    cli=argparse.ArgumentParser()
    cli.add_argument('campaign',type=Path)
    cli.add_argument('stage',type=Path)
    cli.add_argument('--quick',action='store_true',help='Use read-only links to an imported project. Never import, edit, or export this scratch copy.')
    a=cli.parse_args()
    main(a.campaign.resolve(),a.stage.resolve(),a.quick)
