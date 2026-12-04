# 토끼총 대전 효과음 · 배경음 — 웹판 WebAudio tone() 을 그대로 흉내 낸다 (16kHz 16bit 모노)
import numpy as np, struct, os, sys
SR = 16000
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'audio')

def wav(name, x):
    x = np.clip(x, -1, 1)
    data = (x * 32767).astype('<i2').tobytes()
    hdr = b'RIFF' + struct.pack('<I', 36 + len(data)) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, 1, SR, SR * 2, 2, 16) + b'data' + struct.pack('<I', len(data))
    open(os.path.join(OUT, name + '.wav'), 'wb').write(hdr + data)

def osc(kind, phase):
    if kind == 'square': return np.sign(np.sin(phase))
    if kind == 'sawtooth': return 2 * ((phase / (2 * np.pi)) % 1) - 1
    if kind == 'triangle': return 2 * np.abs(2 * ((phase / (2 * np.pi)) % 1) - 1) - 1
    return np.sin(phase)

def tone(buf, freq, dur, slide=None, kind='sine', vol=0.1, delay=0.0):
    n = int((dur + 0.05) * SR)
    t = np.arange(n) / SR
    if slide:
        f = freq * (slide / freq) ** np.minimum(t / dur, 1.0)
    else:
        f = np.full(n, float(freq))
    phase = 2 * np.pi * np.cumsum(f) / SR
    env = np.where(t < 0.01, t / 0.01, np.maximum(0.001, np.exp(np.log(0.001) * np.minimum((t - 0.01) / max(0.001, dur - 0.01), 1.0))))
    env[t > dur] = 0
    y = osc(kind, phase) * env * vol * 4.0
    s = int(delay * SR)
    if len(buf) < s + n: buf = np.concatenate([buf, np.zeros(s + n - len(buf))])
    buf[s:s + n] += y
    return buf

def make(name, *tones):
    b = np.zeros(1)
    for tn in tones: b = tone(b, **tn)
    wav(name, b)

def T(f, d, **k): return dict(freq=f, dur=d, **{('slide' if a == 'slideTo' else 'kind' if a == 'type' else a): v for a, v in k.items()})

def sfx():
    make('shot', T(720, 0.035, type='triangle', vol=0.035))
    make('shot_minigun', T(1000, 0.03, type='square', vol=0.02))
    make('shot_flame', T(180, 0.08, slideTo=110, type='sawtooth', vol=0.025))
    make('shot_laser', T(1300, 0.05, slideTo=900, type='sawtooth', vol=0.03))
    make('shot_rocket', T(140, 0.1, slideTo=70, type='square', vol=0.05))
    make('shot_lightning', T(1600, 0.06, slideTo=500, type='sawtooth', vol=0.035))
    make('shot_ice', T(1700, 0.08, slideTo=2400, vol=0.03))
    make('shot_plasma', T(400, 0.08, slideTo=800, vol=0.04))
    make('shot_tornado', T(200, 0.16, slideTo=330, type='sawtooth', vol=0.03))
    make('shot_poison', T(280, 0.12, slideTo=160, vol=0.035))
    make('shot_meteor', T(1200, 0.45, slideTo=250, vol=0.05))
    make('shot_rainbow', T(900, 0.07, slideTo=1800, type='triangle', vol=0.04))
    make('pop', T(320, 0.09, slideTo=576, type='triangle', vol=0.09))
    make('boom', T(85, 0.28, slideTo=40, type='square', vol=0.1), T(50, 0.35, vol=0.12))
    make('zap', T(2000, 0.1, slideTo=300, type='sawtooth', vol=0.05))
    make('clank', T(1400, 0.05, type='square', vol=0.05), T(900, 0.08, delay=0.03, type='square', vol=0.04))
    make('good', T(660, 0.1, type='triangle', vol=0.14), T(990, 0.14, delay=0.08, type='triangle', vol=0.12))
    make('heart', T(784, 0.12, type='triangle', vol=0.13), T(1175, 0.18, delay=0.09, type='triangle', vol=0.11))
    make('coin', T(1568, 0.07, type='triangle', vol=0.1), T(2093, 0.14, delay=0.06, type='triangle', vol=0.1))
    make('upgrade', *[T(f, 0.12, delay=i * 0.07, type='triangle', vol=0.15) for i, f in enumerate([523, 659, 880])], T(1174, 0.25, delay=0.22, type='triangle', vol=0.14))
    make('tierup', *[T(f, 0.16, delay=i * 0.08, type='triangle', vol=0.15) for i, f in enumerate([523, 659, 784, 1047, 1319])])
    make('fever', *[T(f, 0.14, delay=i * 0.06, type='triangle', vol=0.15) for i, f in enumerate([392, 523, 659, 784, 1047, 1319, 1568])])
    make('alarm', T(600, 0.25, slideTo=400, type='square', vol=0.06), T(600, 0.25, delay=0.3, slideTo=400, type='square', vol=0.06))
    make('heartbeat', T(55, 0.1, vol=0.14), T(50, 0.14, delay=0.16, vol=0.12))
    make('bad', T(220, 0.18, slideTo=140, type='square', vol=0.08))
    make('hurt', T(160, 0.2, type='square', vol=0.1))
    make('boss', T(110, 0.4, type='sawtooth', vol=0.09), T(98, 0.4, delay=0.3, type='sawtooth', vol=0.09))
    make('over', T(392, 0.3, type='triangle', vol=0.14), T(330, 0.3, delay=0.28, type='triangle', vol=0.14), T(262, 0.55, delay=0.56, type='triangle', vol=0.15))
    make('tick', T(700, 0.03, type='square', vol=0.05))

# 배경음: 밤의 다리 위 추격전 — 150bpm D단조 8마디 반복
def bgm():
    bpm = 150; beat = 60 / bpm; bars = 8
    n = int(bars * 4 * beat * SR)
    out = np.zeros(n + SR)
    def note(f, start, dur, kind, vol):
        m = int(dur * SR); t = np.arange(m) / SR
        ph = 2 * np.pi * f * t
        env = np.minimum(1, t / 0.005) * np.exp(-t * (3.5 / dur))
        s = int(start * SR)
        out[s:s + m] += osc(kind, ph) * env * vol
    midi = lambda k: 440 * 2 ** ((k - 69) / 12)
    chords = [[50, 53, 57], [46, 50, 53], [48, 52, 55], [45, 49, 52]] * 2      # Dm Bb C A
    lead = [74, 77, 76, 74, 72, 74, 69, 0, 70, 74, 72, 70, 69, 67, 69, 0,
            72, 76, 74, 72, 74, 77, 79, 0, 76, 73, 76, 79, 81, 79, 76, 73]
    for bar in range(bars):
        ch = chords[bar]
        for b8 in range(8):
            st = (bar * 4 + b8 / 2) * beat
            note(midi(ch[0] - 12), st, beat / 2 * 0.9, 'triangle', 0.32)          # 베이스 8분음표
            note(midi(ch[b8 % 3] + 12), st, beat / 2 * 0.5, 'square', 0.035)      # 아르페지오
            # 하이햇
            m = int(0.03 * SR); s = int(st * SR)
            out[s:s + m] += (np.random.rand(m) * 2 - 1) * np.exp(-np.arange(m) / SR * 120) * (0.06 if b8 % 2 else 0.035)
        for q in range(4):
            if q % 2 == 0:
                st = (bar * 4 + q) * beat; m = int(0.12 * SR); s = int(st * SR); tt = np.arange(m) / SR
                out[s:s + m] += np.sin(2 * np.pi * (120 * np.exp(-tt * 30) + 40) * tt) * np.exp(-tt * 18) * 0.35   # 킥
            else:
                st = (bar * 4 + q) * beat; m = int(0.1 * SR); s = int(st * SR)
                out[s:s + m] += (np.random.rand(m) * 2 - 1) * np.exp(-np.arange(m) / SR * 30) * 0.12            # 스네어
        for k in range(4):
            key = lead[(bar % 8) * 4 + k]
            if key: note(midi(key), (bar * 4 + k) * beat, beat * 0.9, 'square', 0.07)
    out = out[:n]
    out = out / max(1e-6, np.abs(out).max()) * 0.6
    wav('bgm', out)

os.makedirs(OUT, exist_ok=True)
np.random.seed(3)
sfx(); bgm()
print('ok', len(os.listdir(OUT)))
