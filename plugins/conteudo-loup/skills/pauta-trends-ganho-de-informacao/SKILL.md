---
name: pauta-trends-ganho-de-informacao
description: Use para escolher a pauta do dia a partir do Google Trends e do radar de novidades, convertendo alta nacional em ângulo próprio do site, com portão de ganho de informação, deduplicação e categoria certa.
---

# Pauta do Google Trends com ganho de informação

Esta habilidade decide **o que publicar e o que descartar**. Vale para portal de notícia (principalmente regional) e para blog de site de empresa que quer aproveitar o que está em alta.

Antes de tudo, leia a linha editorial do site (`linha-editorial.md`, na pasta do site): assuntos, público, cidade ou região, tipo de site, categorias, fontes preferidas e proibidas. Se ela não existir, use primeiro a habilidade `automacao-conteudo`. Leia também `publicadas.md` (na pasta do site) para não repetir assunto dos últimos 90 dias.

Outras habilidades deste pacote:
- pergunta, leitor e três camadas (leigo, intermediário, especialista): `materia-com-pergunta`;
- apuração em base oficial: `fonte-primaria-dados-abertos-br`;
- foto: `imagem-licenca-verificada`;
- quantas matérias por dia: `controle-volume-rodada`;
- publicar no WordPress: `publicacao-checklist` e `wordpress-rest-navegador`;
- campos de SEO e de redes: `plugins-do-site-deteccao`.

## 0. A regra que manda nas outras

A política do Google contra conteúdo em escala (*scaled content abuse*) mede **valor e originalidade de cada página**, não horário nem ritmo. Disfarçar conteúdo em série é tratado como abuso, não como defesa.

A única proteção real é **cada post trazer algo que as outras matérias sobre a mesma alta não têm**. Dois posts com ângulo próprio valem mais que dez reescritas.

## 1. Ler as altas

- **RSS do Trends:** abra uma aba em `trends.google.com.br` e leia com `fetch` da própria aba: `/trending/rss?geo=BR` e `/trending/rss?geo=BR-<UF>`. De outra origem dá erro de CORS, e ferramentas de busca de página podem devolver a lista de ontem.
  - **RSS preso:** compare com a lista da rodada anterior. Se vier igual ou com data velha, anote "RSS preso" e use a tabela da página e o radar (1.1).
- **O RSS traz só 10 altas; a tabela traz mais de 100.** Use `/trending?geo=BR&hours=48&sort=search-volume` e leia pelo menos as duas primeiras páginas (volume, variação, há quantas horas começou, se está ativa).
- **Leia a tabela pelo DOM** (`querySelectorAll('table tr')`): a extração de texto da página costuma devolver a página antiga depois de paginar.
- **Paginação:** clique simulado por script não funciona. Clique de verdade, com referência nova a cada página, e confira antes do próximo (cliques rápidos pulam páginas). Não insista mais de 2 ou 3 vezes.
- **Sigla de órgão em alta merece uma busca antes de descartar:** muitas vezes é prova, prazo ou resultado nacional naquele dia, e rende serviço local.
- **Exame nacional acende várias siglas ao mesmo tempo, todas do mesmo fato.** Confira se a segunda sigla não é outro nome do que já foi publicado.

### 1.1 Radar de novidades: o ponto cego do Trends

O Trends mede volume de busca, não importância. Lançamento no exterior, decisão de agência reguladora e descoberta científica viram matéria em toda parte antes de virar alta, ou nunca chegam ao topo no Brasil.

- **Toda rodada lê também um radar:** Google Notícias (Ciência e Tecnologia, Mundo, edição Brasil) e manchetes de veículos de referência, só como pista, nunca como fonte da matéria.
- **Anote os 3 assuntos mais citados do dia** fora do Trends e diga se algum virou pauta.
- **Pergunta do leitor para novidade global: "e no Brasil?"** Pode existir aqui? Quem autoriza (ANAC, Anatel, Anvisa, Contran, Banco Central, ANPD)? Que lei se aplica? Que imposto paga? O que já existe parecido no país e na região? A resposta vem da norma ou do órgão brasileiro lido na rodada; sem norma lida, a pauta cai.
- **Fuso:** lançamentos nos Estados Unidos caem à tarde e à noite no horário de Brasília. A derivada sai na manhã seguinte, já com a regra brasileira apurada.

## 2. Portão de ganho de informação (antes de escrever)

Pontue cada candidata. **Mínimo 3 pontos.** Não atingiu, descarta, mesmo com a alta explodindo.

| Critério | Pontos |
|---|---|
| Ângulo do público do site (região, setor ou cliente da linha editorial: preço daqui, impacto local, autoridade local, dado da região) | 2 |
| Dado compilado pelo site (tabela, comparativo, série, levantamento próprio) | 2 |
| Fonte primária que os outros não citaram (portaria, edital, base oficial, balanço) | 2 |
| Contexto do próprio acervo, com links reais | 1 |
| Serviço que o leitor pode usar (onde consultar, prazo, quanto custa) | 1 |

- **Pelo menos metade dos posts com ângulo próprio do site.** É o único terreno em que um site pequeno não disputa de igual com os grandes.
- **Se o dia tem um post só, ele é o de ângulo próprio.** A explicação brasileira de uma novidade global (1.1) conta como ângulo próprio quando traz a norma brasileira lida.
- Portal regional: defina na linha editorial a ordem de preferência geográfica (cidade do site > cidades vizinhas > região > estado > país).
- Site de empresa: o "ângulo próprio" é o que a alta significa para o cliente daquele negócio (prazo, custo, como se preparar), sem virar propaganda.

## 3. Como converter alta nacional em pauta própria

| Padrão | Exemplo |
|---|---|
| Alta genérica + dado da região | "previsão do tempo" → focos de calor ou chuva acumulada na região, com a série oficial |
| **Gancho do dia → matéria derivada** (3.1) | famoso morre de uma doença → taxa da doença na região, onde tratar, tempo de espera |
| **Novidade global → "e no Brasil?"** (1.1) | lançamento de veículo voador → é carro ou aeronave pela lei brasileira, quem autoriza, que licença e que imposto |
| Programa com adesão por município | cruzar **quem aderiu** com **onde acontece**: a cidade que aderiu e não foi atendida é a matéria |
| **Ausência verificável** | nova regra para rodovias → por que as da região ficaram fora, com a lista oficial |
| Boato em alta | não repetir o boato no título; mostrar a norma em vigor, quem decide e o que precisaria acontecer |
| Notícia nacional com fato novo (multa, decisão, lei) | cruzar com uma base que o site já apurou, sem republicar a tabela antiga. A mesma notícia voltando dias depois é continuidade, não pauta nova |
| Divulgação anual oficial | estimativa de população, PIB municipal, produção agrícola. Dado de um ou dois anos atrás vale como **levantamento**: diga o ano de referência e a data da divulgação |

A ausência só é pauta com lista oficial, nunca por dedução. E nunca atribua motivo a um órgão que não foi ouvido.

### 3.1 Gancho do dia → matéria derivada

Quando a alta é um fato que todos já cobriram (morte de famoso, acidente, surto, decisão, lançamento), **o ganho não está no fato, está na pergunta que ele desperta no leitor do site**:

1. **Confirme o gancho** em fonte primária ou veículo de referência. Morte e causa só como informadas por família, assessoria ou hospital; nunca especular.
2. **Escreva a cascata de perguntas do leitor** antes de apurar: quanto acontece aqui comparado com o estado e o país? Onde acontece mais, por habitante? O que o leitor pode fazer? O sistema dá conta (vagas, espera, deslocamento)? Para novidade global: pode existir aqui, quem autoriza, que lei e que imposto?
3. **Ache a base oficial de cada pergunta** e cruze pelo menos duas.
4. **Publique a derivada, não o fato.** O fato entra só no lead, em uma ou duas frases, com link. O título fala do tema, sem explorar o nome de ninguém ("Doença X na região: onde há mais casos e onde tratar", e não "Fulano morreu de X: veja...").
5. **Portão normal** (mínimo 3 pontos).
6. **Prazo:** vale enquanto a alta dura (24 a 72 horas). Se a apuração não fecha, vira levantamento perene, sem o gancho no título.

Bases por tipo de gancho:

| Gancho | Bases |
|---|---|
| Doença grave (câncer etc.) | INCA (estimativas), SIM/DataSUS (óbitos por município de residência), CNES (hospitais habilitados), SIH/SIA (onde mora × onde foi atendido) |
| Acidente em rodovia | PRF dados abertos, DNIT |
| Afogamento | SIM, balneabilidade do órgão ambiental estadual, bombeiros |
| Surto em outro estado | secretaria estadual de saúde, DataSUS, cobertura vacinal por município |
| Golpe | segurança pública estadual, Procon, Febraban |
| Veículo, aeronave ou drone | Código de Trânsito e resoluções do Contran, Código Brasileiro de Aeronáutica, ANAC, DECEA, lei estadual do IPVA |
| Tecnologia digital (IA, app, rede social) | ANPD (LGPD), Anatel, Marco Civil da Internet, Procon/Senacon |
| Remédio, vacina, tratamento | Anvisa (registro), Conitec e SUS (incorporação), ANS (rol dos planos) |

Cuidados com saúde e morte (esses assuntos **sempre saem como rascunho**, para o cliente revisar):
- sem foto de velório, de hospital com pessoas ou do doente; cena genérica declarada como ilustrativa;
- sem orientação de tratamento; sinais de alerta e caminho de atendimento só de fonte oficial;
- taxa por 100 mil habitantes, de preferência ajustada por idade; município pequeno oscila, então some 5 anos ou agrupe por região;
- **vitrine com taxa, não com total:** título, linha fina, título e descrição de compartilhamento e textos de redes trazem a taxa e a tese do lead; nada de "quantos morrem" ou "mata X";
- **"moradores de", não gentílico:** bases de saúde contam por residência, não por naturalidade;
- ranking entre estados só com taxa ajustada ou com o aviso "taxa bruta" na mesma frase;
- em pauta de morte, não convidar a opinar: fechar com serviço;
- se o nome de quem morreu ficaria em destaque, marque para **não** ir às redes.

## 4. Deduplicação (obrigatória)

1. **Data pelo relógio do site, não do computador.** Ambientes em UTC já estão "amanhã" à noite no Brasil. Confira com `new Date()` numa aba do painel do WordPress.
2. **Confira `publicadas.md` (na pasta do site)** e busque no acervo: `/wp-json/wp/v2/posts?search=<termo>&per_page=5&orderby=date&order=desc`.
   - Post dos últimos 7 dias sobre o mesmo fato → descarta. Assunto já tratado nos últimos 90 dias → só com fato novo.
   - Post relacionado com outro ângulo → vira link interno.
   - **Faça as duas buscas: slug exato (`?slug=`) e busca de texto ampla.** Nenhuma sozinha pega tudo.
3. **Leia o corpo do post parecido, não só o título.** A alta "nova" pode já estar no meio de um texto de ontem.
4. **Divisão de pauta não é pauta nova.** Outra fatia da mesma base no mesmo dia fica para outro dia. Base diferente, fato diferente ou derivada de gancho (3.1) não é divisão.
5. **Esgotamento de assunto:** três posts do mesmo tema no dia esgotam o tema, mesmo com fato novo.
6. **Pauta de tempo (clima):** sem aviso oficial novo para a região, não há fato. Aviso do mesmo evento e do mesmo grau também não é fato novo.

## 5. Quando nada serve

Às vezes a lista inteira é celebridade, aposta, esporte e ruído. A ordem é:

1. Olhar de novo com a seção 3.1: a celebridade pode ser gancho de uma pergunta do leitor.
2. Olhar o radar de novidades (1.1).
3. Abrir uma base nova e deixar o dado gerar o fato. Anote que o post **não nasceu de alta**.
4. Publicar um post só, com ângulo próprio.
5. **Publicar nada.** Nunca completar cota, nunca dividir uma pauta em duas.

Antes de dar uma base como "esgotada", teste item a item: fatias boas costumam aparecer assim. E confira se a "nova" fatia não é a mesma já publicada com outro nome.

## 6. O que não publicar

- Acusação contra pessoa identificada sem decisão ou documento oficial.
- Vida privada, vídeo vazado, conteúdo de choque, foto de vítima.
- Saúde com orientação de tratamento ou dose.
- Conteúdo eleitoral que favoreça candidato.
- Boato sem confirmação; números oficiais que se contradizem sem explicação.
- Dado pessoal identificável (só números agregados).
- Assunto sem fonte confiável, ou com rede social como única fonte.
- Texto copiado de outro site (só citação curta, com link).
- Pauta abaixo de 3 pontos. **Na dúvida, pule.**

Política, eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes e menores de idade saem **sempre como rascunho**.

## 7. Categoria e categoria principal

O tema do site costuma mostrar a **categoria principal** como chapéu. Sem ela, mostra a primeira da lista, e o leitor vê o chapéu errado.

- **Matéria de uma cidade só:** a cidade + o estado (se o site tiver essas categorias). Principal = a cidade. Não acrescente a cidade vizinha.
- **Levantamento com várias cidades:** as cidades + o estado, com principal = estado.
- Grave a principal no campo do plugin de SEO detectado (`plugins-do-site-deteccao`): LB SEO, Yoast (`lb-seo-otimizacao-post`, `yoast-otimizacao-post`) ou Rank Math (`rank-math-otimizacao-post`). Se o campo não gravar pela REST, marque "Principal" no painel de categorias do editor.
- Use só as categorias que existem no site e na linha editorial; não crie categoria nova sem o cliente pedir.
- **Confira o chapéu na página publicada e na lista da capa.**
- Tirar categoria de post antigo ou de outro autor só com autorização do cliente.

## 8. Registro de cada rodada

Ao final, registre (no relatório da conversa e, para cada post, uma linha em `publicadas.md`, na pasta do site):
- publicados: título, link, palavra-chave, pontos do portão, ângulo próprio, categoria principal e fontes;
- nas derivadas: o gancho com a fonte, a cascata de perguntas e a base de cada uma;
- os 3 assuntos do radar e se o RSS veio preso;
- descartados e por quê;
- fotos e licenças;
- título e descrição de compartilhamento colados ao lado da primeira frase do lead (têm de dizer a mesma coisa);
- o que foi aprendido, para entrar na linha editorial (bases já levantadas, palavras-chave já usadas, fontes que bloquearam, calendário de divulgações anuais).

Rodada com um post ou com zero é resultado esperado, não falha: diga o motivo em uma linha.

## 9. Textos para as redes (se o site tiver plugin de redes)

Se o site publica cada matéria nas redes por um plugin (por exemplo, o plugin LB de redes), escreva os textos das redes **no mesmo pedido que salva a matéria**, nos campos que `plugins-do-site-deteccao` encontrar. Campo com nome errado é ignorado em silêncio: confira antes.

- **Pontos:** 3 a 5 linhas de até 140 caracteres, só fatos que estão na matéria, sem repetir o título, do mais importante para o menos. `Rótulo: frase` quando ajudar (`Quando:`, `Onde:`, `Quem pode:`, `Quanto:`). Número junto da unidade ("12,4 mil", "R$ 3 milhões").
- **Legenda:** 1 a 3 frases que convidam a ler. Sem caça-clique, sem pergunta retórica.
- **Roteiro de vídeo** (se houver): 60 a 110 palavras para serem faladas; frases curtas, um número por frase, sigla por extenso na primeira vez, "reais" em vez de "R$"; nada que não esteja na matéria.
- **Matéria que não deve ir às redes** (correção, nota sensível, morte recente com nome em destaque): marque o campo de "não publicar".
