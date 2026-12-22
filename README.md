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

Para o vídeo, também: FFmpeg, Node.js, uv e `npx -y hyperframes@latest skills`. Para atualizar depois, veja a seção abaixo.

## Atualizar em outro cliente

**Sozinho, todo dia.** Desde a versão 1.5.1, o instalador agenda uma atualização diária às 07:43: a tarefa "Loup - atualizar habilidades" no Windows e `br.com.loupbr.atualizar` no Mac. Ela atualiza só os pacotes desta loja (`conteudo-loup` e `video-loup`, se estiverem instalados), não mexe em outro plugin e não usa senha. O registro fica em `LOUP/.loup/atualizacao.log`, na sua pasta de usuário. Quem instalou antes da 1.5.1 ganha a atualização diária rodando o instalador de novo, com o mesmo comando de "Instalar com um comando".

**Na mão, a qualquer hora** (PowerShell no Windows ou Terminal no Mac):

```
claude plugin marketplace update loup-habilidades-conteudo
claude plugin update conteudo-loup@loup-habilidades-conteudo
claude plugin update video-loup@loup-habilidades-conteudo
```

O terceiro comando só serve para quem usa o vídeo. Depois de atualizar, feche e abra o Claude de novo.

**Conferir a versão:** `claude plugin list`. Toda rodada de conteúdo também escreve no relatório `Pacote conteudo-loup X, regras Y` e avisa quando há versão nova.

## Antes de agendar: preparar o computador

A automação só é automática se ninguém precisar clicar em "permitir" nem entrar de novo nas contas. Escreva `preparar o computador` na pasta do site, e o Claude guia:

- **Chrome do cliente**, num perfil só da empresa, com a extensão Claude in Chrome. Lá ficam logados o painel do site (com "Lembrar-me"), o Gmail, o Google Analytics, o Search Console e o Trends. No aplicativo do Claude, `/chrome` com o Chrome como padrão.
- **Contas que não deslogam**: o Chrome não apaga os dados dos sites ao fechar, sem janela anônima, uma conta Google por perfil.
- **Sessão longa do painel**: com o LB Núcleo 0.19.0 ou mais novo, o usuário da automação fica logado 60 dias (em vez de 14), entrando uma vez com "Lembrar-me".
- **Permissões**: o instalador grava `.claude/settings.json` na pasta do site, só com o que a automação usa. Cada tarefa agendada roda no modo **Automático** e passa por um "Executar agora" antes de valer.
- **Computador acordado** nos horários da automação.

As rodadas agendadas não fazem perguntas: na dúvida, salvam em rascunho e explicam no relatório.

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
| `validar matérias` | Confere as matérias publicadas nas últimas 48 horas (fatos e números nas fontes, links, SEO, crédito da imagem) e corrige direto no site. Assunto sensível publicado fica publicado se passar nas proteções (sem nome de menor, sem dado pessoal, imagem revisada, linguagem que não acusa); se não passar, ou se o cliente ligou "assunto sensível em rascunho", volta para rascunho, com aviso. Tudo fica em `conteudo/validacao.md`. |
| `agendar validação` | Cria a tarefa diária de validação (duas vezes por dia). |

Quando o Claude abrir o painel do site no navegador dele, **você mesmo** digita usuário e senha. Nunca mande senha pela conversa. Os agendamentos só rodam com o computador ligado e o Claude aberto.

## Usar: redes sociais

Com o plugin de redes no site (LB Social), escreva `redes sociais` para ver a situação de cada rede e `conectar <rede>` para ligar uma de cada vez (Facebook e Instagram, Threads, Bluesky, Telegram, X, LinkedIn, Pinterest, Mastodon, Google Meu Negócio, Buffer). O Claude abre cada passo no seu Chrome; senhas e chaves você mesmo digita no campo do plugin. No fim, o teste de conexão confirma, e `conteudo/redes.md` guarda a situação.

## Usar: vídeo

1. Baixe o zip da identidade no Portal do Cliente da Loup (item Vídeos › "Baixar a identidade", ou Identidade visual › Baixar tudo) e coloque o `.zip` na pasta `marca/` do site. Escreva: "monte a marca com os arquivos em marca/ e faça o primeiro vídeo com ela". O Claude descompacta, monta o `marca.json` e pede o seu ok.
2. Escreva `novo vídeo` e diga o assunto e para onde vai (Reels, YouTube...). Se quiser, ele escreve o roteiro e o teleprompter.
3. Mande a gravação. O Claude tira as pausas, transcreve, monta com a sua marca, renderiza e entrega em `04-final`.

## O que vem nos pacotes

| Habilidade | Para quê |
|---|---|
| `automacao-conteudo` | Entrada do conteúdo: matéria avulsa e roteiro de cada rodada (geral ou de uma frente) |
| `configurar-editorias` | A sequência de configuração: tipo de site, editorias, mapa da região, frentes, preparo do computador, teste, agendamentos e revisão |
| `redes-do-site` | Cria, liga e valida as redes sociais do site, uma por vez, pelo Chrome |
| `validar-materias` | Segunda leitura das matérias publicadas nas últimas 48 horas, de qualquer origem: confere e corrige sozinha no site |
| `pauta-trends-ganho-de-informacao` | Pauta de portal de notícia a partir do Google Trends, com ângulo local e ganho de informação |
| `pesquisa-palavra-chave-duas-colunas` | Pauta de site de empresa pela palavra-chave com volume e tendência |
| `controle-volume-rodada` | Portão de qualidade, sem repetir assunto, e relatório da rodada |
| `materia-com-pergunta` | Estrutura do texto: pergunta, leitor, tese no início e seção de serviço |
| `fonte-primaria-dados-abertos-br` | Apuração em dados abertos brasileiros e fontes oficiais |
| `imagem-licenca-verificada` | Imagem oficial ou de licença livre, com a fonte na legenda |
| `publicacao-checklist` | Conferência final antes de salvar |
| `tabela-e-grafico` | Tabela e gráfico já formatados no texto, nas cores do site (`conteudo/marca.json`) |
| `plugins-do-site-deteccao` | Descobre o plugin de SEO e de redes do site |
| `lb-seo-otimizacao-post`, `yoast-otimizacao-post`, `rank-math-otimizacao-post` | SEO do post conforme o plugin do site |
| `wordpress-rest-navegador` | Salva o post no WordPress pelo navegador do Claude |
| `video-do-cliente` | Entrada do vídeo: pasta, roteiro, corte de pausas, transcrição, montagem com a marca, render e entrega |
| `marca-do-cliente` | Monta e confere o `marca/marca.json` a partir do zip da identidade baixado do portal |
| `youtube-do-cliente` | Cria o canal, liga o envio pela API do YouTube (uma vez) e sobe os vídeos prontos como privados |

## Limites (valem sempre)

- Sem fonte confiável, não escreve. Sem licença, não usa imagem nem música. Nunca imagem gerada por IA de pessoa real.
- Logo nunca é redesenhado nem gerado por IA.
- Política, eleição, saúde, justiça, finanças, acidentes e menores de idade: publicam direto, com as proteções (sem nome de menor, sem dado pessoal exposto, imagem revisada, linguagem que não acusa). O cliente pode ligar a opção "Assunto sensível em rascunho" para receber essas matérias em rascunho. Matéria que falha numa proteção sem correção volta para rascunho e avisa.
- A validação corrige o que é erro (fato, número, link, SEO, crédito), sempre com fonte, e registra o antes e o depois. Não despublica nem apaga matéria.
- Toda matéria sai com 3 a 5 tags ligadas ao assunto (pessoas, lugares, temas); sem tag, não publica. Toda matéria leva de 2 a 4 links internos em palavras do próprio texto, para matérias publicadas do mesmo site (sem relacionada, sem link). Toda matéria sai com dois títulos diferentes: o do leitor, frase de notícia com sujeito e verbo (sem "Tema: complemento" nem "Vídeo:"), e o do Google, que começa pela palavra-chave e tem até ~60 caracteres. As regras editoriais completas estão em `plugins/conteudo-loup/regras-editoriais.md`.
- Padrão de 1 matéria por dia útil, no máximo 3 por dia.
- Nada vai para o público sem o seu ok.

## Ajuda

Clientes da Loup Brasil: abram um chamado pelo Portal do Cliente.
