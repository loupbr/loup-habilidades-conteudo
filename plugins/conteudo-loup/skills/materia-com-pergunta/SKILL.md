---
name: materia-com-pergunta
description: Use em toda matéria de dado, ranking, levantamento ou explicação para definir a pergunta e o leitor antes de escrever, exigir tese no lead, apurar as variáveis vizinhas, atender leigo, intermediário e especialista, e passar no teste do leitor antes de publicar.
---

# Matéria com pergunta

Matéria que só "lança o número" não serve a ninguém. As críticas comuns de leitores: "qual o objetivo?", "explique primeiro o que é", "por que essas cidades estão no topo?", "e o que eu faço com isso?". Esta habilidade decide **por que** a matéria existe e **como chega a cada leitor**.

Antes, leia a linha editorial (`conteudo/linha-editorial.md`); se não existir, use primeiro `automacao-conteudo`. Para apurar, use `fonte-primaria-dados-abertos-br`.

## 1. Antes de abrir a base

Escreva:
1. **As 3 perguntas de quem nunca ouviu o termo:** o que é, por que existe, isso me afeta?
2. **Pergunta principal,** como o leitor faria ("por que aqui se aluga menos que no resto do país?"). Tema não é pergunta.
3. **Leitor principal:** morador, comprador, comerciante, produtor, gestor, estudante, cliente da empresa.
4. **Uso:** o que ele faz com a resposta (decide, compara, cobra, consulta o próprio caso).

Sem os quatro, a pauta não segue.

## 2. Três leitores, nesta ordem

- **Leigo** (título, lead, primeiro intertítulo): o que é, por que existe, se o afeta. Termo técnico definido antes da primeira tabela, num bloco "O que é [termo] e por que...".
- **Intermediário** (meio): quanto, de onde vem, quem decide, em que pode ser usado, como consultar o próprio caso.
- **Especialista** (fim): série histórica, comparação, cruzamentos e método.

O leitor desiste na primeira camada não atendida.

## 3. Variáveis vizinhas

Apure antes de escrever o que o leitor vai perguntar logo depois do número principal.
- **De dado** (ex.: moradia): situação do imóvel, imóveis vagos, variação da população, preço.
- **De regra** (obrigatórias em dinheiro público): há desconto no repasse? Em que a lei permite gastar? Quem fiscaliza e onde consultar?

Vizinha óbvia que ficou de fora: diga por quê.

## 4. Topo do ranking e hipóteses

- Os primeiros colocados têm a **origem explicada com fonte** (atividade, programa, decisão judicial, critério legal). Antes de escrever "hipótese", procure a base oficial que responde.
- **Separe o extra do recorrente** (retroativo, acordo, receita fora do comum) e diga até quando vai.
- Antes de cruzar dados, escreva as 2 ou 3 explicações mais prováveis e a base que testa cada uma. No texto: tendência em palavras, comparação de medianas (explicando o termo), uma exceção citada; coeficiente só na apuração.
- **Se a base não explica,** não termine na ressalva: cruze outra base, traga uma fonte com nome e cargo, ou apresente a hipótese como hipótese. Entrevista necessária vira sugestão para o cliente.

## 5. Escrita

- **Título que o leitor vê:** frase de notícia com sujeito e verbo, que conta o achado ("Sua cidade recebe menos do repasse X do que a vizinha; veja quanto"), sem o molde "Tema: número" e com no máximo um número (`regras-editoriais.md`, regra 6). O molde "termo: promessa" ("Repasse X: o que é e quanto sua cidade recebe") fica só para o título do Google, que começa pela palavra-chave, tem até ~60 caracteres e nunca é igual ao do leitor. O título de compartilhamento pode ser pergunta ao leitor sobre o caso dele, nunca de contagem ("Quantos morrem..."). Sem caça-clique.
- **Lead:** a 1ª frase define o termo ou afirma a tese; a 2ª traz o achado, com no máximo dois números da mesma base.
- **Linha fina** conta a conclusão. **Intertítulos afirmam**, não só rotulam.
- **Um parágrafo, uma base.** Sem jargão de relatório. Conectivo só com função, não para agradar a nota de legibilidade do plugin de SEO.
- Não copie texto de outro site: só citação curta, com o nome do veículo.

### 5.1 Número certo na vitrine

Quem vê o link no WhatsApp só lê título, descrição de compartilhamento e foto.
- **Taxa antes de total** no título, linha fina, compartilhamento e redes. Total só no corpo, depois da taxa, por ano. Soma de vários anos nunca é manchete.
- **Vitrine fiel à tese** do lead: muda a forma, nunca o tom nem o número.
- **Morte e doença:** nada de "quantos morrem" ou "mata X"; use "mortalidade", "taxa de mortes". Nome de quem morreu nunca no título nem no card. Esses assuntos saem **sempre como rascunho**.
- **"Moradores de", não gentílico,** quando a base conta por residência.
- **Comparação entre estados ou no tempo** com taxa ajustada por idade ou com o aviso "taxa bruta" na mesma frase.

## 6. Estrutura mínima

1. Lead com definição ou tese, e bloco "O que é..." se houver termo técnico.
2. Seções-resposta com tabela ou gráfico no texto, já no HTML da `tabela-e-grafico` (nunca `<table>` solta).
3. Origem do topo do ranking e o que é temporário.
4. Regras de uso e desconto, com a lei lida e com link (dinheiro público).
5. **"Como saber o da sua cidade"** (ou do seu caso): lista completa ou passo a passo com link da base e régua de comparação.
6. **"O que isso quer dizer para quem..."**: dado e ressalva, nunca recomendação de investimento.
7. Camada do especialista.
8. **"O que os dados não respondem"** e que fonte responderia.
9. **"Como apuramos":** bases, datas, margem de erro.
10. Links para matérias do site sobre o tema.
11. Fecho convidando o leitor a participar (em pauta de morte, fechar com serviço).

## 7. Teste do leitor (portão final)

Responda **citando a frase do texto que comprova cada "sim"**; sem frase, é "não":
1. Leigo entende título e 1º parágrafo sem conhecer o termo?
2. Leigo sabe se o assunto o afeta?
3. Intermediário chega a uma conclusão nova (quanto, de onde vem, o que fazer)?
4. Intermediário sabe consultar o próprio caso?
5. Especialista encontra série, comparação e método?
6. Título e descrição de compartilhamento (cole os dois) levam a tese do lead, com taxa e sem total acumulado?

Um "não" devolve a matéria para reescrita. Confira também: categoria principal igual ao recorte (só categorias do site), autor compatível com o assunto ou assinatura da Redação, assunto dentro da linha editorial.

## 8. Matéria criticada por leitor

1. Ligue cada crítica a uma seção acima e apure o que faltou na fonte primária.
2. Corrija mantendo a URL; título, descrição, compartilhamento e redes acompanham. Crítica vinda do card começa pela vitrine (5.1), depois limpeza de cache e nova leitura do link no Depurador de Compartilhamento do Facebook.
3. Registre a data da atualização no rodapé, sem o nome do leitor.
4. Anote na linha editorial a regra que faltou.
