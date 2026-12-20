# Perfil: portal regional (cidade, região ou estado)

Portal que cobre o que acontece num lugar. As frentes abaixo funcionam em qualquer estado: os nomes (estado, assembleia, órgãos, clubes, festas) vêm do `conteudo/mapa-da-regiao.md`, nunca deste arquivo. Onde está escrito `<UF>`, `<cidade>`, `<assembleia>` ou `<clubes>`, use o que está no mapa.

## Perguntas do perfil (somam com as gerais da etapa 2)

1. Alcance: só a cidade, a cidade e as vizinhas (quais), a região ou o estado inteiro?
2. Política: cobre? Com que foco? O padrão é o que os eleitos do lugar fizeram, com fonte oficial e sem opinião, pela regra 3 de `regras-editoriais.md` (publica direto, com as proteções; rascunho se o cliente ligar "Assunto sensível em rascunho").
3. Polícia e trânsito: cobre? Ocorrência com nome de pessoa é tema sensível: publica direto com as proteções da regra 3 de `regras-editoriais.md` (sem nome de menor, sem acusação), ou vai a rascunho se o cliente ligar "Assunto sensível em rascunho". Muitos portais preferem só serviço (interdição, operação, alerta).
4. Esporte: quais clubes e quais esportes? Tem atleta da cidade em destaque?
5. Festas e eventos que o portal não pode perder (os 5 maiores do ano).
6. Economia principal da cidade (indústria, porto, agro, turismo, comércio): o portal quer frente própria para ela?
7. O site tem formulário de correção ou de "fale com a redação"? Alguém responde?
8. Quer a série semanal "sua semana em `<cidade>`" (prazos, serviços e eventos da semana)?
9. Usa o módulo de vídeo da Loup? Se sim, pode ter o roteiro do resumo do dia para gravar.

## Catálogo de frentes

Quantidade por rodada: padrão de 1 a 2. A soma do dia respeita a linha editorial. Os horários são sugestões e alguns se cruzam: na etapa 4, as frentes escolhidas são espalhadas com pelo menos 40 minutos entre uma e outra, dentro do horário do computador do cliente, e medidas depois (etapa 8).

| Frente | Foco | Fontes (do mapa) | Sugestão de agenda | Sensível |
|---|---|---|---|---|
| `noticias-do-dia` | O fato mais procurado do dia com ângulo do lugar (habilidade `pauta-trends-ganho-de-informacao` com a região do estado no Trends) | Trends do estado, órgãos do mapa | dias úteis 9h47 e 15h53 | depende |
| `politica` | O que a bancada federal do `<UF>`, os senadores, os deputados estaduais mais votados na cidade, o prefeito e os vereadores fizeram: voto, projeto, verba, agenda oficial. E o que muda para o morador | Câmara e Senado (APIs), `<assembleia>`, câmara municipal, diários oficiais, TSE | dias úteis 10h23 e 16h17 | sim |
| `servico-publico` | Obras, saúde pública (campanhas, mutirões), transporte, falta de água e de luz programada, Detran, IPVA, matrícula: o que o morador precisa fazer e até quando | Governo do estado, prefeitura, concessionárias, Detran | dias úteis 8h53 | não |
| `educacao-concursos` | Enem, Sisu, Prouni, Fies; matrícula da rede pública; concursos e seleções com inscrição aberta que valem para quem mora no lugar; resultado das escolas da cidade | Inep, MEC, secretarias, universidades e IFs da região, diários oficiais | diária 10h13; dias úteis 16h07 | não |
| `economia-local` | A economia principal da cidade (indústria, porto, agro, turismo), emprego (vagas do Sine e agência estadual), feiras, editais, cursos para quem empreende; e a novidade lá de fora que muda o pequeno negócio local | Mapa (economia), Sebrae do estado, federações de indústria e comércio, Sine, prefeitura | dias úteis 14h41 | não |
| `ciencia-tecnologia` | Pesquisadores, estudantes, startups e instituições do estado que viraram notícia no Brasil e no mundo | Universidades, IFs, fundação de amparo à pesquisa do estado, Capes, CNPq | dias úteis 10h56 | não |
| `esporte` | `<clubes>`: jogo de ontem, próximo jogo e escalação oficial; esporte olímpico e amador do estado (federações, atletas da cidade) | Federação estadual, CBF, federações de outros esportes, clubes | diária 12h53; resultado de jogo à noite: 6h12 do dia seguinte | não |
| `cultura-festas` | Guia antes (data, programação oficial, acesso, transporte, segurança) e resultado depois de cada festa do calendário | Turismo do estado e da cidade, prefeitura, organizadores | 2 vezes por semana e rodada extra na semana da festa | não |
| `sua-semana` | Série semanal: prazos, serviços, eventos e o que muda na semana que começa | Todas as frentes, diários oficiais, calendário do mapa | apuração sábado 15h37; publicação domingo 6h52 | não |
| `personagens` | Pessoas do lugar em evidência (esporte, cultura, ciência, negócios) com o "por que importa aqui" | Todas as frentes, imprensa nacional como pista | semanal, quinta 15h35 | não |
| `consumidor-golpes` | Golpe que está circulando no estado, alerta do Procon, direito do consumidor com caso do lugar | Procon estadual e municipal, polícia, bancos e operadoras (comunicados oficiais) | dias úteis 11h31 | não |
| `seguranca-transito` | Só serviço: interdição, operação, alerta da Defesa Civil, balanço oficial. Ocorrência com nome, só se o cliente pedir | SSP, polícias, PRF, Defesa Civil | dias úteis 7h47 | sim |
| `correcoes-do-leitor` | Checagem rápida dos envios do formulário de correção. Sem envio novo, encerra em uma linha | Formulário do site (painel) | diária 9h23 | não |
| `roteiro-resumo-do-dia` | Roteiro e teleprompter do vídeo do dia com as matérias de ontem (habilidade `video-do-cliente`, se o módulo de vídeo estiver instalado) | `conteudo/publicadas.md` | diária, 1 hora antes da gravação | não |

### Como escolher as 6 primeiras

1. Editorias vivas do site primeiro (etapa 1): se o portal já publica política e esporte, essas frentes entram.
2. Depois, a frente que mais traz busca no lugar: `servico-publico` e `educacao-concursos` costumam render em qualquer cidade.
3. `economia-local` quando a cidade tem uma economia forte e própria (polo industrial, porto, agro).
4. `sua-semana` quando o portal publica pouco no fim de semana: é uma matéria forte de domingo.
5. Deixe `personagens`, `ciencia-tecnologia` e `cultura-festas` para a segunda leva, depois da revisão da etapa 8, salvo festa grande nos próximos 30 dias.

## Adaptar a outro lugar (a mesma frente, outro estado)

| O que muda | Como resolver |
|---|---|
| Bancada e assembleia | Sempre do `<UF>` do mapa (APIs da Câmara e do Senado filtradas pelo estado; site da assembleia daquele estado). Nunca a bancada de outro estado. |
| Cidade da região metropolitana | Prefeitura e câmara da própria cidade. Os órgãos estaduais só quando agem nela. A capital, só quando o fato afeta a cidade (transporte metropolitano, hospital de referência, emprego). |
| Órgão que não existe no estado | Sai da frente (ex.: tribunal de contas dos municípios só existe em alguns estados). Não invente equivalente. |
| Calendário | Festas, clubes, período de chuva ou de seca e datas de IPVA são do estado. Festa junina pesa no Nordeste; outros estados têm as suas (rodeios, oktoberfests, festas de padroeiro, círio). |
| Fuso | Agendamento na hora do cliente; fonte nacional (Brasília) pode estar 1 ou 2 horas à frente. |
| Concorrentes | Os do lugar (mapa, seção 5). |
| Outro site do mesmo dono na região | Escreva na frente o que é dele (cidades, assuntos) em "Fora". As duas frentes não disputam a mesma pauta. |

## Regras do perfil

- Rascunho sempre em política, eleição, polícia com nome, saúde, justiça e finanças (regra geral da automação).
- Em ano de eleição, a frente `politica` segue as regras da Justiça Eleitoral (sem pesquisa sem registro, sem propaganda) e fica neutra. Na dúvida, rascunho e aviso ao cliente.
- Resultado de jogo, só com a fonte oficial (súmula, site da federação ou do clube).
- Matéria de festa nunca promete o que a programação oficial não confirma.
