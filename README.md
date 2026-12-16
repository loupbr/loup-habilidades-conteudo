# Habilidades da Loup Brasil

Pacotes de habilidades para o **Claude Code** (aba Code do aplicativo do Claude), para o site do cliente:

- **`conteudo-loup`**: mantém um site WordPress com conteúdo novo, apurado e otimizado. Monta a linha editorial, escolhe a pauta, apura em fonte primária, escreve, escolhe imagem com licença, cuida do SEO e salva como **rascunho** para você aprovar.
- **`video-loup`**: edita vídeo no seu computador com programas grátis e a marca do site. Você grava (só a voz ou você falando) e recebe o vídeo com título, legenda, logo, som no volume das redes e capa.

Feito pela [Loup Brasil](https://loupbr.com) para os sites dos seus clientes.

## Instalar com um comando (já ligado ao seu site)

O instalador põe o que falta, instala os pacotes escolhidos e cria a pasta do site (`LOUP/<site>`, na sua pasta de usuário) com um `CLAUDE.md` que já diz o endereço do site e onde fica cada coisa. Pode rodar de novo: só instala o que falta, atualiza os pacotes e nunca apaga trabalho. Não pede senha.

Módulos: `conteudo`, `video` ou `conteudo,video`. Troque `seusite.com.br` pelo seu site.

Windows (PowerShell):

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.ps1))) -Site seusite.com.br -Modulos conteudo,video
```

Mac (Terminal):

```bash
curl -fsSL https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.sh | bash -s -- seusite.com.br conteudo,video
```

O que cada módulo instala (tudo grátis):

| Módulo | Programas | Pacotes |
|---|---|---|
| base (sempre) | Git (o Claude Code usa no Windows; no Mac vem com as ferramentas da Apple) e Claude Code | |
| `conteudo` | | `conteudo-loup` |
| `video` | FFmpeg, Node.js e uv (Windows pelo winget; Mac pelo Homebrew) | `video-loup` e as habilidades do [HyperFrames](https://github.com/heygen-com/hyperframes) (Apache-2.0) |

No fim, abra o aplicativo do Claude, clique em **Code**, escolha a pasta que o instalador mostrou e escreva `começar` (conteúdo) ou `novo vídeo`.

## A pasta do site

```
LOUP/<site>/
  CLAUDE.md     o que o Claude precisa saber (refeito pelo instalador)
  NOTAS.md      suas anotações
  marca/        identidade visual: logos, fontes e marca.json
  conteudo/     linha editorial, matérias feitas, fontes e imagens aprovadas
  video/<aaaa-mm-dd-assunto>/
    00-roteiro  roteiro e teleprompter
    01-bruto    o que você gravou (nunca é alterado)
    02-projeto  cortes, transcrição e cenas
    03-render   versões para conferir
    04-final    vídeo, legenda (.srt), capa e texto para publicar
```

Quem instalou a versão 1.1 (pasta `LOUP-Conteudo/<site>`): o instalador traz os arquivos para `LOUP/<site>/conteudo` sozinho.

## Instalar à mão

Precisa do Claude Code instalado (no Windows, também do Git). No Terminal (Mac) ou no PowerShell (Windows):

```
claude plugin marketplace add loupbr/loup-habilidades-conteudo
claude plugin install conteudo-loup@loup-habilidades-conteudo
claude plugin install video-loup@loup-habilidades-conteudo
claude plugin list
```

Para o vídeo, também: FFmpeg, Node.js, uv e `npx -y hyperframes@latest skills`. Para atualizar depois: `claude plugin marketplace update loup-habilidades-conteudo`.

## Usar: conteúdo

A automação é dividida em **frentes**: cada frente é uma editoria do site com foco, fontes e horário próprios (ex.: política da cidade, educação e concursos, guia de compra de uma categoria da loja). A configuração é uma sequência de comandos, escritos na aba **Code** com a pasta do site aberta:

| Comando | O que acontece |
|---|---|
| `começar` | O Claude lê o site: tipo (portal regional, portal de nicho, loja, empresa de serviços), editorias que já existem, região e plugins. Depois faz as perguntas que faltam, numa mensagem só. |
| `mapa da região` | Monta o mapa do seu estado e da sua cidade pelas fontes oficiais: bancada, assembleia, prefeitura, câmara, órgãos, diários oficiais, festas, clubes. |
| `propor frentes` | Mostra a tabela de frentes com foco, fontes, horário e quantidade. Você aprova, corta ou muda. |
| `montar frentes` | Escreve as instruções e o radar de cada frente aprovada. |
| `testar frente <nome>` | Faz uma rodada de verdade, em rascunho, para você conferir. |
| `agendar frentes` | Cria um agendamento por frente aprovada. |
| `revisar frentes` | Depois de 2 semanas: corta horário vazio, ajusta e sugere frente nova. |

Quando o Claude abrir o painel do site no navegador dele, **você mesmo** digita usuário e senha. Nunca mande senha pela conversa. Os agendamentos só rodam com o computador ligado e o Claude aberto.

## Usar: vídeo

1. Coloque a identidade visual em `marca/` (no Portal do Cliente da Loup, em Identidade visual). Na primeira vez, o Claude monta o `marca.json` e pede o seu ok.
2. Escreva `novo vídeo` e diga o assunto e para onde vai (Reels, YouTube...). Se quiser, ele escreve o roteiro e o teleprompter.
3. Mande a gravação. O Claude tira as pausas, transcreve, monta com a sua marca, renderiza e entrega em `04-final`.

## O que vem nos pacotes

| Habilidade | Para quê |
|---|---|
| `automacao-conteudo` | Entrada do conteúdo: matéria avulsa e roteiro de cada rodada (geral ou de uma frente) |
| `configurar-editorias` | A sequência de configuração: tipo de site, editorias, mapa da região, frentes, teste, agendamentos e revisão |
| `pauta-trends-ganho-de-informacao` | Pauta de portal de notícia a partir do Google Trends, com ângulo local e ganho de informação |
| `pesquisa-palavra-chave-duas-colunas` | Pauta de site de empresa pela palavra-chave com volume e tendência |
| `controle-volume-rodada` | Portão de qualidade, sem repetir assunto, e relatório da rodada |
| `materia-com-pergunta` | Estrutura do texto: pergunta, leitor, tese no início e seção de serviço |
| `fonte-primaria-dados-abertos-br` | Apuração em dados abertos brasileiros e fontes oficiais |
| `imagem-licenca-verificada` | Imagem oficial ou de licença livre, com a fonte na legenda |
| `publicacao-checklist` | Conferência final antes de salvar |
| `plugins-do-site-deteccao` | Descobre o plugin de SEO e de redes do site |
| `lb-seo-otimizacao-post`, `yoast-otimizacao-post`, `rank-math-otimizacao-post` | SEO do post conforme o plugin do site |
| `wordpress-rest-navegador` | Salva o post no WordPress pelo navegador do Claude |
| `video-do-cliente` | Entrada do vídeo: pasta, roteiro, corte de pausas, transcrição, montagem com a marca, render e entrega |
| `marca-do-cliente` | Monta e confere o `marca/marca.json` a partir da identidade baixada do portal |

## Limites (valem sempre)

- Sem fonte confiável, não escreve. Sem licença, não usa imagem nem música. Nunca imagem gerada por IA de pessoa real.
- Logo nunca é redesenhado nem gerado por IA.
- Política, eleição, saúde, justiça, finanças, acidentes e menores de idade: sempre rascunho.
- Padrão de 1 matéria por dia útil, no máximo 3 por dia.
- Nada vai para o público sem o seu ok.

## Ajuda

Clientes da Loup Brasil: abram um chamado pelo Portal do Cliente.
