"""Genera música y sonidos originales PCM; sin dependencias ni muestras externas."""
import math
import struct
import wave
from pathlib import Path
P = Path(__file__).parent
RATE = 22050

def save(name, samples):
    with wave.open(str(P / (name + '.wav')), 'wb') as out:
        out.setparams((1, 2, RATE, len(samples), 'NONE', 'not compressed'))
        out.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s)) * 32767)) for s in samples))

def tone(frequency, duration, volume, sweep=1.0):
    count = int(RATE * duration)
    phase = 0.0
    result = []
    for i in range(count):
        t = i / RATE
        phase += 2 * math.pi * frequency * (1 + (sweep - 1) * i / count) / RATE
        envelope = min(1, t / .012) * max(0, 1 - t / duration) ** 1.5
        result.append(volume * envelope * (0.8 * math.sin(phase) + 0.2 * math.sin(2 * phase)))
    return result

save('interfaz', tone(660, .09, .22, 1.15))
save('disparo', tone(440, .13, .22, .27))
save('impacto', tone(140, .18, .24, .45))
# Frase de 8 segundos, cuatro acordes; silencio en las puntas para bucle limpio.
samples = [0.0] * (RATE * 8)
melody = [220, 261.63, 329.63, 261.63, 196, 246.94, 293.66, 246.94,
          174.61, 220, 261.63, 220, 196, 246.94, 293.66, 246.94]
for n, frequency in enumerate(melody):
    start = int((n * .5 + .02) * RATE)
    for i, sample in enumerate(tone(frequency, .46, .12)):
        if start + i < len(samples): samples[start + i] += sample
save('musica', samples)
