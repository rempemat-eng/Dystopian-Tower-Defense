"""Use only the game's continuous frames and original mix. Keep the full screen."""
import json
import os
from pathlib import Path
import struct
import subprocess
import sys


def check_movie(path, fps, count):
    streams = json.loads(subprocess.check_output(
        ['ffprobe', '-v', 'error', '-show_streams', '-of', 'json', str(path)]))['streams']
    video, audio = [next(v for v in streams if v['codec_type'] == k) for k in ('video', 'audio')]
    assert (video['width'], video['height'], audio['channels']) == (1920, 1080, 2)
    assert video['r_frame_rate'] == f'{fps}/1'
    if path.suffix == '.avi':
        skip = int(video['nb_frames']) - count
        assert 0 <= skip <= 36
        return skip
    assert int(video['nb_frames']) == count
    assert abs(float(video['duration']) - count/fps) < .01
    assert abs(float(audio['duration']) - count/fps) < .2
    measurement = subprocess.check_output(['ffmpeg', '-nostdin', '-i', str(path),
        '-af', 'volumedetect', '-f', 'null', '-'], stderr=subprocess.STDOUT, text=True)
    mean = float(measurement.split('mean_volume:')[-1].split()[0])
    assert -60 < mean < 0
    return mean


def check_still(path):
    header = path.read_bytes()[:24]
    assert header[:8] == b'\x89PNG\r\n\x1a\n'
    assert struct.unpack('>II', header[16:24]) == (1920, 1080)


def finish(directory):
    def read(name):
        return json.loads((directory / (name + '.json')).read_text())
    record = read('Plan')
    assert record['site'] == os.environ['STOP'] and record['sha'] == os.environ['GITHUB_SHA']
    assert record['subject'] == os.environ.get('SUBJECT', '')
    assert record['ledger'][-1]['reserve'] > 0
    for name in ['Photos', 'Play'] + (['Focus'] if record['subject'] else []):
        take = read(name)
        assert take['kit'] == record['kit']
        if name == 'Photos':
            for key, wave in zip(['Opening', 'Midpoint', 'Final'], record['snapshot']):
                assert take[key]['wave'] == wave and take[key]['traffic'] > 0
                check_still(directory / (key + '.png'))
        else:
            if name == 'Play':
                count, fps = 720, 12
                assert take['start'] == record['peak']['start'] and take['wave'] == record['peak']['wave']
            else:
                count, fps = 160, 20
                assert take['releases'] > 0 and take['start'] == record['focus']['at'] - 180
            assert take['frames'] == count and take['ticks'] * fps == count * 60
            raw = directory.parent / (name + '.avi')
            offset = check_movie(raw, fps, count)
            dest = directory / (name + '.mp4')
            duration = count/fps
            subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-y', '-ss', f'{offset/fps:.9f}',
                '-i', str(raw), '-t', str(duration), '-c:v', 'libx264', '-crf', '15', '-threads', '3',
                '-maxrate', '4500k', '-bufsize', '6200k', '-pix_fmt', 'yuv420p', '-preset', 'veryfast',
                '-af', f'afade=t=in:d=0.025,afade=t=out:st={duration-.04}:d=0.04', '-c:a', 'aac',
                '-b:a', '224k', '-movflags', '+faststart', str(dest)], check=True)
            take['average_dbfs'] = check_movie(dest, fps, count)
            print(name, take)
        record[name] = take
    (directory / 'Proof.json').write_text(json.dumps(record, indent=2) + '\n')


if __name__ == '__main__':
    finish(Path(sys.argv[1]))
