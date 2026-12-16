#!/usr/bin/env python3
"""Quita ruido constante de fondo (taladro, obra, motor) de la voz · Link, 29/10/2026
Uso: python3 limpiar_ruido.py <clip.MOV|m4a> <salida.wav> [fuerza=1.6] [vozDesde vozHasta]
Puerta espectral: el perfil de ruido sale de los tramos más silenciosos del propio clip (percentil 20 por banda)
y se resta con suavizado temporal; filtro paso alto 120 Hz. Después nivela la voz (frases flojas arriba, fuertes abajo). Misma duración que el clip (los tiempos del plan no cambian)."""
import sys, os, subprocess, tempfile, wave, numpy as np
from scipy.signal import stft, istft, butter, sosfilt
from scipy.ndimage import uniform_filter
src, out = sys.argv[1], sys.argv[2]; k = float(sys.argv[3]) if len(sys.argv) > 3 else 1.6
tmp = tempfile.mktemp(suffix='.wav'); subprocess.run([os.path.join(os.path.dirname(os.path.abspath(__file__)), 'extaudio'), src, tmp], check=True, capture_output=True)
b = open(tmp, 'rb').read(); i = b.find(b'data'); d = b[i + 8:]; d = d[:len(d) - len(d) % 8]; os.remove(tmp)
x = np.frombuffer(d, '<f4').reshape(-1, 2).mean(1).astype(np.float64); SR = 44100
x = sosfilt(butter(4, 120, 'hp', fs=SR, output='sos'), x)
f, t, Z = stft(x, SR, nperseg=2048, noverlap=1536); M = np.abs(Z)
e = (M ** 2).sum(0); quiet = e <= np.percentile(e, 20)
N = np.median(M[:, quiet], axis=1, keepdims=True)                       # perfil de ruido
G = np.clip(1 - k * N / np.maximum(M, 1e-9), 0.08, 1.0)                  # ganancia por celda, con suelo para no sonar a robot
G = uniform_filter(G, size=(3, 5))                                       # suaviza en frecuencia y en tiempo (sin «burbujeo»)
_, y = istft(Z * G, SR, nperseg=2048, noverlap=1536); y = y[:len(x)]
if len(sys.argv) > 5:                                                    # fuera del tramo con voz, silencio con fundido
    a, z = float(sys.argv[4]), float(sys.argv[5]); env = np.zeros(len(y)); ia, iz = int(a * SR), int(z * SR); env[ia:iz] = 1
    r = int(0.06 * SR); env = np.convolve(env, np.ones(r) / r, 'same'); y *= env
# nivelado: sube las frases flojas (Manu lejos del micro) y baja las fuertes (voz en off), hacia −26 dBFS por ventana de 0,4 s
win = int(0.4 * SR); rms = np.sqrt(uniform_filter(y ** 2, size=win) + 1e-12); voz = rms > 10 ** (-50 / 20)
g = np.where(voz, np.clip(10 ** (-26 / 20) / rms, 10 ** (-6 / 20), 10 ** (14 / 20)), 1.0)
g = uniform_filter(uniform_filter(g, size=int(0.25 * SR)), size=int(0.25 * SR))   # transiciones suaves (sin bombeo)
y = y * g
y = y / max(1e-9, np.abs(y).max()) * 0.9
w = wave.open(out, 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); s16 = (y * 32767).astype('<i2'); w.writeframes(np.repeat(s16, 2).tobytes()); w.close()
print('OK', out, round(len(y) / SR, 2), 's · ruido quitado ×', k)
