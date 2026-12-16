#!/usr/bin/env node
// Tira as pausas longas de um áudio ou vídeo gravado, medindo o som com o FFmpeg (grátis).
// Uso: node tirar-pausas.mjs <entrada> <saida> [--pausa 0.45] [--folga 0.12] [--limiar -35]
//   --pausa  : silêncio mais longo que isto (segundos) é encurtado
//   --folga  : quanto de silêncio fica antes e depois de cada fala (segundos), para não cortar respiração no meio
//   --limiar : volume (dB) abaixo do qual conta como silêncio; gravação com ruído de fundo pede -30
// A entrada (em 01-bruto) nunca é alterada. Grava também <saida>.cortes.json com os trechos mantidos.
// Depois, transcreva o arquivo de saída: as palavras já saem no tempo do vídeo editado.
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const a = process.argv.slice(2);
const opt = (n, d) => { const i = a.indexOf(n); return i >= 0 ? parseFloat(a.splice(i, 2)[1]) : d; };
const pausa = opt("--pausa", 0.45), folga = opt("--folga", 0.12), limiar = opt("--limiar", -35);
const [entrada, saida] = a;
if (!entrada || !saida) { console.error("Uso: node tirar-pausas.mjs <entrada> <saida>"); process.exit(1); }
if (!fs.existsSync(entrada)) { console.error("Não achei " + entrada); process.exit(1); }

const sonda = spawnSync("ffprobe", ["-v", "error", "-show_entries", "format=duration:stream=codec_type", "-of", "json", entrada], { encoding: "utf8" });
if (sonda.status !== 0) { console.error("ffprobe falhou: o FFmpeg está instalado?\n" + sonda.stderr); process.exit(1); }
const info = JSON.parse(sonda.stdout);
const duracao = parseFloat(info.format.duration);
const temVideo = info.streams.some((s) => s.codec_type === "video");

const det = spawnSync("ffmpeg", ["-hide_banner", "-i", entrada, "-af", `silencedetect=noise=${limiar}dB:d=${pausa}`, "-f", "null", "-"], { encoding: "utf8" });
const silencios = [];
let ini = null;
for (const l of det.stderr.split(/\r?\n/)) {
  const s = l.match(/silence_start: (-?[\d.]+)/); if (s) ini = Math.max(0, parseFloat(s[1]));
  const e = l.match(/silence_end: ([\d.]+)/); if (e && ini !== null) { silencios.push([ini, parseFloat(e[1])]); ini = null; }
}
if (ini !== null) silencios.push([ini, duracao]);

// Trechos mantidos = tudo menos os silêncios (com folga nas pontas)
const manter = [];
let t = 0;
for (const [s, e] of silencios) {
  const fimFala = Math.min(s + folga, duracao);
  if (fimFala > t) manter.push([t, fimFala]);
  t = Math.max(t, e - folga);
}
if (t < duracao) manter.push([t, duracao]);
const trechos = manter.filter(([x, y]) => y - x > 0.05).map(([x, y]) => [+x.toFixed(3), +y.toFixed(3)]);
if (!trechos.length) { console.error("Não achei fala. Tente --limiar -45 (gravação baixa) ou confira o arquivo."); process.exit(1); }

fs.mkdirSync(path.dirname(path.resolve(saida)), { recursive: true });
const expr = trechos.map(([x, y]) => `between(t,${x},${y})`).join("+");
const args = ["-hide_banner", "-y", "-i", entrada, "-af", `aselect='${expr}',asetpts=N/SR/TB`];
if (temVideo) args.push("-vf", `select='${expr}',setpts=N/FRAME_RATE/TB`, "-c:v", "libx264", "-crf", "18", "-preset", "veryfast", "-pix_fmt", "yuv420p");
args.push(...(saida.toLowerCase().endsWith(".wav") ? [] : ["-c:a", "aac", "-b:a", "192k"]), saida);
const r = spawnSync("ffmpeg", args, { encoding: "utf8" });
if (r.status !== 0) { console.error(r.stderr.split("\n").slice(-15).join("\n")); process.exit(1); }

const final = trechos.reduce((s, [x, y]) => s + (y - x), 0);
fs.writeFileSync(saida + ".cortes.json", JSON.stringify({ entrada, duracao_original: +duracao.toFixed(2), duracao_final: +final.toFixed(2), pausa, folga, limiar, trechos }, null, 1));
console.log(JSON.stringify({ saida, duracao_original: +duracao.toFixed(2), duracao_final: +final.toFixed(2), pausas_tiradas: silencios.length }));
