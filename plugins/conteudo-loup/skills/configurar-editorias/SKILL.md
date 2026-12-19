---
name: configurar-editorias
description: Configura a automação de conteúdo de um site do zero, numa sequência de etapas. Lê o tipo de site (portal regional, portal de nicho, loja virtual, empresa de serviços), descobre as editorias que já existem, monta o mapa da região (estado, cidade, bancada, órgãos, festas, clubes), faz as perguntas que faltam, propõe as frentes de conteúdo com horários, escreve o arquivo de cada frente, testa e cria os agendamentos. Use quando o cliente escrever "começar", "configurar", "propor frentes", "montar frente", "testar frente", "agendar frentes", "revisar frentes" ou pedir para adaptar a automação a outro site, outra cidade ou outro estado.
---

# Configurar as editorias e os agendamentos de um site

A automação não é uma tarefa só. Ela é um conjunto de **frentes**. Cada frente é uma editoria com foco próprio (ex.: política da cidade, educação e concursos, esporte, guia de compra de uma categoria da loja), com:
- um arquivo de instruções;
- um radar com agenda e pendências;
- um horário agendado.

O mesmo método serve para qualquer site. O que muda é o **perfil** (o tipo de site) e o **mapa da região**: o estado, a cidade e quem é quem ali. Nada vem pronto de outro site. Tudo é lido do site do cliente e das fontes oficiais do lugar dele.

Arquivos de apoio desta habilidade (leia o que a etapa pedir):
- `perfis/portal-regional.md`: portal de notícias de cidade, região ou estado.
- `perfis/portal-de-nicho.md`: portal de um tema (tecnologia, agro, turismo, saúde, carros...).
- `perfis/loja-virtual.md`: loja que vende pelo site.
- `perfis/empresa-de-servicos.md`: empresa, profissional ou indústria que quer ser achada no Google.
- `mapa-da-regiao.md`: como montar o mapa de qualquer estado e cidade pelas fontes públicas.
- `modelo-frente.md`: o modelo do arquivo de uma frente e do radar dela.

## Os comandos que o cliente usa (a sequência)

Mostre esta lista ao cliente na primeira conversa. Ao fim de cada etapa, diga qual é o próximo comando.

| Etapa | O cliente escreve | O que acontece |
|---|---|---|
| 1 | `começar` | Leitura do site: tipo, editorias que já existem, região, plugins. |
| 2 | (responde às perguntas) | Uma mensagem só com o que a leitura não respondeu. |
| 3 | `mapa da região` | Mapa do estado e da cidade (só portal regional e empresa local). |
| 4 | `propor frentes` | Tabela de frentes com foco, fontes, horário e quantidade. O cliente aprova, corta ou muda. |
| 5 | `montar frentes` | Escreve o arquivo e o radar de cada frente aprovada. |
| 5a | `preparar o computador` | Chrome do cliente no perfil da empresa, contas logadas com "Lembrar-me", sessão longa do painel (60 dias, LB Núcleo), permissões da pasta e computador acordado (`automacao-conteudo/computador-e-chrome.md`). Uma vez só. |
| 6 | `testar frente <nome>` | Uma rodada de verdade, em rascunho, para o cliente conferir. |
| 7 | `agendar frentes` | Cria um agendamento por frente testada e aprovada. |
| 8 | `revisar frentes` | Depois de 2 semanas: corta rodada vazia, ajusta horário, propõe frente nova. |

O cliente pode pular para qualquer comando. Se faltar o arquivo de uma etapa anterior, faça essa etapa antes e avise.

Tudo fica em `conteudo/`, na pasta do site:

```
conteudo/
  linha-editorial.md      (etapas 1 e 2: o site, o público, as regras)
  mapa-da-regiao.md       (etapa 3)
  frentes.md              (etapa 4: a tabela aprovada, com horários e situação)
  frentes/<frente>.md     (etapa 5: as instruções de cada frente)
  radar/<frente>.md       (etapa 5: agenda, a verificar, fontes e descartes da frente)
  publicadas.md           (o registro de tudo o que saiu, de todas as frentes)
  marca.json              (etapa 1: cores, fonte e se o tema já formata tabela)
```

## Etapa 1: leitura do site (`começar`)

1. Leia o endereço no `CLAUDE.md` da pasta.
2. Leia o site sem login e com leveza (no máximo 15 acessos, com intervalo):
   - página inicial;
   - menu;
   - categorias com o número de matérias (`/wp-json/wp/v2/categories?per_page=100&_fields=id,name,slug,count,parent`);
   - últimas 30 matérias (`/wp-json/wp/v2/posts?per_page=30&_fields=date,title,categories,link`);
   - páginas "Sobre", "Contato" e "Anuncie".

   Loja: veja também a lista pública de produtos. No WooCommerce é `/wp-json/wc/store/v1/products?per_page=50`; no Shopify, `/products.json`.
3. Rode `plugins-do-site-deteccao` (SEO, redes, formulários, loja).
3a. Leia a identidade do site para tabelas e gráficos (`tabela-e-grafico`, seção 1) numa matéria aberta no Chrome, e grave `conteudo/marca.json`. Pasta já configurada sem esse arquivo: leia agora, antes da próxima rodada.
4. **Classifique o tipo de site** pelo que ele é, não pelo que diz:

   | Sinais | Perfil |
   |---|---|
   | Muitas matérias de fatos do dia, categorias de cidade ou de editoria (Política, Polícia, Esporte), nome de lugar no título | portal regional |
   | Notícias e artigos de um tema só, sem foco em lugar | portal de nicho |
   | Carrinho, produtos com preço, categorias de produto | loja virtual |
   | Páginas de serviço, "orçamento", WhatsApp, blog com poucos artigos | empresa de serviços |

   Na dúvida entre dois, diga os dois e pergunte na etapa 2. Site misto (ex.: portal com loja) recebe as frentes dos dois perfis.
5. **Editorias que já existem**: liste cada categoria, com o número de matérias, a data da última e a frequência dos últimos 90 dias. As categorias com volume são as editorias vivas, e a proposta parte delas. Nunca proponha apagar ou renomear categoria. Frente nova que precisa de categoria nova é sugerida ao cliente, e ele cria.
6. **Região**: procure a cidade e o estado no rodapé, no "Sobre", no nome do site, nas categorias e nas matérias. Classifique o alcance: cidade, região (várias cidades), estado ou nacional.
7. Mostre ao cliente, em até 12 linhas:
   - o tipo de site;
   - as editorias vivas;
   - a região;
   - os plugins;
   - o que você **não** conseguiu descobrir.

   Depois mande as perguntas da etapa 2 na mesma mensagem.

## Etapa 2: perguntas (uma mensagem só)

Pergunte só o que a leitura não respondeu. Para cada pergunta, sugira uma resposta a partir do que leu, assim o cliente só confirma. Use as perguntas do perfil (seção "Perguntas" de cada arquivo de perfil) e estas, que valem para todos:

1. Público principal e tom.
2. Área de cobertura: a cidade, quais cidades vizinhas, e o que **fica de fora**. Exemplo: outra região do estado que já tem um site do mesmo dono, ou a capital, que só entra quando afeta a cidade.
3. Fontes preferidas e fontes proibidas. Concorrentes que não podem ser citados.
4. Quantidade total por dia (padrão no começo: até 3 por dia somando todas as frentes) e modo (rascunho para aprovar, ou publicar direto). **Caixa do assunto sensível:** pergunte se o cliente quer receber em **rascunho** as matérias de assunto sensível (política, saúde, crime com nome, finanças, acidentes, menores de idade). O padrão é **não**: publicam direto, com as proteções da regra 3 de `regras-editoriais.md`. Se ele marcar sim, grave `Assunto sensível em rascunho: sim` na linha editorial.
5. Horário em que o computador fica ligado. Os agendamentos só rodam com o computador ligado e o Claude aberto.
6. Plano do Claude que o cliente usa. Cada rodada gasta uso do plano. Com mais de 4 frentes por dia, avise que o plano Pro pode acabar antes do fim do dia.

Com as respostas, grave `conteudo/linha-editorial.md` (modelo na habilidade `automacao-conteudo`, com os campos novos: perfil, área de cobertura, fora da cobertura, horário do computador) e `conteudo/publicadas.md` com as últimas 20 matérias do site.

## Etapa 3: mapa da região (`mapa da região`)

Vale para portal regional e para empresa de serviços com atendimento local. Siga `mapa-da-regiao.md`. O mapa sai das fontes oficiais **do estado e da cidade do cliente**:
- quem representa o lugar (bancada federal do estado, senadores, assembleia, prefeito, câmara);
- os órgãos e os diários oficiais;
- o calendário de festas;
- os clubes;
- as universidades;
- a economia principal da cidade.

Um portal de Recife recebe a bancada de Pernambuco, a Alepe, o Diário Oficial de PE e a Câmara do Recife. Uma cidade da região metropolitana recebe a prefeitura e a câmara **dela**, os órgãos estaduais que atuam ali e a capital só quando o fato afeta a cidade.

Grave `conteudo/mapa-da-regiao.md` e mostre ao cliente um resumo de 10 linhas, com o que precisa de confirmação.

## Etapa 4: propor as frentes (`propor frentes`)

1. Abra o arquivo do perfil e percorra o catálogo de frentes.
2. Para cada frente do catálogo, decida com base no que leu:
   - **sim**: casa com uma editoria viva ou com um assunto forte do mapa da região;
   - **talvez**: casa com o perfil, mas o site não tem a editoria;
   - **não**: fora da cobertura ou sem fonte no lugar.
3. Monte a tabela de proposta, com no máximo 6 frentes no começo (o cliente pode pedir mais depois):

   | Frente | Foco (1 linha) | Categoria do site | Fontes principais | Dias e horário | Quantidade por rodada | Sensível? |
   |---|---|---|---|---|---|---|

   Some as frentes do dia e confira que o total cabe na quantidade da linha editorial. Se não couber, reduza dias ou quantidade, e não o portão de qualidade.
4. Horários: siga as regras de horário abaixo e a sugestão do perfil.
5. Mostre a tabela. Diga quais frentes ficaram de fora e por quê, em uma linha cada. Pergunte o que ele quer mudar.
6. Com o ok, grave `conteudo/frentes.md`: a tabela aprovada, com a coluna "situação" (proposta, montada, testada, agendada, pausada).

### Regras de horário

- O horário segue quando a fonte publica, não um palpite. Órgão público publica em dia útil, quase sempre entre 8h e 17h.
- A imprensa e as assessorias soltam material em duas ondas. A primeira vai das 7h às 10h; a rodada logo depois é por volta de 9h30 a 10h30. A segunda vai das 14h às 16h; a rodada fica por volta de 15h30 a 16h30.
- Frente de evento com resultado à noite (jogo, show, sessão) roda de madrugada ou cedo no dia seguinte.
- Série semanal: apuração num dia e publicação no outro (ex.: apuração no sábado à tarde, publicação no domingo cedo).
- Dois agendamentos nunca no mesmo horário: deixe pelo menos 40 minutos entre um e outro, porque usam o mesmo navegador. Use minutos quebrados (ex.: 9h47, 15h53), não hora cheia nem meia hora.
- Fora do horário em que o computador fica ligado, não agende.
- Fato com hora marcada fora do horário (votação, sorteio, final de campeonato) vira tarefa de uma vez só, nunca rodada fixa à noite.

## Etapa 5: montar as frentes (`montar frentes`)

Para cada frente aprovada, escreva `conteudo/frentes/<frente>.md` e `conteudo/radar/<frente>.md` com o `modelo-frente.md`. A frente é escrita **para este site**, com:
- os nomes reais dos órgãos, das pessoas com cargo e das fontes do mapa da região (com o link);
- as categorias com o nome exato e o ID do site;
- os concorrentes regionais (para checar se o assunto já foi dado);
- a área de cobertura e o que fica de fora;
- o formato da matéria e a quantidade por rodada;
- as datas que vêm aí (calendário da frente nos próximos 60 dias).

Nada de copiar a frente de outro site trocando o nome. Se uma fonte do catálogo não existe no lugar do cliente (ex.: o estado não tem tribunal de contas dos municípios), ela sai. Se existe uma fonte local melhor, ela entra.

Mostre ao cliente a lista dos arquivos criados e marque "montada" em `conteudo/frentes.md`.

## Etapa 6: testar (`testar frente <nome>`)

1. Confira que o computador foi preparado (`preparar o computador`). O painel do site abre no Chrome do cliente; se pedir login, ele digita usuário e senha, marcando "Lembrar-me".
2. Rode uma rodada da frente como o agendamento faria (seção 4 da habilidade `automacao-conteudo`), sempre em **rascunho**.
3. Mostre o link do rascunho, as fontes, o que foi descartado e por quê.
4. Pergunte o que ele mudaria. Gosto (tom, tamanho, tipo de pauta) vai para o arquivo da frente. Fonte ruim vai para `conteudo/fontes-reprovadas.md`.
5. Zero matéria com o motivo claro também é um teste válido. Mostre o radar e o que faltou.
6. Marque "testada" em `conteudo/frentes.md`.

## Etapa 7: agendar (`agendar frentes`)

Crie **um agendamento por frente testada**, pelo recurso de tarefas agendadas do Claude (aba Code, em Agendadas, ou a ferramenta de agendamento, se estiver disponível). Cada agendamento roda no modo de permissão **Automático** e é testado com **Executar agora** antes de valer (`automacao-conteudo/computador-e-chrome.md`, seção 2):
- **Nome**: `<site>: <frente> (<dias> <hora>)`.
- **Pasta**: a pasta do site.
- **Quando**: o horário da tabela.
- **Texto**: "Use a habilidade automacao-conteudo e faça a rodada da frente <frente>: leia conteudo/frentes/<frente>.md e conteudo/radar/<frente>.md e siga os passos. Respeite a quantidade do dia somando todas as frentes (conteudo/publicadas.md). No fim, atualize o radar e o registro e me diga o que foi feito."

Crie também a **validação** quando alguma frente (ou a automação na nuvem) publica direto, sem rascunho: uma tarefa da habilidade `validar-materias`, seção 6, que confere as publicadas das últimas 48 horas e corrige sozinha.

Crie também, se o cliente quiser:
- **Revisão semanal** (segunda cedo, 20 minutos antes da primeira frente): use esta habilidade, etapa 8, só para ler o resultado da semana e avisar. Ela não muda nada sem o ok do cliente.

Mostre a lista de agendamentos criados, com dia e hora, e marque "agendada" em `conteudo/frentes.md`. Lembre o cliente:
- o computador precisa estar ligado e o Claude aberto;
- o Chrome precisa ficar aberto no perfil da empresa, com as contas logadas;
- cada tarefa precisa passar no "Executar agora" sem pedir permissão; se pedir, responda "sempre permitir" e rode de novo;
- ele pausa ou muda tudo em Agendadas.

## Etapa 8: revisar (`revisar frentes`)

Depois de 2 semanas, e a cada mês:

1. Leia `conteudo/publicadas.md` e os radares. Conte, por frente, as rodadas com matéria, as rodadas vazias e o motivo de cada uma.
2. Rodada vazia por falta de fato, 3 vezes no mesmo dia da semana e horário: proponha cortar aquele horário. Falha de acesso não conta.
3. Fonte que publica em outro horário: proponha mover. Meça a hora das últimas 20 publicações da fonte (RSS, lista de notícias ou `/wp-json/wp/v2/posts`).
4. Rascunho que o cliente sempre apaga: proponha mudar o foco ou pausar a frente.
5. Assunto que aparece muito no radar sem frente própria: proponha frente nova.
6. Mostre as propostas numa tabela (frente, o que muda, por quê) e só altere os agendamentos com o ok do cliente. No máximo 5 mudanças por vez, para dar tempo de medir.

## Perguntar pouco

As perguntas ficam concentradas em dois momentos: a mensagem única da etapa 2 e a aprovação da tabela da etapa 4. Nas outras etapas, siga com o padrão e mostre o que decidiu, sem pedir licença a cada passo. O cliente corrige depois, se quiser. Nunca pergunte, um a um, o que pode ir junto numa mensagem só.

## Quando parar e avisar

- O site respondeu 403, "acesso negado" ou página de bloqueio: siga `wordpress-rest-navegador`, seção 1.2 (leitura do site só pelo Chrome; 403 no Chrome = pare e não tente de novo).
- Não deu para descobrir a cidade ou o tipo de site: pergunte antes de propor frentes.
- O cliente pediu mais frentes do que a quantidade do dia aguenta: mostre a conta e proponha menos dias por frente.
- O cliente pediu frente de assunto sensível (política, saúde, justiça, finanças): ela publica direto, com as proteções da regra 3, a não ser que ele ligue `Assunto sensível em rascunho`. Se pedir para tirar as proteções (nome de menor, dado pessoal, acusação), explique que elas não saem.
