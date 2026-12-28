---
name: validar-materias
description: Valida as matérias publicadas no site nas últimas 48 horas, de qualquer origem (automação na nuvem, rodada no computador ou pessoa), pelo Chrome do cliente, e corrige sozinha o que estiver errado. Confere fatos e números nas fontes citadas e conserta links quebrados, SEO incompleto e imagem sem crédito. Agrupa as matérias do mesmo assunto em série e mantém o guia do assunto (regra 9). Matéria de assunto sensível que estiver publicada volta para rascunho, com aviso. Use na tarefa agendada de validação, quando o cliente escrever "validar matérias", "validar publicadas", "conferir as matérias de hoje" ou "agendar validação".
---

# Validação das matérias publicadas

A automação pode publicar direto (a da nuvem publica por padrão, com a fonte citada pelo nome no texto e foto do Wikimedia Commons com o crédito na legenda). Esta habilidade é a segunda leitura: roda no Claude do computador do cliente, como tarefa agendada, abre cada matéria recente no Chrome e **corrige direto no WordPress** o que estiver errado. Não pergunta nada durante a rodada: decide pelas regras abaixo e conta tudo no relatório.

Leia antes: `automacao-conteudo` (regras que nunca mudam), `automacao-conteudo/computador-e-chrome.md` (Chrome, login, permissões) e `wordpress-rest-navegador` (como gravar pela REST).

## Regras

- **Nunca despublica nem apaga.** Matéria publicada continua publicada, corrigida. Não vai para a lixeira, não muda de endereço (`slug`) nem de data.
- **A exceção é a falha de proteção em assunto sensível.** Assunto sensível (política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade) **publicado continua publicado**, desde que passe nas proteções da regra 3 de `regras-editoriais.md`: sem nome de menor, sem dado pessoal exposto, imagem revisada, linguagem que não acusa. Falhou numa proteção: corrija o texto ou a imagem (tire o nome, o dado ou a acusação). Se não der para corrigir com fonte, a matéria volta para **rascunho** e o relatório avisa no topo, com o motivo e o link do rascunho. Se a linha editorial tiver `Assunto sensível em rascunho: sim`, o assunto sensível publicado volta sempre para rascunho. Quem decide publicar de novo é o cliente.
- **Corrigir com fonte, nunca de cabeça.** Fato ou número só muda quando a fonte citada (ou a fonte oficial original) mostra outro valor. Se a fonte não abre ou não traz o dado, o texto não muda: o trecho entra no relatório como "não conferido".
- **Afirmação sem fonte nenhuma que a confirme**: tire a frase (ou o número) do texto e registre. Se sem ela a matéria perde o sentido, ela vai para **rascunho** e o relatório explica. Isso não conta como despublicar: é a mesma regra do "sem fonte, sem matéria".
- **Mexer no mínimo.** Corrige o erro, não reescreve a matéria nem muda o tom. Título só muda se estiver errado (fato, número, nome), se passar do limite do SEO ou se falhar na conferência da regra 6 de `regras-editoriais.md`: título SEO igual ao do post ou vazio (escreva um título SEO próprio), título SEO acima de 65 caracteres (encurte), título do post com prefixo de formato ("Vídeo:", "Vídeo;") ou no molde "X: Y" (reescreva como frase de notícia, sem mudar o endereço). Em matéria de pessoa do site, mexa só no título SEO.
- **Matéria de pessoa do site** (autor que não é o usuário da automação): corrige do mesmo jeito, mas só o que é erro objetivo (fato, número, link, SEO, crédito). Estilo e opinião não se tocam.
- **Uma matéria por vez**, gravando e conferindo antes de ir para a próxima. Tudo pelo Chrome do cliente, logado no painel; senha o cliente digita, nunca a conversa.
- **Site respondeu 403, "acesso negado" ou página de bloqueio**: segue `wordpress-rest-navegador`, seção 1.2 (só pelo Chrome, devagar; 403 no Chrome = para na hora, não tenta de novo, avisa no relatório).

## 1. O que validar

1. Leia `conteudo/linha-editorial.md` (plugin de SEO, modo, autor, fontes proibidas) e `conteudo/validacao.md`, se existir.
2. Liste pela REST os posts **publicados** nas últimas 48 horas, de qualquer autor:
   `GET /wp-json/wp/v2/posts?status=publish&after=<agora menos 48 h, ISO>&per_page=50&context=edit&_fields=id,date,modified,link,title,content,excerpt,author,categories,featured_media,meta`
3. Pule o post que `conteudo/validacao.md` já marca como **validado** e que não foi modificado depois (compare `modified`). Post validado e depois editado por alguém volta para a fila.
4. Ordem: primeiro os de assunto sensível, depois os mais lidos ou mais recentes.

Sem post na janela: registre "nada a validar" e encerre.

## 2. Conferência de cada matéria

Faça os passos na ordem. Anote cada achado (o que estava, o que ficou, a fonte).

1. **Assunto sensível?** Pela categoria, pelo título e pelo texto. Sim: leia `Assunto sensível em rascunho` na linha editorial. Com `sim` e publicado: passa para rascunho (`status:'draft'`), anota e vai para a próxima matéria, sem corrigir o resto (quem revisa é o cliente). Com `não` ou sem a linha (padrão): confira as quatro proteções (menor de idade, dado pessoal, imagem, linguagem que não acusa), corrija o que falhar e siga a conferência normal; só vai para rascunho se a falha não puder ser corrigida com fonte.
2. **Fontes.** Ache os links de fonte (a seção **Fontes** no fim, quando houver, e os links no corpo). A matéria precisa de pelo menos uma fonte confiável. Sem link no texto, a fonte é o órgão citado pelo nome: confira na página oficial dele e nos links de `conteudo/publicadas.md`. Fonte da lista de proibidas da linha editorial: troque por fonte permitida com o mesmo dado, ou tire o trecho. **Bloco no fim** (`regras-editoriais.md`, regra 11): achou seção, lista ou parágrafo "Fonte:"/"Fontes", guarde os links no relatório, confira que o texto diz a origem pelo nome (se não disser, ponha numa frase) e só então tire o bloco. Tire também a linha "Foto: ..." do fim quando a legenda da foto já traz o crédito.
3. **Fatos e números.** Para cada dado concreto (número, data, valor, nome, cargo, lugar, prazo), abra a fonte citada e confira. Use `fonte-primaria-dados-abertos-br` quando a fonte for dado aberto. Diferente na fonte: corrija o texto e, se o erro estiver no título ou no resumo, corrija lá também. Nome de pessoa e de órgão escritos exatamente como na fonte oficial.
4. **Links.** Teste cada link do texto com uma leitura leve (`fetch` com `method:'HEAD'`, ou `GET` se o site recusar `HEAD`), um por vez:
   - quebrado (404, domínio fora do ar): troque pelo endereço novo da mesma página, se a própria fonte o mostrar; senão, pela página oficial equivalente; sem substituto, tire o link e deixe o texto;
   - link interno do site quebrado: troque por matéria do próprio site sobre o mesmo assunto;
   - link que redireciona para outro lugar que não a fonte (página inicial, propaganda): trate como quebrado.
   Nunca troque por link de concorrente da lista da linha editorial.
5. **Imagem.** A imagem destacada e as do corpo precisam de crédito na legenda (autor e licença, ou "Divulgação/<órgão>"). Foto do Wikimedia Commons: autor e licença como aparecem na página do arquivo no Commons. Sem crédito e com origem descoberta: escreva o crédito. Origem que não dá para descobrir ou sem licença: tire a imagem e ponha a imagem padrão do site (linha editorial), pela `imagem-licenca-verificada`. Texto alternativo (`alt`) vazio: preencha descrevendo a imagem.
6. **SEO.** Pela habilidade do plugin da linha editorial (`lb-seo-otimizacao-post`, `yoast-otimizacao-post` ou `rank-math-otimizacao-post`): palavra-chave foco, título de SEO e descrição preenchidos e dentro dos limites. Campo vazio: preencha a partir do título e do primeiro parágrafo. Rode `plugins-do-site-deteccao` uma vez por rodada antes de gravar SEO.
7. **Básico do texto.** Erro de digitação, palavra repetida, frase cortada, parágrafo duplicado, título com caixa ou pontuação errada. Corrija só o que é erro.
8. **Tabela e gráfico.** Tabela crua (`<table>` fora de `<figure class="wp-block-table ... lb-tabela">`, sem `thead` ou sem fonte) ou gráfico fora do padrão: converta pela `tabela-e-grafico`, seção 4, com as cores de `conteudo/marca.json` (sem o arquivo, leia a identidade antes). Não muda nenhum número. Vale também para matéria de autor humano: é correção de formato. Anote no registro "tabela convertida".
9. **Tags.** Matéria com menos de 3 tags: complete até 3 a 5 ligadas ao assunto (pessoas, lugares e temas do texto), pela `regras-editoriais.md`, regra 7: tag existente primeiro, crie a que faltar. Tag genérica com o nome do site: tire e troque por uma do assunto. Não tira tag certa que o autor pôs. Vale também para matéria de autor humano. Grave só o campo `tags` e anote "tags completadas".
10. **Links internos.** Matéria com menos de 2 links para matérias publicadas do próprio site: acrescente até 2 a 4, em palavras do texto, pela regra 8 de `regras-editoriais.md` (busca no índice, só publicadas, sem link para a própria matéria nem repetido, nunca "clique aqui"). Sem matéria relacionada, deixe como está e anote "sem link interno: nenhuma relacionada". Matéria de autor humano: só acrescente, sem mudar o texto; se já tem link interno bom, não mexe. Grave só `content` e anote "links internos acrescentados".
11. **Assunto em série (agrupar as relacionadas).** Feita a conferência das matérias da janela, agrupe-as por assunto, pela regra 9 de `regras-editoriais.md`. Para cada matéria, procure no índice do site (12 meses, publicadas **e rascunhos**) as que tratam do mesmo fato que continua: tags em comum (lugar + órgão ou tema) e palavras do título. Com 3 ou mais publicadas, é uma série. Para cada série:
    - **sem guia:** procure um rascunho de guia parado (com "[APURAR]" ou dado vencido) e complete esse. Se não houver, crie o guia pela regra 9, só com o que está nas matérias publicadas e nas fontes oficiais. Publique no modo da linha editorial; assunto sensível ou dado que não deu para conferir ficam em rascunho, com aviso no relatório;
    - **com guia:** confira se ele tem a etapa, as datas e o link da matéria mais nova; atualize o que faltar e a data de "Atualizado em";
    - **matérias da série:** a mais nova precisa do link para o guia no texto e do título do Google pela busca da etapa (regra 9). As antigas recebem, depois do primeiro parágrafo, a frase com link para o guia, se ainda não tiverem. Não reescreva o resto;
    - **pede decisão** (não faça, só relate): duas séries que parecem a mesma, matéria duplicada que devia virar uma só, juntar com redirecionamento.

    Grave só `content` (e o SEO da matéria mais nova) e anote "série: guia criado / atualizado / frase do guia em N matérias".

12. **Matéria com vídeo sem o formato "Vídeo".** Matéria da janela com vídeo no texto (bloco Incorporar do YouTube, bloco Vídeo com mp4, ou iframe do YouTube colado como HTML) e formato Padrão: grave só `format: "video"` (regra 10 de `regras-editoriais.md`) e anote "formato vídeo". Não mexe no texto nem na ordem dos blocos. Vídeo só como link no meio da frase, dentro de grupo ou colunas, ou matéria do editor clássico: não marca, e anota "vídeo fora de bloco: não sobe para o topo". O vídeo de apoio que aparece antes do vídeo da notícia vai para o relatório, para o cliente decidir; não troque a ordem sozinho.

## 3. Gravar a correção

1. Monte só os campos que mudaram (`content`, `title`, `excerpt`, `featured_media`, `tags`, `format`, `meta` do SEO) e grave com `POST /wp-json/wp/v2/posts/<id>` pela `wordpress-rest-navegador`. Não envie `status`, `slug` nem `date`, salvo na volta para rascunho.
2. Confira pela REST (`context=edit`) que gravou, e como visitante que a página abre (limpe o cache como a `wordpress-rest-navegador` ensina).
3. Duas tentativas de gravar com erro: pare a matéria, registre o erro (sem senha) e siga para a próxima.

## 4. Registro em `conteudo/validacao.md`

Crie o arquivo na primeira vez com o modelo abaixo. Uma linha por matéria conferida, mesmo sem mudança.

```markdown
# Validação das matérias publicadas

| Data da validação | Matéria (link) | Origem / autor | Resultado | O que mudou | Fontes conferidas |
|---|---|---|---|---|---|
| AAAA-MM-DD HH:MM | [Título](https://seusite.com.br/...) | nuvem / rodada / pessoa | validado / corrigido / rascunho (sensível) / rascunho (sem fonte) / não conferido | "48 mil" → "45 mil" (fonte X); link Y trocado; descrição SEO preenchida | link 1, link 2 |
```

Na coluna "O que mudou", escreva o antes e o depois de cada correção, curto. É assim que o cliente (e a Loup) acompanham o que a validação faz.

## 5. Relatório da rodada

Curto, nesta ordem:
1. **Voltaram para rascunho** (se houver): título, motivo, link do rascunho no painel. É a parte que o cliente precisa ver.
2. Quantas matérias foram conferidas, quantas corrigidas, quantas sem mudança.
3. As correções principais (fato ou número trocado, com a fonte).
4. **Assuntos em série:** cada série encontrada (assunto, quantas matérias, link do guia), o que foi feito (guia criado, atualizado, frase do guia acrescentada) e o que pede decisão do cliente.
5. O que ficou "não conferido" e por quê (fonte fora do ar, login pedido etc.).
6. O que o cliente precisa fazer (entrar de novo no painel, revisar rascunho).
7. A linha das versões: `Pacote conteudo-loup X, regras Y`, mais o aviso "atualize" quando houver versão nova (`automacao-conteudo`, seção 4.1).

## 6. Agendar a validação (`agendar validação`)

Uma tarefa agendada, pelo mesmo recurso das frentes (`configurar-editorias`, etapa 7), no modo de permissão **Automático**, testada com **Executar agora** antes de valer:
- **Nome**: `<site>: validação (todo dia <hora>)`.
- **Pasta**: a pasta do site.
- **Quando**: todo dia, uma vez no meio do dia e outra no fim da tarde, depois das ondas de publicação (ex.: 12h13 e 18h17). Pelo menos 40 minutos longe de qualquer frente, porque usam o mesmo Chrome; minutos quebrados, nunca hora cheia.
- **Texto**: "Use a habilidade validar-materias: confira as matérias publicadas nas últimas 48 horas, corrija o que estiver errado direto no site, confira as proteções do assunto sensível (e ponha em rascunho só as que não passarem, ou todas as sensíveis se a linha editorial pedir), agrupe as matérias do mesmo assunto em série e mantenha o guia de cada uma (regra 9), registre tudo em conteudo/validacao.md e me diga o que foi feito."

Anote a tarefa em `conteudo/frentes.md` (linha "validação") para a `revisar frentes` enxergar.

## Quando parar e avisar

Os mesmos casos da `automacao-conteudo` ("Quando parar e avisar"): login pedido, Chrome fechado, pedido de permissão, erro ao gravar duas vezes, 403. Salve o que já validou em `conteudo/validacao.md` antes de encerrar.
