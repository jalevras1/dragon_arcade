"""Generate original deterministic elemental spell cues from synthesis only."""
import math
import pathlib
import random
import struct
import subprocess

RATE = 24000
DEST = pathlib.Path(__file__).resolve().parents[1] / 'assets/audio/run47'

def tone(name, duration, base, sweep, harmonics, noise):
    rng = random.Random(name)
    pcm = bytearray()
    phase = 0.0
    smooth = 0.0
    for i in range(int(duration * RATE)):
        t = i / RATE
        progress = t / duration
        phase += 2 * math.pi * base * (1 + sweep * progress) / RATE
        attack = min(1, t / .035)
        envelope = attack * (1 - progress) ** 1.7
        smooth = .85 * smooth + .15 * rng.uniform(-1, 1)
        value = sum(gain * math.sin(phase * frequency + .08 * math.sin(24*t))
                    for frequency, gain in harmonics)
        value = envelope * (.53 * value + noise * smooth)
        pcm.extend(struct.pack('<h', int(max(-.8, min(.8, value)) * 32767)))
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-f','s16le',
                    '-ar',str(RATE),'-ac','1','-i','pipe:0','-c:a','libvorbis',
                    '-q:a','4',str(DEST / f'special_{name}.ogg')], input=pcm, check=True)

if __name__ == '__main__':
    tone('astralis', .85, 440, .65, [(1,.5),(1.5,.3),(2,.2)], .03)
    tone('temperstryx', .61, 176, 1.4, [(1,.45),(3,.22),(5,.14)], .34)
    tone('ignivar', .88, 122, -.35, [(1,.6),(2,.22),(3.2,.15)], .32)
    tone('nyxariel', .95, 196, -.52, [(1,.45),(.5,.3),(1.41,.18)], .08)
    tone('solarion', .83, 330, .4, [(1,.5),(2,.24),(3,.14)], .04)
    tone('aquaryth', 1.02, 262, -.22, [(1,.48),(1.33,.26),(2.02,.18)], .14)
