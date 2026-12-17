"""Verify native contract captures only. No network access or release changes."""
from pathlib import Path
import argparse
import json
import struct
import zipfile
from plan import SITES, STILLS, plan
from finish import probe

def verify(site,args):
    prefix=f'Ultra-{SITES.index(site)+1:02}-{site}-'
    if args.zips:
        with zipfile.ZipFile(args.zips/(prefix+'Frames.zip')) as zipfile_in:
            assert zipfile_in.testzip() is None
            assert sorted(zipfile_in.namelist())==sorted(['Proof.json']+[f'{s}.png' for s in STILLS])
            data={n:zipfile_in.read(n) for n in zipfile_in.namelist()}
    else:
        data={n:(args.root/'frames'/site/n).read_bytes() for n in ['Proof.json']+[f'{s}.png' for s in STILLS]}
    info=json.loads(data['Proof.json'])
    expected=plan(site,args.root/'Ultra'/'Receipts.json',args.sha)
    for k,v in expected.items():
        assert info[k]==v, (site,k,'Mismatch with paid run')
    for i,stem in enumerate(STILLS):
        header=data[stem+'.png'][:24]
        assert header.startswith(b'\x89PNG') and struct.unpack('>II',header[16:24])==(1920,1080)
        photo=info[stem]
        assert photo['shot']==stem and photo['leg']==i+1 and photo['wave']==expected['snapshots'][i]
        assert photo['traffic']>0 and photo['reserve']>0 and photo['commit']==args.sha and photo['site']==site
        assert photo['kit']==expected['kit']
    take=info['Play']
    wave=info['peak']
    assert take['frames']==720 and take['ticks']==3600 and take['start']==expected['start']
    assert take['leg']==wave['leg'] and take['first_wave']<=wave['wave']<=take['last_wave']
    assert take['commit']==args.sha and take['site']==site and take['kit']==expected['kit']
    audio=info['audio']
    assert audio['channels']==2 and audio['codec']=='aac' and -60<audio['average_dBFS']<0
    if args.video:
        v,a=probe(args.video/(prefix+'Play.mp4'))
        assert int(v['nb_frames'])==720 and float(v['duration'])==60.0
        assert a['codec_name']=='aac' and abs(float(a['duration'])-60)<.2
    print(f"{site:10} | {wave['leg']}/3 W{wave['wave']} | {audio['average_dBFS']:.1f} dBFS | 720 frames + 3 stills")

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('sha',help='Exact source revision of the capture')
    p.add_argument('sites',nargs='*')
    p.add_argument('--root',type=Path,default=Path('review/pass/2.0.0'))
    p.add_argument('--zips',type=Path,help='Read ZIPs directly instead of unpacked frames')
    p.add_argument('--video',type=Path,help='Also verify each MP4 with ffprobe')
    args=p.parse_args()
    for name in args.sites or SITES:verify(name,args)
