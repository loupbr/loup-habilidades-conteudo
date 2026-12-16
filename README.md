# Habilidades de conteúdo da Loup Brasil

Pacote de habilidades para o **Claude Code** (aba Code do aplicativo do Claude) que ajuda a manter um site WordPress com conteúdo novo, apurado e otimizado: monta a linha editorial do site, escolhe a pauta, apura em fonte primária, escreve a matéria, escolhe imagem com licença, cuida do SEO e salva como **rascunho** para você aprovar.

Feito pela [Loup Brasil](https://loupbr.com) para os sites dos seus clientes.

## Instalar com um comando (já ligado ao seu site)

O instalador põe o que falta (Git no Windows, Claude Code), instala o pacote e cria a pasta do site (`LOUP-Conteudo/<site>`, na sua pasta de usuário) com um `CLAUDE.md` que já diz o endereço do site. Pode rodar de novo: só instala o que falta e atualiza o pacote. Não pede senha.

Windows (PowerShell), trocando `seusite.com.br` pelo seu site:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.ps1))) -Site seusite.com.br
```

Mac (Terminal):

```bash
curl -fsSL https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.sh | bash -s -- seusite.com.br
```

No fim, abra o aplicativo do Claude, clique em **Code**, escolha a pasta que o instalador mostrou e escreva `começar`.

## Instalar à mão

Precisa do Claude Code instalado (no Windows, também do Git). No Terminal (Mac) ou no PowerShell (Windows):

```
claude plugin marketplace add loupbr/loup-habilidades-conteudo
claude plugin install conteudo-loup@loup-habilidades-conteudo
claude plugin list
```

O último comando tem de mostrar `conteudo-loup`. Não precisa de conta no GitHub.

Para atualizar depois:

```
claude plugin marketplace update loup-habilidades-conteudo
```

## Usar

1. Crie uma pasta para o site (por exemplo `LOUP-Conteudo/seusite.com.br`) e abra essa pasta na aba **Code** do aplicativo do Claude. Com o instalador, ela já vem pronta.
2. Peça: "Use as habilidades da Loup para montar a linha editorial do site seusite.com.br e me mostre 5 pautas. Não publique nada ainda."
3. Quando o Claude abrir o painel do site no navegador dele, **você mesmo** digita usuário e senha. Nunca mande senha pela conversa.
4. Aprovou uma pauta? Peça a primeira matéria em rascunho e confira no painel.
5. Gostou? Peça a tarefa agendada (por exemplo, de segunda a sexta às 7h).

A linha editorial e o registro das matérias ficam só no seu computador, na pasta do site.

## O que vem no pacote

| Habilidade | Para quê |
|---|---|
| `automacao-conteudo` | Entrada: linha editorial, primeira matéria, tarefa agendada e roteiro de cada rodada |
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

## Limites (valem sempre)

- Sem fonte confiável, não escreve. Sem licença, não usa imagem. Nunca imagem gerada por IA de pessoa real.
- Política, eleição, saúde, justiça, finanças, acidentes e menores de idade: sempre rascunho.
- Padrão de 1 matéria por dia útil, no máximo 3 por dia.
- Não copia texto de outros sites.

## Ajuda

Clientes da Loup Brasil: abram um chamado pelo Portal do Cliente.
