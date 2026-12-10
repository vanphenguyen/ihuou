"""Tổng hợp âm nhắc lịch của iHuou (BR-07): "chuông mềm", không dùng mẫu âm của ai.

Chạy:  python tool/make_reminder_sound.py
Ra:    assets/sounds/ihuou_reminder.wav  (mono, 44,1 kHz, 16-bit, ~2,1 giây)

Cần numpy (có sẵn trong Python đi kèm DSH). Kết quả luôn giống nhau mỗi lần
chạy (vang dùng hạt giống cố định), nên chạy lại không làm file đổi.

Âm: bốn nốt Đô-Mi-Sol-Đô nối thong thả (C5 E5 G5 C6), chuông FM mềm.
Chọn bản này ngày 09/12/2026 sau khi bản đầu (C6 đến C7, mở đầu 4 ms, có
"boing") bị chê đanh tai và gấp khúc. Các điểm làm cho tai dễ chịu:
  - quãng nốt thấp (500 đến 1050 Hz), ít năng lượng trên 3 kHz;
  - mở đầu mềm 12 ms, không bị "tách";
  - bỏ hài âm lệch, bỏ nốt trượt cao độ;
  - vang nhẹ, lọc bớt âm trên 5 kHz, tắt dần 120 ms cuối.
Dưới 30 giây và là WAV PCM 16-bit nên iOS nhận làm âm thông báo.
"""
import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "assets" / "sounds" / "ihuou_reminder.wav"

C5, E5, G5, C6 = 523.25, 659.25, 783.99, 1046.50

# (giây bắt đầu, tần số, độ dài giây, biên độ)
NOTES = [
    (0.00, C5, 1.0, 0.70),
    (0.17, E5, 1.0, 0.70),
    (0.34, G5, 1.1, 0.72),
    (0.54, C6, 1.8, 0.80),
]
TOTAL_SECONDS = 2.1


def bell(f, dur, amp, ratio=2.0, index=1.1, index_decay=7.0, decay=3.2,
         attack=0.012):
    """Chuông FM mềm. ratio là số nguyên nên không có hài âm lệch."""
    t = np.arange(int(dur * RATE)) / RATE
    idx = index * np.exp(-t * index_decay)
    y = np.sin(2 * np.pi * f * t + idx * np.sin(2 * np.pi * f * ratio * t))
    env = np.minimum(t / attack, 1.0) * np.exp(-t * decay)
    return amp * y * env


def lowpass(x, cutoff):
    """Lọc thông thấp bằng FFT, cắt mềm quanh cutoff (Hz)."""
    spec = np.fft.rfft(x)
    freqs = np.fft.rfftfreq(len(x), 1 / RATE)
    spec *= 1.0 / (1.0 + (freqs / cutoff) ** 4)
    return np.fft.irfft(spec, len(x))


def reverb(x, wet=0.22, tail=0.7, seed=7):
    """Vang nhẹ: tích chập với nhiễu tắt dần đã lọc bớt âm cao."""
    rng = np.random.default_rng(seed)
    n = int(tail * RATE)
    t = np.arange(n) / RATE
    ir = lowpass(rng.standard_normal(n) * np.exp(-t / 0.18), 3500)
    ir /= np.sqrt(np.sum(ir ** 2))
    size = len(x) + n
    wet_sig = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
    out = np.zeros(size)
    out[: len(x)] += x
    return out + wet * wet_sig


def main():
    buf = np.zeros(int(3.0 * RATE))
    for start, f, dur, amp in NOTES:
        s = int(start * RATE)
        sig = bell(f, dur, amp)
        n = min(len(sig), len(buf) - s)
        buf[s:s + n] += sig[:n]

    buf = reverb(lowpass(buf, 5000))[: int(TOTAL_SECONDS * RATE)]
    fade = int(0.12 * RATE)
    buf[-fade:] *= np.linspace(1, 0, fade)
    buf *= 0.80 / max(np.abs(buf).max(), 1e-9)
    pcm = (np.clip(buf, -1, 1) * 32767).astype("<i2")

    OUT.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(pcm.tobytes())
    print(f"Wrote {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
