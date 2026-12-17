#!/usr/bin/env python3
"""One-off ad hoc test package with its own game bundle ID. No publishing."""
from pathlib import Path
import argparse,hashlib,os,plistlib,shutil,subprocess as sp,sys,tempfile,zipfile
from assemble import main as assemble, condition, stamp

def run(godot,work,*args):
    cmd=[godot,'--headless',*args]
    result=sp.run(cmd,cwd=work,text=True,stdout=sp.PIPE,stderr=sp.STDOUT)
    condition(not result.returncode and 'ERROR:' not in result.stdout, result.stdout or str(cmd))
    return result.stdout

def validate(archive,resources,checker,revision):
    with zipfile.ZipFile(archive,'a',compression=zipfile.ZIP_DEFLATED) as store:
        readme=Path(__file__).with_name("README.md").read_text().split("## Integration")[0]
        store.writestr("Read me.txt",readme+"\nSource "+revision+"\n")
        notices=checker.notices()
        for path,content in notices.items():
            store.writestr('Licenses/'+Path(path).name,content)
        names=store.namelist()
        condition(len(names)==len(set(names)),'Duplicate ZIP entry')
        plists=[s for s in names if s.endswith('.app/Contents/Info.plist')]
        condition(len(plists)==1,'Unexpected Mac app layout')
        prefix=plists[0].removesuffix('Info.plist')
        info=store.read(plists[0])
        plist=plistlib.loads(info)
        condition(plist['CFBundleIdentifier']=='com.rempemat.dustline.highgate','Wrong app ID')
        condition(plist['NSHighResolutionCapable'],'Retina disabled')
        executable=prefix+'MacOS/'+plist['CFBundleExecutable']
        condition(store.getinfo(executable).external_attr>>16 & 0o111, 'Missing app executable bit')
        manifest=store.read(prefix+'_CodeSignature/CodeResources')
        checker.check_binary(store.read(executable),info,manifest)
        files=plistlib.loads(manifest)['files2']
        packs=[s for s in files if s.startswith('Resources/') and s.endswith('.pck')]
        condition(len(packs)==1,'No sealed resource pack')
        for path,record in files.items():
            content=store.read(prefix+path)
            condition(record['hash2']==hashlib.sha256(content).digest(),'Signature mismatch '+path)
            if path in packs:
                checker.check_pack(content,notices,False)
                resources.write_bytes(content)

def build(base,target):
    godot=os.environ.get('GODOT') or shutil.which('godot')
    condition(target.suffix=='.zip' and not target.exists(),'Choose a new .zip output')
    target.parent.mkdir(exist_ok=True,parents=True)
    condition(run(godot,base,'--version').startswith('4.7.2.stable.'),'Use the shipping editor')
    sys.path.insert(0,str(base/'tools'))
    import verify_macos
    with tempfile.TemporaryDirectory(prefix='high-',dir=target.parent) as scratch:
        temp=Path(scratch)
        area=temp/'project'
        assemble(base,area,False)
        app=temp/'Dustline High Gate.zip'
        resources=temp/'gate.pck'
        run(godot,area,'--import')
        run(godot,area,'--export-release','macOS',str(app))
        validate(app,resources,verify_macos,stamp(base))
        # Smoke the actual pack outside the staging project so an omitted
        # resource cannot be found via the unpacked project.
        out=run(godot,temp,'--main-pack',str(resources),'--','self-check')
        condition('12 launch paths' in out,out)
        print(out.strip())
        app.replace(target)
    print(hashlib.sha256(target.read_bytes()).hexdigest(),target)

if __name__=='__main__':
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument('campaign',type=Path)
    cli.add_argument('output',type=Path)
    a=cli.parse_args()
    build(a.campaign.resolve(),a.output.resolve())
