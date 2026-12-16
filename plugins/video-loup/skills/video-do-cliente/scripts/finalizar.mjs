#!/usr/bin/env node
// Fecha a entrega: som no volume certo para redes (-15 LUFS), cópia em 04-final com o nome certo,
// legenda .srt ao lado (mesmo nome) e capa .jpg tirada de um quadro.
// Uso: node finalizar.mjs <render.mp4> <pasta-04-final> <nome-base> [--srt legenda.srt] [--capa-em 1.0]
// Exemplo de nome-base: 2026-12-20-promocao-de-natal-9x16
import { spawnSync } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const a = process.argv.slice(2);
const opt = (n, d) => { const i = a.indexOf(n); return i >= 0 ? a.splice(i, 2)[1] : d; };
const srt = opt("--srt", null), capaEm = opt("--capa-em", "1.0");
const [render, pastaFinal, nome] = a;
if (!render || !pastaFinal || !nome) { console.error("Uso: node finalizar.mjs <render.mp4> <04-final> <nome-base>"); process.exit(1); }
fs.mkdirSync(pastaFinal, { recursive: true });
const mp4 = path.join(pastaFinal, nome + ".mp4");

const run = (args) => { const r = spawnSync("ffmpeg", ["-hide_banner", "-y", ...args], { encoding: "utf8" }); if (r.status !== 0) { console.error(r.stderr.split("\n").slice(-12).join("\n")); process.exit(1); } return r; };
const temSom = spawnSync("ffprobe", ["-v", "error", "-select_streams", "a", "-show_entries", "stream=index", "-of", "csv=p=0", render], { encoding: "utf8" }).stdout.trim() !== "";
if (temSom) run(["-i", render, "-c:v", "copy", "-af", "loudnorm=I=-15:TP=-1.5:LRA=11", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", mp4]);
else run(["-i", render, "-c", "copy", "-movflags", "+faststart", mp4]);
if (srt) fs.copyFileSync(srt, path.join(pastaFinal, nome + ".srt"));
run(["-ss", String(capaEm), "-i", mp4, "-frames:v", "1", "-q:v", "2", path.join(pastaFinal, nome + "-capa.jpg")]);

const dur = spawnSync("ffprobe", ["-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", mp4], { encoding: "utf8" }).stdout.trim();
console.log(JSON.stringify({ video: path.resolve(mp4), legenda: srt ? path.resolve(pastaFinal, nome + ".srt") : null, capa: path.resolve(pastaFinal, nome + "-capa.jpg"), duracao_s: +(+dur).toFixed(2), som_normalizado: temSom }));
