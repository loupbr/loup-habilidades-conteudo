---
name: automacao-conteudo
description: Entrada da automação de conteúdo da Loup. Use na primeira conversa sobre o site (montar a linha editorial), para fazer a primeira matéria em rascunho, para criar a tarefa agendada e em toda rodada agendada de conteúdo.
---

# Automação de conteúdo (entrada)

Esta é a porta de entrada do pacote. Ela organiza o trabalho em três momentos e chama as outras habilidades na ordem certa.

1. **Primeira vez**: montar a linha editorial do site e propor 5 pautas.
2. **Primeira matéria**: escrever uma matéria e salvar como RASCUNHO no site.
3. **Rotina**: criar a tarefa agendada e, a cada rodada, seguir o roteiro da seção 4.

Tudo roda na **aba Code** do aplicativo do Claude, com a pasta do site aberta. O instalador da Loup cria essa pasta (`LOUP/<site>`, dentro da pasta do usuário) com um `CLAUDE.md` que diz o endereço do site, o painel e onde fica cada coisa. Um site = uma pasta: os arquivos da automação de conteúdo ficam em `conteudo/`, a identidade visual em `marca/` e os vídeos em `video/`. O Chat comum não usa estas habilidades nem roda tarefas agendadas.

## Regras que nunca mudam

- **Senha**: o próprio cliente digita usuário e senha do painel do site no navegador do Claude. Nunca peça, nunca aceite e nunca grave senha, senha de aplicação ou token na conversa ou em arquivo. Se o cliente colar uma senha, avise que não deve e não use.
- **Sem fonte, sem matéria.** Fonte confiável e citada no texto, com link. Rede social nunca é fonte única.
- **Sem licença, sem imagem.** Só foto oficial de divulgação ou de licença livre, com a fonte na legenda. Nunca imagem gerada por IA de pessoa real. Sem imagem com licença, a matéria sai sem imagem (ou com a imagem padrão do site).
- **Não copiar** texto de outro site. Só citação curta, entre aspas, com link.
- **Sempre rascunho** (mesmo no modo publicar) quando o assunto for: política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade.
- **Quantidade**: padrão 1 matéria por dia útil; no máximo 3 por dia. Conteúdo demais e parecido faz o Google deixar páginas fora do índice.
- **Não repetir assunto** já publicado nos últimos 90 dias (ver `conteudo/publicadas.md`).
- Na dúvida, salva como rascunho e explica ao cliente o porquê.

## 1. Primeira vez: montar a linha editorial

Confira se existe `conteudo/linha-editorial.md` na pasta do site (a pasta de trabalho aberta). Se existir, leia e pule para a seção 2 ou 4. Se não existir:

1. Leia o endereço do site no `CLAUDE.md` da pasta. Só pergunte se não houver `CLAUDE.md` com o endereço (instalação feita sem o instalador da Loup).
2. Leia o site sem login, com leveza (poucas páginas, sem pressa): a página inicial, as últimas matérias e as categorias. A lista pública costuma estar em `https://seusite.com.br/wp-json/wp/v2/categories?per_page=100` e `.../wp-json/wp/v2/posts?per_page=20`. Se a REST estiver fechada, leia o menu e as páginas de categoria.
3. Descubra o plugin de SEO e os de redes com a habilidade `plugins-do-site-deteccao`.
4. Classifique o **tipo de site**:
   - **Portal de notícia** (cobre o que acontece numa cidade, região ou tema): a pauta nasce do Google Trends e de fontes oficiais (`pauta-trends-ganho-de-informacao`).
   - **Site de empresa** (serviço, produto, B2B, profissional liberal): a pauta nasce das perguntas do cliente final e da palavra-chave com volume (`pesquisa-palavra-chave-duas-colunas`). O modelo de Trends de portal **não serve** para site de empresa.
5. Pergunte ao cliente, em uma mensagem só, o que a leitura do site não respondeu: público, cidade ou região, tom, fontes que ele prefere, fontes proibidas, concorrentes que não podem ser citados, quantas matérias por dia (padrão 1) e o modo (rascunho para aprovar, que é o padrão, ou publicar direto nos temas não sensíveis).
6. Grave `conteudo/linha-editorial.md` com o modelo abaixo e mostre ao cliente para ele conferir.
7. Crie `conteudo/publicadas.md` (vazio, só com o cabeçalho) e, se o site já tem matérias, registre as últimas 20 (título e link) para o controle de repetição.
   Com o tempo, `conteudo/` ganha mais dois arquivos de apoio: `fontes-reprovadas.md` (fontes que falharam e por quê, ver `fonte-primaria-dados-abertos-br`) e `imagens-aprovadas.md` (imagens com licença já conferida, ver `imagem-licenca-verificada`).
8. Proponha **5 pautas** (com a habilidade de pauta do tipo de site), cada uma com: título provisório, pergunta que a matéria responde, fonte principal e por que traz informação nova. Não publique nada.

### Modelo da linha editorial

```markdown
# Linha editorial: <nome do site>

- Endereço: https://seusite.com.br
- Tipo de site: portal de notícia | site de empresa
- Assuntos (o que cobre):
- Assuntos fora (o que não cobre):
- Público:
- Cidade / região:
- Tom: (ex.: direto e informativo; próximo; técnico)
- Categorias do site (nome exato): 
- Plugin de SEO: lb-seo | Yoast | Rank Math | nenhum
- Redes ligadas ao site (sai sozinho do site?):
- Fontes preferidas:
- Fontes proibidas:
- Concorrentes que não podem ser citados:
- Quantidade: 1 por dia útil (máximo 3 por dia)
- Modo: rascunho | publicar (temas sensíveis sempre rascunho)
- Autor no site (nome de usuário que assina):
- Imagem padrão do site (quando não houver imagem com licença):
- Atualizada em: AAAA-MM-DD
```

### Modelo do registro de publicadas

```markdown
# Matérias feitas pela automação

| Data | Título | Palavra-chave | Situação (rascunho/publicada) | Link | Fontes |
|---|---|---|---|---|---|
```

## 2. Primeira matéria (rascunho)

Com a pauta aprovada pelo cliente, siga o roteiro da seção 4, com duas diferenças: o modo é sempre **rascunho**, e no fim mande ao cliente o link do rascunho no painel para ele conferir. Pergunte o que ele mudaria; se for questão de gosto (tom, tamanho, tipo de pauta), atualize a linha editorial.

Para entrar no painel: abra o navegador do Claude em `https://seusite.com.br/wp-admin` e peça ao cliente para digitar usuário e senha ali mesmo. Espere ele dizer que entrou.

## 3. Criar a tarefa agendada

Só depois de o cliente aprovar o primeiro rascunho. Crie a tarefa pelo recurso de tarefas agendadas do Claude (aba Code, em Agendadas; ou a ferramenta de agendamento, se estiver disponível), com:

- **Quando**: o que o cliente pediu; padrão de segunda a sexta às 7h.
- **Pasta**: a mesma pasta do site (`LOUP/<site>`).
- **Texto da tarefa**: "Use a habilidade automacao-conteudo e faça a rodada de hoje seguindo a linha editorial em conteudo/linha-editorial.md: uma matéria (ou a quantidade da linha editorial), em rascunho salvo o que a linha editorial permitir, com fonte citada e imagem com licença. No fim, registre em conteudo/publicadas.md e me diga o que foi feito."

Avise o cliente: o computador precisa estar ligado e o Claude aberto no horário; a sessão do painel no navegador do Claude precisa continuar ativa (se cair, a rodada para e pede para ele entrar de novo); ele pausa ou muda o horário em Agendadas.

## 4. Roteiro de uma rodada

1. **Ler** `conteudo/linha-editorial.md` e `conteudo/publicadas.md`. Contar quantas matérias já saíram hoje: chegou na quantidade do dia, encerra com o relatório.
2. **Pauta**: `pauta-trends-ganho-de-informacao` (portal de notícia) ou `pesquisa-palavra-chave-duas-colunas` (site de empresa). Lista curta de candidatas dentro dos assuntos da linha editorial.
3. **Portão**: `controle-volume-rodada`. Descarta o repetido (90 dias), o que não traz informação nova e o que está fora da linha editorial. Nenhuma candidata passou? Encerra sem escrever e diz por quê. Isso é um resultado bom, não uma falha.
4. **Apuração**: `fonte-primaria-dados-abertos-br` e as fontes preferidas da linha editorial. Guarda os links usados. Sem fonte confiável, volta ao passo 2 ou encerra.
5. **Texto**: `materia-com-pergunta`. De 600 a 1.200 palavras, tese no primeiro parágrafo, seção de serviço (o que o leitor faz com isso), links para 2 matérias do próprio site e 2 a 3 fontes externas.
6. **Imagem**: `imagem-licenca-verificada`. Sem licença, sem imagem.
7. **SEO**: a habilidade do plugin da linha editorial (`lb-seo-otimizacao-post`, `yoast-otimizacao-post` ou `rank-math-otimizacao-post`).
8. **Conferência**: `publicacao-checklist`.
9. **Salvar no site**: `wordpress-rest-navegador`, em rascunho (ou publicado, se a linha editorial permitir e o tema não for sensível).
10. **Registrar** a linha em `conteudo/publicadas.md`.
11. **Relatório** ao cliente, curto: o que saiu (título, situação, link), as fontes, o que foi descartado e por quê, e o que ele precisa fazer (revisar rascunho, entrar de novo no painel etc.).

## Quando parar e avisar

- O painel pediu login de novo ou deu erro de permissão: pare e peça ao cliente para entrar.
- Duas tentativas seguidas de salvar deram erro: pare a rodada e descreva o erro (sem senha).
- O site respondeu "403", "acesso negado" ou uma página de bloqueio: pare na hora, não tente de novo. Avise o cliente para falar com quem cuida do site.
- O cliente pediu algo fora destes limites (publicar direto tema sensível, usar imagem sem licença, copiar texto): explique o limite e ofereça o caminho seguro.
