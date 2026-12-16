#!/usr/bin/env node
// Cria a pasta de um vídeo novo no padrão da Loup, dentro de video/ da pasta do site.
// Uso: node novo-video.mjs "assunto do vídeo" [--data AAAA-MM-DD]
// Resultado: video/<data>-<assunto>/{00-roteiro,01-bruto,02-projeto,03-render,04-final} e ESTADO.md.
import fs from "node:fs";
import path from "node:path";

const args = process.argv.slice(2);
const iData = args.indexOf("--data");
const data = iData >= 0 ? args.splice(iData, 2)[1] : new Date().toISOString().slice(0, 10);
const assunto = args.join(" ").trim();
if (!assunto) { console.error("Uso: node novo-video.mjs \"assunto do vídeo\""); process.exit(1); }
if (!/^\d{4}-\d{2}-\d{2}$/.test(data)) { console.error("Data no formato AAAA-MM-DD."); process.exit(1); }

const slug = assunto.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase()
  .replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "").slice(0, 50) || "video";
const raiz = fs.existsSync("video") ? "video" : (fs.mkdirSync("video", { recursive: true }), "video");
let pasta = path.join(raiz, `${data}-${slug}`);
for (let n = 2; fs.existsSync(pasta); n++) pasta = path.join(raiz, `${data}-${slug}-${n}`);

for (const p of ["00-roteiro", "01-bruto", "02-projeto", "03-render", "04-final"]) fs.mkdirSync(path.join(pasta, p), { recursive: true });
fs.writeFileSync(path.join(pasta, "ESTADO.md"), `# ${assunto}

- Criado em: ${data}
- Formatos: (ex.: 9:16 para Reels/Shorts, 16:9 para YouTube)
- Marca usada: marca/marca.json (versão:)
- Etapa: 1 de 7 (roteiro)

## Etapas
1. [ ] Roteiro em 00-roteiro (e teleprompter, se o cliente for gravar)
2. [ ] Gravação do cliente em 01-bruto (nunca alterar)
3. [ ] Transcrição e pausas tiradas (02-projeto/edit)
4. [ ] Montagem com a marca (02-projeto)
5. [ ] Render conferido (03-render)
6. [ ] Final, legenda e capa em 04-final
7. [ ] Ok do cliente

## Anotações
`);
console.log(pasta);
