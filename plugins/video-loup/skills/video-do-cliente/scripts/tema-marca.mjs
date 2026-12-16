#!/usr/bin/env node
// Leva a marca do cliente para o projeto de vídeo: lê marca/marca.json e gera <projeto>/assets/marca.css
// (variáveis de cor e fonte para as cenas do HyperFrames) e copia logos e fontes para <projeto>/assets/marca/.
// Uso: node tema-marca.mjs <pasta-do-site>/marca/marca.json <pasta-do-video>/02-projeto
// Formato do marca.json: ver a habilidade marca-do-cliente.
import fs from "node:fs";
import path from "node:path";

const [arqMarca, projeto] = process.argv.slice(2);
if (!arqMarca || !projeto) { console.error("Uso: node tema-marca.mjs marca/marca.json <video>/02-projeto"); process.exit(1); }
if (!fs.existsSync(arqMarca)) { console.error(`Não achei ${arqMarca}. Use a habilidade marca-do-cliente para montar.`); process.exit(1); }
const m = JSON.parse(fs.readFileSync(arqMarca, "utf8"));
const dirMarca = path.dirname(arqMarca);
const hex = /^#[0-9a-fA-F]{6}$/;

const faltas = [];
for (const c of ["primaria", "fundo", "texto"]) if (!hex.test(m.cores?.[c] || "")) faltas.push(`cores.${c}`);
if (!m.fontes?.titulo) faltas.push("fontes.titulo");
if (!m.logos?.claro && !m.logos?.escuro) faltas.push("logos.claro ou logos.escuro");
if (faltas.length) { console.error("marca.json incompleto: " + faltas.join(", ")); process.exit(1); }

const destino = path.join(projeto, "assets", "marca");
fs.mkdirSync(destino, { recursive: true });
const copiar = (rel) => {
  if (!rel) return null;
  const orig = path.join(dirMarca, rel);
  if (!fs.existsSync(orig)) { console.error(`Arquivo da marca não existe: ${orig}`); process.exit(1); }
  const nome = path.basename(rel);
  fs.copyFileSync(orig, path.join(destino, nome));
  return `marca/${nome}`;
};
const logos = { claro: copiar(m.logos.claro), escuro: copiar(m.logos.escuro), simbolo: copiar(m.logos.simbolo) };

let faces = "";
for (const f of m.fontes.arquivos || []) {
  const rel = copiar(f.arquivo);
  const fmt = /\.woff2$/i.test(rel) ? "woff2" : /\.woff$/i.test(rel) ? "woff" : /\.otf$/i.test(rel) ? "opentype" : "truetype";
  faces += `@font-face { font-family: "${f.familia}"; src: url("${rel}") format("${fmt}"); font-weight: ${f.peso || 400}; font-style: ${f.estilo || "normal"}; }\n`;
}

const c = m.cores;
const css = `/* Gerado por tema-marca.mjs a partir de ${path.basename(arqMarca)} (${m.nome || ""}). Não editar à mão: mude o marca.json e gere de novo. */
${faces}:root {
  --marca-primaria: ${c.primaria};
  --marca-secundaria: ${c.secundaria || c.primaria};
  --marca-destaque: ${c.destaque || c.secundaria || c.primaria};
  --marca-fundo: ${c.fundo};
  --marca-texto: ${c.texto};
  --marca-texto-sobre-primaria: ${c.texto_sobre_primaria || "#FFFFFF"};
  --marca-fonte-titulo: "${m.fontes.titulo}", system-ui, sans-serif;
  --marca-fonte-texto: "${m.fontes.texto || m.fontes.titulo}", system-ui, sans-serif;
  --marca-canto: ${m.canto || "12px"};
}
`;
fs.writeFileSync(path.join(projeto, "assets", "marca.css"), css);
fs.writeFileSync(path.join(projeto, "assets", "marca.json"), JSON.stringify({ ...m, logos }, null, 2));
console.log(JSON.stringify({ css: path.join(projeto, "assets", "marca.css"), logos }));
