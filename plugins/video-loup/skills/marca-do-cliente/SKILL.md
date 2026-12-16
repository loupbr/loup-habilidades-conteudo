---
name: marca-do-cliente
description: Monta e confere o marca/marca.json do site (cores, fontes e logos) a partir do pacote de identidade visual que o cliente baixou do Portal da Loup. Use antes do primeiro vídeo, quando a marca mudar, ou quando faltar marca/marca.json.
---

# Marca do cliente

Todo vídeo (e toda peça) usa a marca só por um arquivo: `marca/marca.json`, na pasta do site. Esta habilidade monta esse arquivo a partir do que o cliente colocou em `marca/` e confere se está certo. Ela **não cria** marca: só organiza a que existe.

## 1. O que precisa estar em `marca/`

O caminho mais simples é o **zip da identidade**: no Portal do Cliente da Loup › **Identidade visual** › **Baixar tudo (.zip)** (ou o botão "Baixar a identidade" no item Vídeos). O zip traz uma pasta por peça e o arquivo `LEIA-PARA-O-CLAUDE.txt`.

1. O cliente coloca o `.zip` (do jeito que baixou) dentro da pasta `marca/` do site e escreve: "monte a marca com os arquivos em marca/".
2. Descompacte o zip dentro de `marca/`, sem apagar o que já estava lá:
   - Windows: `powershell -NoProfile -Command "Expand-Archive -LiteralPath 'marca/<arquivo>.zip' -DestinationPath 'marca/identidade' -Force"`;
   - Mac: `unzip -o "marca/<arquivo>.zip" -d marca/identidade`.

   Depois, mova o `.zip` para `marca/baixados/`, para não descompactar de novo.
3. Leia o `LEIA-PARA-O-CLAUDE.txt` e procure, em todas as subpastas:
   - `tokens.json`, `cores` ou a ficha de cores;
   - os logos. No pacote da Loup, `-branco` ou `-negativo` no nome é o logo para fundo escuro, e o outro é para fundo claro. SVG de preferência; PNG com fundo transparente serve;
   - o símbolo, se houver (só o ícone, sem o nome);
   - as fontes (`.ttf`, `.otf`, `.woff2`), se não forem do Google Fonts;
   - o manual da marca (PDF), para cores e fontes quando não houver `tokens.json`.

Sem o zip, os arquivos soltos em `marca/` também servem (os mesmos itens acima).

Sem identidade no portal: use o logo que está no site (cabeçalho) e as cores do site, e avise que é provisório até a Loup fechar a identidade.

## 2. Montar o `marca.json`

Leia o que houver (o `tokens.json` primeiro; depois o manual; por último o site) e grave:

```json
{
  "nome": "Nome da marca",
  "versao": "1 (AAAA-MM-DD)",
  "cores": {
    "primaria": "#RRGGBB",
    "secundaria": "#RRGGBB",
    "destaque": "#RRGGBB",
    "fundo": "#RRGGBB",
    "texto": "#RRGGBB",
    "texto_sobre_primaria": "#FFFFFF"
  },
  "fontes": {
    "titulo": "Nome da família",
    "texto": "Nome da família",
    "arquivos": [ { "familia": "Nome da família", "arquivo": "fontes/arquivo.woff2", "peso": 700 } ]
  },
  "logos": { "claro": "logo-claro.svg", "escuro": "logo-escuro.svg", "simbolo": "simbolo.svg" },
  "canto": "12px",
  "chamado_final": "Fale com a gente pelo WhatsApp",
  "tom": "direto, próximo"
}
```

- Caminhos são relativos à pasta `marca/`. `logos.claro` é o logo para usar **sobre fundo claro**; `logos.escuro`, **sobre fundo escuro** (em geral, a versão branca).
- Cores sempre em `#RRGGBB`, copiadas da fonte, nunca "parecidas".
- Fonte do Google Fonts: pode ficar sem `arquivos`, mas baixe os `.woff2` para `marca/fontes/` se o vídeo vai ser renderizado sem internet.

## 3. Conferir

1. Contraste: `texto` sobre `fundo` e `texto_sobre_primaria` sobre `primaria` precisam ser bem legíveis (razão de pelo menos 4,5:1). Se não forem, avise e proponha o par legível com as cores da própria marca.
2. Rode `node <scripts-da-habilidade-video-do-cliente>/tema-marca.mjs marca/marca.json <uma pasta de teste>` para ver se nada falta.
3. Mostre ao cliente um resumo (cores com o nome, fontes, quais logos) e peça o ok. Grave a data em `versao`.
4. Se o cliente pediu "e faça o primeiro vídeo com ela", siga direto para a habilidade `video-do-cliente` (vídeo novo), já com este `marca.json`.

## Regras

- Logo nunca é redesenhado, recolorido à mão, vetorizado por IA nem gerado por IA. Faltou uma versão (por exemplo, a branca): peça à Loup pelo portal.
- Mudou a marca: suba a `versao`; vídeos já entregues não mudam, os novos usam a versão nova (anote a versão no `ESTADO.md` de cada vídeo).
