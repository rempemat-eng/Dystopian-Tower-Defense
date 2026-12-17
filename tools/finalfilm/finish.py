"""Trim the writer's boot frames only. Never resize, interpolate or sharpen."""
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import zipfile
from plan import SITES, STILLS


def probe(path):
    streams=json.loads(subprocess.check_output(
        ['ffprobe','-v','error','-show_streams','-of','json',str(path)]))['streams']
    video,audio=[next(s for s in streams if s['codec_type']==kind) for kind in ['video','audio']]
    assert (video['width'],video['height'],audio['channels'])==(1920,1080,2)
    assert video['r_frame_rate']=='12/1'
    return video,audio


def finish(folder,raw,destination):
    read=lambda name:json.loads((folder/(name+'.json')).read_text())
    plan=read("Plan")
    name=plan['site']
    assert name in SITES and plan['frames']==720 and plan['commit']==os.environ['GITHUB_SHA']
    prefix=f"Ultra-{SITES.index(name)+1:02}-{name}"
    for key in [*STILLS,'Play']:
        take=read(key)
        assert take["commit"]==plan["commit"] and take['kit']==plan['kit'] and take['shot']==key and take['site']==name
        if key=='Play':
            assert take['frames']==720 and take['ticks']==3600 and take['start']==plan['start']
            assert take['leg']==plan['peak']['leg'] and take['first_wave']<=plan['peak']['wave']<=take['last_wave']
        else:
            idx=STILLS.index(key)
            assert take['leg']==idx+1 and take['wave']==plan['snapshots'][idx] and take['traffic']>0
            with (folder/(key+'.png')).open('rb') as image:
                assert struct.unpack('>II',image.read(24)[16:24])==(1920,1080)
        plan[key]=take
    video,_=probe(raw)
    skip=int(video['nb_frames'])-720
    assert 0<=skip<=32
    destination.mkdir(exist_ok=True)
    path=destination/(prefix+'-Play.mp4')
    subprocess.run(['ffmpeg','-nostdin','-v','error','-y','-ss',f'{skip/12:.9f}','-i',str(raw),
                    '-t','60','-c:v','libx264','-crf','15','-threads','3','-pix_fmt','yuv420p','-preset','veryfast',
                    '-af','afade=t=in:d=0.025,afade=t=out:st=59.96:d=0.04','-c:a','aac','-b:a','224k',
                    '-movflags','+faststart',str(path)],check=True)
    v,a=probe(path)
    assert int(v['nb_frames'])==720 and float(v['duration'])==60.0
    assert a['codec_name']=='aac' and abs(float(a['duration'])-60)<.2
    report=subprocess.check_output(['ffmpeg','-i',str(path),'-af','volumedetect','-f','null','-'],
                                   stderr=subprocess.STDOUT,text=True)
    mean=float(report.split('mean_volume:')[-1].split()[0])
    assert -60<mean<0
    plan['audio']={'channels':2,'codec':'aac','average_dBFS':mean}
    with zipfile.ZipFile(destination/(prefix+"-Frames.zip"),'w') as bundle:
        for stem in STILLS:bundle.write(folder/(stem+'.png'),stem+'.png')
        bundle.writestr('Proof.json',json.dumps(plan,indent=2)+'\n')
    print(f"::notice::{prefix} E{plan['peak']['leg']} W{plan['peak']['wave']}, 720 native frames, stereo {mean:.1f} dBFS")


if __name__=='__main__':finish(*(Path(p) for p in sys.argv[1:]))
