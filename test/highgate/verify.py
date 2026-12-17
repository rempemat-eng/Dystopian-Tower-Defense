#!/usr/bin/env python3
"""Recalculate the Mac gate from raw frame durations. Never issue release approval."""
from pathlib import Path
import argparse,json,math,re,sys

LIVE='deadwater limekiln salt coast canal mill dock thaw'.split()
STUDY='siphon draw registry ferry'.split()
SIZE=[3456,2168]

def require(condition,message):
    if not condition:raise ValueError(message)

def load(path):
    return json.loads(path.read_text())

def check_host(h):
    require(h['measured']=='full','Not a full timing run.')
    require(re.fullmatch('[0-9a-f]{40}',h['revision']),'Missing source revision.')
    require(h['os']=='macOS' and h['architecture'] in ('arm64','arm64e'),'Requires native Apple Silicon.')
    require(h['release'] and re.match(r'^4[.]7[.]2[.-]stable',h['engine']),'Release build and matching Godot required.')
    require(not h['hosted'] and not h['virtual_display'] and h['vm'] in ('0','') and re.match(r'^(Mac|MacBook(Pro|Air)?|Macmini|iMac(Pro)?|MacPro)[0-9]+,[0-9]+$',h['machine']),'Unverified hardware.')
    require(h['apple_gpu'] and h['metal'] and re.search('apple m[0-9]',h['gpu'],re.I) and not re.search('virtual|software|llvmpipe|swiftshader|parallels|virgl|vmware|softpipe',h['gpu'],re.I),'Unverified GPU.')
    require((h['renderer'],h['driver'])==('gl_compatibility','opengl3'),'Renderer differs from game.')
    require(h['display']!='headless' and all(h['screen'][i]>=n for i,n in enumerate(SIZE)),'Display too small.')

def verify(h,site,lap,r):
    stage=f'{site} {lap}'
    require([r['revision'],r['stop'],r['pass'],r['mode']]==[h['revision'],site,lap,'full'],stage+' unknown source or launch.')
    m,d,t,u=r['host'],r['dispatch'],r['watch'],r['frame_us']
    require(m['release'] and m['greybox']==(site in STUDY) and m['godot']==h['engine'] and m['arch']==h['architecture'],stage+' wrong build.')
    require(all(m[k]==h[k] for k in ['gpu','renderer','driver','screen','screen_index']),stage+' device mismatch.')
    require(m['inside'] and m['window']==m['world']==m['goal']==SIZE and m['audio']!='Dummy' and m['focus'] and t['in_focus'],stage+' clipped, silent or not foreground.')
    require(m['shadows'] and m['preset']==2 and m['msaa']==2 and not any(m[k] for k in ['cap','auto','vsync']) and abs(m['pitch']-35)<.001 and abs(m['zoom']-1.65)<.001,stage+' settings changed.')
    require(t['settings_ok'] and t['valid'] and t['drawn']>=len(u)-1 and min(t['peak'],t['posts'],t['render']['calls'],t['render']['sun_count'])>0 and t['render']['atlas']==4096,stage+' invalid rendering.')
    require(t['wave']==d['wave']>math.floor(2*m['waves']/3) and d['start']==t['point'] and d['mean_actors']>0 and d['seconds']==60 and abs(t['simulation_s']-60)<=.25,stage+' incomplete late traffic.')
    require(u and all(type(i) is int and i>0 for i in u) and len(u)==t['frames'] and sum(u)>=60000000,stage+' bad raw timings.')
    ranked=sorted(u)
    n=math.ceil(len(u)/100)
    stats={'seconds':sum(u)/1e6,'fps':1e6*len(u)/sum(u),'low':1e6*n/sum(ranked[-n:]),'average':sum(u)/len(u)/1e3,'p99':ranked[math.ceil(len(u)*.99)-1]/1e3,'worst':ranked[-1]/1e3}
    require(all(abs(t[k]-x)<=.001 for k,x in stats.items()),stage+' incorrect timing summary.')
    print(stage,' '.join(f'{k} {v:.3f}' for k,v in stats.items()))
    require(stats['fps']>=60.,stage+' below 60 FPS.')
    stalls=[]
    span=0
    for i,v in enumerate(u):
        if v>33333 and (not i or u[i-1]<=33333):stalls.append((span+500)//1000)
        span+=v
    return [d[k] for k in ['wave','start','x','z']],stalls

def check(folder):
    h=load(folder/'host.json')
    print('Source',h['revision'],'·',h['gpu'] or 'no GPU',h['screen'])
    check_host(h)
    for site in (LIVE if h['controls'] else [])+STUDY:
        (a,first),(b,second)=[verify(h,site,j,load(folder/f'{site}-{j}.json')) for j in (1,2)]
        require(a==b,site+' changed dispatch or viewpoint.')
        require(all(abs(t-v)>120 for t in first for v in second),site+' repeated 33 ms hitch.')
    label='NEEDS REVIEW' if h['controls'] else 'CONTROLS REQUIRED'
    require((folder/'High Gate.txt').read_text().splitlines()[0]==label,'Reported verdict disagrees.')
    print(label)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('folder',type=Path)
    try:check(parser.parse_args().folder)
    except (ValueError,TypeError,IndexError,KeyError,OSError) as ex:
        print('BLOCKED',ex)
        sys.exit(2)
