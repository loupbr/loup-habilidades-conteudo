---
name: video-do-cliente
description: Edição de vídeo da Loup no computador do cliente, com programas grátis e a marca do site. Use quando o cliente disser "novo vídeo", mandar um áudio ou vídeo gravado para editar, pedir roteiro ou teleprompter, legenda, corte de pausas, versão para Reels/Shorts/YouTube, ou perguntar como está um vídeo.
---

# Vídeo do cliente

O cliente grava (só a voz, ou ele falando para a câmera) e o Claude entrega o vídeo pronto, com a marca do site, legenda e capa. Tudo roda no computador dele, com programas grátis: FFmpeg (corte e som), faster-whisper pelo `uv` (transcrição, sem conta e sem internet depois de baixar o modelo) e HyperFrames (cenas em HTML viram vídeo; habilidades `hyperframes`, `hyperframes-cli` e `media-use`, instaladas junto).

Os scripts desta habilidade ficam na pasta `scripts/`, ao lado deste arquivo. Rode-os com o caminho completo, a partir da pasta do site (a pasta de trabalho aberta, que tem o `CLAUDE.md`).

## Regras que nunca mudam

- **`01-bruto` nunca é alterado.** Gravação do cliente entra lá com o nome original renomeado para o padrão (`T1-<assunto>.mp3`, `T2-...`) e não é editada; todo corte gera arquivo novo em `02-projeto`.
- **Marca**: cores, fontes e logos só de `marca/marca.json`. Sem `marca.json`, use antes a habilidade `marca-do-cliente`. Logo nunca é redesenhado, recolorido à mão nem gerado por IA. Pessoa real nunca é gerada por IA.
- **Imagem e música só com licença**: foto do próprio cliente, foto oficial de divulgação ou licença livre (Wikimedia Commons, com crédito). Música só de biblioteca com licença de uso comercial declarada; na dúvida, sem música. Ver `media-use` para o que é grátis.
- **Título de destaque no primeiro quadro**: todo vídeo abre com o assunto escrito em letras grandes, pelo menos 2 segundos, dentro da área segura. Sem ele o vídeo não é entregue.
- **Área segura em vertical (9:16)**: nada importante nos 250 px de cima, nos 400 px de baixo e nos 120 px da direita (botões das redes).
- **Nada vai ao público sozinho**: a entrega é em `04-final`. Para o YouTube, o vídeo sobe pela habilidade `youtube-do-cliente` sempre como **privado** (ou agendado, se o cliente pedir), e o cliente libera.
- **Sem senha, chave ou token** em arquivo ou na conversa.

## 1. Vídeo novo

0. **Marca primeiro**: sem `marca/marca.json`, mas com o zip da identidade (ou os arquivos) em `marca/`, rode antes a habilidade `marca-do-cliente`. Assim o primeiro vídeo já sai com a identidade. Sem nada em `marca/`, peça o zip: Portal do Cliente da Loup › item Vídeos › "Baixar a identidade".
1. Pergunte, em uma mensagem só, o que faltar: assunto, para onde vai (Reels/Shorts/TikTok = 9:16; YouTube/site = 16:9; os dois), duração aproximada e o chamado final (o que a pessoa deve fazer no fim).
2. Crie a pasta: `node <scripts>/novo-video.mjs "<assunto>"`. Ela sai em `video/<aaaa-mm-dd-assunto>/` com `00-roteiro`, `01-bruto`, `02-projeto`, `03-render`, `04-final` e `ESTADO.md`. Anote no `ESTADO.md` os formatos e a versão da marca.
3. Se o cliente ainda vai gravar: escreva o roteiro em `00-roteiro/ROTEIRO.md` (gancho nos 3 primeiros segundos, uma ideia por frase, chamado final) e um teleprompter limpo em `00-roteiro/TELEPROMPTER.txt` (só a fala, uma frase por linha, linha em branco entre blocos, sem colchetes nem títulos). Peça para gravar na horizontal ou vertical conforme o formato, em lugar silencioso, e mandar o arquivo.

## 2. Gravação recebida

1. Copie para `01-bruto` com o nome no padrão (`T1-<assunto>.<ext>`). Diga ao cliente a lista nova.
2. Confira com `ffprobe`: duração, se tem vídeo, se o som não está mudo ou estourado.
3. Tire as pausas longas: `node <scripts>/tirar-pausas.mjs 01-bruto/T1-x.mp4 02-projeto/edit/limpo.mp4` (gravação com ruído: `--limiar -30`; fala rápida: `--pausa 0.35`). Diga quanto tempo saiu.
4. Transcreva o arquivo limpo: `uv run --python 3.12 --with faster-whisper==1.2.1 --with av==16.0.1 python <scripts>/transcrever.py 02-projeto/edit/limpo.mp4 --saida 02-projeto/edit` (gera `palavras.json`, `texto.txt` e `legenda.srt`; a primeira vez baixa o modelo). Áudio difícil: `--modelo medium`.
5. Compare a transcrição com o roteiro, se houver: frase repetida, erro de fala ou trecho faltando vira lista para o cliente decidir (regravar ou cortar). Corte de frase repetida: escolha a melhor tomada pelo tempo das palavras e gere novo arquivo em `02-projeto/edit`, nunca em cima do bruto.
6. Corrija a legenda pelo roteiro (nomes, números, acentos) sem mudar os tempos.

## 3. Montagem com a marca

1. Gere o tema: `node <scripts>/tema-marca.mjs marca/marca.json video/<pasta>/02-projeto`. Ele cria `assets/marca.css` (variáveis `--marca-*`) e copia logos e fontes.
2. Monte o projeto do HyperFrames em `02-projeto`, seguindo a habilidade `hyperframes` (comece por ela; `hyperframes-cli` para os comandos). Use sempre as variáveis de `assets/marca.css` para cor e fonte; nada de cor solta.
3. Estrutura padrão:
   - **Só voz**: cenas que mostram o que a voz diz (título de destaque, números grandes, foto com crédito, lista curta), trocando no tempo das palavras de `palavras.json`.
   - **Pessoa falando**: o vídeo limpo de fundo, com título de destaque no começo, palavras-chave em destaque e o logo discreto num canto.
   - **Sempre**: legenda grande e legível (2 linhas no máximo), logo no fim com o chamado final.
4. Mostre a prévia ao cliente (Studio do HyperFrames) antes do render final, se ele quiser ver.

## 4. Render e entrega

1. Render em `03-render` pelo HyperFrames (`draft` para conferir, qualidade final para entregar). Confira a duração com `ffprobe` e olhe alguns quadros (começo, meio e fim).
2. Finalize: `node <scripts>/finalizar.mjs 03-render/<arquivo>.mp4 video/<pasta>/04-final <aaaa-mm-dd-assunto>-9x16 --srt 02-projeto/edit/legenda.srt`. Sai o `.mp4` com som no volume das redes, o `.srt` com o mesmo nome e a capa `.jpg`.
3. Repita para cada formato pedido (`-9x16`, `-16x9`).
4. Escreva `04-final/PUBLICAR.txt` com o texto pronto para copiar: título, legenda do post com 3 a 5 hashtags, e o chamado final.
5. Atualize o `ESTADO.md` (etapa 6 de 7) e responda ao cliente com o caminho completo de cada arquivo em `04-final`.
6. **YouTube**: se o envio pela API estiver ligado (`youtube-do-cliente`, seção 2), ofereça subir o vídeo 16:9 como privado (seção 3 daquela habilidade). Vídeo curto para as redes (Reels, Shorts, TikTok) segue pelo plugin de redes do site.

## Quando parar e avisar

- Faltou programa (`ffmpeg`, `node`, `uv` ou o HyperFrames não responde): peça para rodar de novo o instalador da Loup (ele só instala o que falta).
- A gravação está muda, cortada ou com ruído que a transcrição não entende: explique e peça nova gravação.
- O cliente pediu música, foto ou logo sem licença, ou pessoa real gerada por IA: explique o limite e ofereça o caminho seguro.
- O computador está lento demais no render: use qualidade `draft` para conferir e deixe o final rodando com o computador sem uso.
