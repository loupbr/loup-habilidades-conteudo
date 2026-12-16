# Transcreve um áudio ou vídeo em português, no próprio computador (grátis, sem conta), com o tempo de cada palavra.
# Uso: uv run --python 3.12 --with faster-whisper==1.2.1 --with av==16.0.1 python transcrever.py <arquivo> --saida <pasta> [--modelo small] [--idioma pt]
# Gera em <pasta>: palavras.json (lista de {p, ini, fim}), texto.txt e legenda.srt (frases curtas, até 42 caracteres).
# Na primeira vez o modelo é baixado (small: cerca de 480 MB; medium: 1,5 GB, mais preciso e mais lento).
import argparse, json, os, sys

ap = argparse.ArgumentParser()
ap.add_argument("arquivo")
ap.add_argument("--saida", required=True)
ap.add_argument("--modelo", default="small")
ap.add_argument("--idioma", default="pt")
a = ap.parse_args()

from faster_whisper import WhisperModel

os.makedirs(a.saida, exist_ok=True)
modelo = WhisperModel(a.modelo, device="cpu", compute_type="int8")
segs, info = modelo.transcribe(a.arquivo, language=a.idioma, word_timestamps=True, vad_filter=False)

palavras = []
for s in segs:
    for w in (s.words or []):
        t = w.word.strip()
        if t:
            palavras.append({"p": t, "ini": round(w.start, 3), "fim": round(w.end, 3)})
    print(f"{len(palavras)} palavras ate {s.end:.0f} s", file=sys.stderr)


with open(os.path.join(a.saida, "palavras.json"), "w", encoding="utf-8") as f:
    json.dump(palavras, f, ensure_ascii=False, indent=0)
with open(os.path.join(a.saida, "texto.txt"), "w", encoding="utf-8") as f:
    f.write(" ".join(w["p"] for w in palavras) + "\n")

def ts(x):
    h, r = divmod(x, 3600); m, s = divmod(r, 60)
    return f"{int(h):02d}:{int(m):02d}:{int(s):02d},{int(round((s - int(s)) * 1000)):03d}"

blocos, atual = [], []
for w in palavras:
    texto = " ".join(x["p"] for x in atual + [w])
    pausa = atual and w["ini"] - atual[-1]["fim"] > 0.6
    if atual and (len(texto) > 42 or pausa or atual[-1]["p"][-1:] in ".?!"):
        blocos.append(atual); atual = []
    atual.append(w)
if atual: blocos.append(atual)
with open(os.path.join(a.saida, "legenda.srt"), "w", encoding="utf-8") as f:
    for i, b in enumerate(blocos, 1):
        f.write(f"{i}\n{ts(b[0]['ini'])} --> {ts(b[-1]['fim'])}\n{' '.join(x['p'] for x in b)}\n\n")

dur = palavras[-1]["fim"] if palavras else 0
print(json.dumps({"palavras": len(palavras), "duracao_fala_s": dur, "idioma": info.language, "saida": a.saida}, ensure_ascii=False))
