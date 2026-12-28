---
name: automacao-conteudo
description: Entrada da automação de conteúdo da Loup. Use quando o cliente escrever "começar" ou perguntar como funciona, para fazer uma matéria em rascunho e em toda rodada agendada de conteúdo (geral ou de uma frente, como "faça a rodada da frente politica").
---

# Automação de conteúdo (entrada)

Esta é a porta de entrada do pacote. Ela organiza o trabalho em quatro momentos e chama as outras habilidades na ordem certa.

1. **Configuração**: ler o tipo de site, as editorias e a região, fazer as perguntas, propor as **frentes** (editorias com horário próprio), testar e agendar. Quem conduz é a habilidade `configurar-editorias`, numa sequência de comandos (`começar`, `mapa da região`, `propor frentes`, `montar frentes`, `testar frente <nome>`, `agendar frentes`, `revisar frentes`).
2. **Matéria avulsa**: o cliente pede uma matéria; ela sai em RASCUNHO (seção 2).
3. **Rotina**: cada agendamento roda uma frente seguindo o roteiro da seção 4.
4. **Validação**: uma tarefa agendada própria confere as matérias publicadas nas últimas 48 horas, de qualquer origem, e corrige direto no site o que estiver errado. Quem conduz é a habilidade `validar-materias` (comandos `validar matérias` e `agendar validação`).

Tudo roda na **aba Code** do aplicativo do Claude, com a pasta do site aberta. O instalador da Loup cria essa pasta (`LOUP/<site>`, dentro da pasta do usuário) com um `CLAUDE.md` que diz o endereço do site, o painel e onde fica cada coisa. Um site = uma pasta: os arquivos da automação de conteúdo ficam em `conteudo/`, a identidade visual em `marca/` e os vídeos em `video/`. O Chat comum não usa estas habilidades nem roda tarefas agendadas.

## Regras que nunca mudam

- **Rodada agendada não pergunta nada.** Decide pelo padrão da linha editorial e da frente, salva em rascunho o que tiver dúvida, registra a decisão e explica no relatório. Perguntas só na configuração (`configurar-editorias`, etapas 2 e 4). Detalhe em `computador-e-chrome.md`, seção 3.
- **Navegador: o Chrome do cliente** (extensão Claude in Chrome, ferramentas `mcp__claude-in-chrome__*`), no perfil da empresa, onde o painel do site, o Gmail, o Analytics e o Trends já estão logados. O navegador embutido do app só serve de plano B para ler página pública. Preparo do computador: `computador-e-chrome.md`.
- **Senha**: o próprio cliente digita usuário e senha do painel do site no Chrome. Nunca peça, nunca aceite e nunca grave senha, senha de aplicação ou token na conversa ou em arquivo. Se o cliente colar uma senha, avise que não deve e não use.
- **Sem fonte, sem matéria.** Fonte confiável e citada pelo nome dentro do texto, sem bloco "Fontes" no fim (`regras-editoriais.md`, regra 11); o link fica guardado em `conteudo/publicadas.md`. Rede social nunca é fonte única.
- **Sem licença, sem imagem.** Só foto oficial de divulgação ou de licença livre, com a fonte na legenda. Nunca imagem gerada por IA de pessoa real. Sem imagem com licença, a matéria sai sem imagem (ou com a imagem padrão do site).
- **Não copiar** texto de outro site. Só citação curta, entre aspas, com o nome do veículo.
- **Assunto sensível** (política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade): **publica direto, com todas as proteções** da regra 3 de `regras-editoriais.md` (sem nome de menor, sem dado pessoal exposto, imagem revisada, linguagem que não acusa). **Só vai para rascunho se a linha editorial tiver `Assunto sensível em rascunho: sim`.** Sem essa linha, o padrão é publicar direto.
- **Quantidade**: o total do dia está na linha editorial e soma todas as frentes. O padrão no começo é até 3 por dia. Portal de notícia pode passar disso quando o cliente pedir e houver fato novo; loja e empresa, no máximo 1 a 2 por dia útil. Conteúdo demais e parecido faz o Google deixar páginas fora do índice.
- **Não repetir assunto** já publicado nos últimos 90 dias (ver `conteudo/publicadas.md`).
- **Regras editoriais** do pacote (`regras-editoriais.md`): valem em toda rodada. Entre elas, **toda matéria sai com 3 a 5 tags** ligadas ao assunto; sem tag, não publica.
- Na dúvida, salva como rascunho e explica ao cliente o porquê.

## 1. Configuração (primeira vez)

Confira se existe `conteudo/linha-editorial.md` na pasta do site (a pasta de trabalho aberta).
- **Não existe**: siga a habilidade `configurar-editorias` desde a etapa 1. Ela lê o site, classifica o tipo, lista as editorias, monta o mapa da região, faz as perguntas, propõe as frentes, testa e agenda.
- **Existe, mas não há `conteudo/frentes.md`** (site configurado numa versão antiga, com uma tarefa só): a rotina antiga continua funcionando. Ofereça ao cliente o comando `propor frentes` para dividir a automação em frentes.
- **Existe e tem frentes**: veja a situação em `conteudo/frentes.md` e diga ao cliente qual é o próximo comando.

Com o tempo, `conteudo/` ganha mais dois arquivos de apoio:
- `fontes-reprovadas.md`: fontes que falharam e por quê (ver `fonte-primaria-dados-abertos-br`);
- `imagens-aprovadas.md`: imagens com licença já conferida (ver `imagem-licenca-verificada`).

### Modelo da linha editorial

```markdown
# Linha editorial: <nome do site>

- Endereço: https://seusite.com.br
- Perfil: portal regional | portal de nicho | loja virtual | empresa de serviços (pode ser mais de um)
- Assuntos (o que cobre):
- Assuntos fora (o que não cobre):
- Público:
- Cidade / estado: <cidade> (<UF>) | alcance: cidade | região | estado | nacional
- Área de cobertura: <cidades>
- Fora da cobertura: <ex.: a capital, salvo quando afeta a cidade; região X, que é de outro site>
- Horário em que o computador fica ligado: <ex.: dias úteis 7h às 19h>
- Tom: (ex.: direto e informativo; próximo; técnico)
- Categorias do site (nome exato): 
- Plugin de SEO: lb-seo | Yoast | Rank Math | nenhum
- Redes ligadas ao site (sai sozinho do site?):
- Fontes preferidas:
- Fontes proibidas:
- Concorrentes que não podem ser citados:
- Quantidade: total do dia somando todas as frentes (padrão no começo: até 3)
- Modo: rascunho | publicar
- Fonte na legenda de tabela e gráfico: sim | não (padrão: sim; regra 11)
- Assunto sensível em rascunho: sim | não (padrão: não = publica direto, com as proteções da regra 3; é a caixa que o cliente liga no Portal, e esta linha vale enquanto o Portal não a enviar)
- Autor no site (nome de usuário que assina):
- Imagem padrão do site (quando não houver imagem com licença):
- Atualizada em: AAAA-MM-DD
```

### Modelo do registro de publicadas

```markdown
# Matérias feitas pela automação

| Data | Frente | Título | Palavra-chave | Situação (rascunho/publicada) | Link | Fontes |
|---|---|---|---|---|---|---|
```

## 2. Matéria avulsa (rascunho)

Com a pauta aprovada pelo cliente, siga o roteiro da seção 4, com duas diferenças:
- o modo é sempre **rascunho**;
- no fim, mande ao cliente o link do rascunho no painel para ele conferir.

Pergunte o que ele mudaria. Se for questão de gosto (tom, tamanho, tipo de pauta), atualize a linha editorial ou o arquivo da frente.

Para entrar no painel, abra `https://seusite.com.br/wp-admin` no Chrome do cliente. Se pedir login, peça ao cliente para digitar usuário e senha ali mesmo, marcando "Lembrar-me". Espere ele dizer que entrou. Numa rodada agendada, ninguém está olhando: com a tela de login, encerre e avise no relatório.

## 3. Agendamentos

Quem cria os agendamentos é a habilidade `configurar-editorias` (etapa 7): um por frente testada, cada um com o seu horário. Ela só agenda depois de o cliente aprovar o teste da frente.

Site de versão antiga, com uma tarefa geral ("faça a rodada de hoje"): continua valendo, e a rodada segue a seção 4 sem frente.

## 4. Roteiro de uma rodada

1. **Ler**:
   - `conteudo/linha-editorial.md` e `conteudo/publicadas.md`;
   - se a rodada é de uma frente, também `conteudo/frentes/<frente>.md` e `conteudo/radar/<frente>.md`. As instruções da frente valem por cima das gerais, sem quebrar as "Regras que nunca mudam".

   Conte quantas matérias já saíram hoje, somando todas as frentes. Chegou na quantidade do dia? Encerra com o relatório.
2. **Pauta**:
   - com frente: o radar e as fontes da frente;
   - sem frente: `pauta-trends-ganho-de-informacao` (portal) ou `pesquisa-palavra-chave-duas-colunas` (loja e empresa).

   Faça uma lista curta de candidatas dentro dos assuntos da linha editorial e da área de cobertura.
3. **Portão**: `controle-volume-rodada`. Descarta o repetido (90 dias), o que não traz informação nova e o que está fora da linha editorial. Nenhuma candidata passou? Encerra sem escrever e diz por quê. Isso é um resultado bom, não uma falha.
4. **Apuração**: `fonte-primaria-dados-abertos-br` e as fontes preferidas da linha editorial. Guarda os links usados. Sem fonte confiável, volta ao passo 2 ou encerra.
5. **Texto**: `materia-com-pergunta`. De 600 a 1.200 palavras, tese no primeiro parágrafo, seção de serviço (o que o leitor faz com isso), de 2 a 4 links para matérias publicadas do próprio site, em palavras do texto (`regras-editoriais.md`, regra 8; sem matéria relacionada, sem link), e 2 a 3 fontes externas citadas pelo nome nas frases (regra 11: sem bloco "Fontes" no fim). Assunto em série (`regras-editoriais.md`, regra 9: 3 ou mais matérias do mesmo fato que continua): um dos links é o guia do assunto, e o título do Google começa pela busca daquela etapa, com o termo oficial e o ano. Tabela e gráfico já no HTML da `tabela-e-grafico`, nas cores de `conteudo/marca.json` (sem o arquivo, leia a identidade antes de escrever).
6. **Imagem**: `imagem-licenca-verificada`. Sem licença, sem imagem.
7. **SEO**: a habilidade do plugin da linha editorial (`lb-seo-otimizacao-post`, `yoast-otimizacao-post` ou `rank-math-otimizacao-post`).
8. **Conferência**: `publicacao-checklist`.
9. **Salvar no site**: `wordpress-rest-navegador`, em rascunho (ou publicado, se a linha editorial estiver em modo publicar; assunto sensível só fica em rascunho se `Assunto sensível em rascunho: sim`, e antes passa nas proteções da regra 3).
10. **Registrar** a linha em `conteudo/publicadas.md` (com a frente). Matéria de série: atualize o guia no mesmo dia (etapa, datas, link para a matéria nova, "Atualizado em"); sem guia, crie pela regra 9 de `regras-editoriais.md` (procure antes um rascunho de guia parado e complete esse). Se a linha editorial tem "Sessão longa até" e faltam 10 dias ou menos, ponha no relatório: "entre de novo no painel marcando Lembrar-me para renovar o login por 60 dias". Se a rodada é de uma frente, atualize o radar dela: o que foi feito, o que ficou "a verificar" e os descartes com o motivo.
11. **Relatório** ao cliente, curto: o que saiu (título, situação, link, quantos links internos no texto ou "sem link interno: nenhuma matéria relacionada", e, se for de série, o guia atualizado ou criado), as fontes, o que foi descartado e por quê, e o que ele precisa fazer (revisar rascunho, entrar de novo no painel etc.). A última linha é a das versões (seção 4.1).

### 4.1 Versão do pacote e das regras (toda rodada)

1. **Versão instalada:** leia o `version` de `.claude-plugin/plugin.json` deste pacote, duas pastas acima da pasta desta habilidade, e a linha "Versão das regras" de `regras-editoriais.md`, na pasta do pacote.
2. **Versão mais nova:** leia `https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/plugins/conteudo-loup/.claude-plugin/plugin.json`. É o GitHub público do pacote, não o site do cliente, então pode ser por leitura direta. Se não abrir, escreva "não conferida" e siga.
3. **Escreva no relatório:** `Pacote conteudo-loup X, regras Y`. Se a versão da main for mais nova, acrescente: "Há versão nova (Z): atualize". O comando para atualizar está no README do pacote, seção "Atualizar em outro cliente". A atualização diária deve fazer isso sozinha; se ela não fez, diga também a data da última linha de `~/LOUP/.loup/atualizacao.log` (ou "sem registro de atualização automática: rode o instalador de novo").

## Quando parar e avisar

- O painel ou outra conta pediu login de novo: não tente entrar. Salve o que já fez, encerre e diga no relatório qual conta precisa de login (o cliente entra uma vez, marcando "Lembrar-me").
- O Chrome não respondeu (fechado, extensão desligada): encerre e diga no relatório para abrir o Chrome no perfil da empresa.
- A rodada pediu permissão para uma ação: em tarefa agendada, isso trava a rodada. Avise no relatório que a tarefa precisa do modo Automático e de um "Executar agora" com "sempre permitir" (`computador-e-chrome.md`, seção 2).
- Duas tentativas seguidas de salvar deram erro: pare a rodada e descreva o erro (sem senha).
- O site respondeu "403", "acesso negado" ou uma página de bloqueio: siga `wordpress-rest-navegador`, seção 1.2. Se o 403 veio de leitura por fora do Chrome, a culpa é do caminho, não do site: siga pelo Chrome. Se veio do Chrome, pare na hora, não tente de novo e peça ao cliente para abrir um chamado no Portal com o relato (horário, chamada, texto da página de bloqueio).
- Toda leitura do site do cliente (índice, repetidos, categorias) é pelo Chrome, devagar e pelo índice guardado (`wordpress-rest-navegador`, seção 1.2). Nunca `WebFetch` nem `curl` no site do cliente.
- O cliente pediu algo fora destes limites (tirar as proteções do assunto sensível, usar imagem sem licença, copiar texto): explique o limite e ofereça o caminho seguro.
