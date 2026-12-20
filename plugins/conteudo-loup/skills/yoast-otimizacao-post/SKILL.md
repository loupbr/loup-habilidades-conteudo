---
name: yoast-otimizacao-post
description: Use para levar um post WordPress com Yoast SEO a SEO e Legibilidade verdes - campos e limites, estrutura do texto, como ler a análise no editor e a correção mais barata de cada item amarelo.
---

# Otimização com Yoast SEO

Use em site WordPress com **Yoast** (confirmado por `plugins-do-site-deteccao` ou anotado na linha editorial, `conteudo/linha-editorial.md`). Se o site usa Rank Math ou LB SEO, a habilidade é outra (`rank-math-otimizacao-post`, `lb-seo-otimizacao-post`): os plugins pontuam coisas diferentes. Nonce, cache, rascunho, mídia e validação de compartilhamento estão em `wordpress-rest-navegador`.

## 1. O alvo é verde, não 100

Qualquer nota que o Yoast pinte de verde serve, inclusive com **um item amarelo isolado** (distribuição da frase-chave, percentual de transição). Não gaste uma segunda passada atrás do 100: gaste na apuração. O aviso amarelo do Yoast Premium no editor é propaganda, ignore.

## 2. Campos e limites

| Campo | Regra |
|---|---|
| `_yoast_wpseo_focuskw` | Frase natural, repetível literalmente, 2 a 5 palavras. **Nunca usada antes no site** |
| `_yoast_wpseo_title` | **Máx. 60 caracteres** contando o sufixo do site. Frase-chave no começo (só este título; o da matéria é jornalístico, regra 6 de `regras-editoriais.md`) |
| `_yoast_wpseo_metadesc` | **120 a 130 caracteres**, com a frase-chave e um verbo de ação |
| `_yoast_wpseo_opengraph-title` | Até ~60 caracteres, **diferente do título SEO** |
| `_yoast_wpseo_opengraph-description` | 110 a 130 caracteres, com o dado mais forte da matéria |
| `_yoast_wpseo_opengraph-image` / `-image-id` | URL e id da imagem destacada. **O id vai como string** |
| `_yoast_wpseo_twitter-title` / `-description` | Versões mais curtas |
| `excerpt` | 2 frases, 150 a 205 caracteres |

**Meça o comprimento de todos os campos no próprio script da gravação** (`.length`), não depois. A metadescrição costuma nascer curta.

Os campos do Yoast **não aparecem na REST por padrão**. Se não gravarem (a resposta vem 200 e o campo some na releitura), preencha a caixa do Yoast no editor e clique em Atualizar (ver `wordpress-rest-navegador`, seção 5).

### Frase-chave: três armadilhas

- **Já usada antes:** o Yoast acusa. A variação tem de **mudar o foco**, não só reordenar palavras ("greve dos bancários" → "resultado da votação da greve" troca processo por desfecho). Em post que continua outro, um verbo de movimento ajuda ("alerta de chuva **avança**").
- **Sigla:** o Yoast normaliza `H-1B` para `h-1b`; confira que o slug bate.
- Preposições e acentos somem do slug sozinhos; não precisa tratar.

## 3. Estrutura que já nasce verde

- **800 a 950 palavras** (a contagem do Yoast fica ~15 abaixo da bruta).
- **Primeiro bloco é parágrafo, nunca título**, com a frase-chave na primeira frase.
- **4 a 6 `<h2>`**, `<h3>` para subdivisão, nenhum título vazio. Frase-chave em 30% a 75% dos títulos, nunca em todos.
- Pelo menos **uma lista**.
- **Densidade de 0,5% a 2,5%**: 6 a 8 ocorrências em 900 palavras, bem espalhadas. Use a **frase completa e literal** na abertura, num H2 e na conclusão; palavras soltas não contam.
- Parágrafos de **até 5 frases e 150 palavras**.
- **Pelo menos 30% das frases com palavra de transição**; **voz passiva em até 10%**.
- **2 a 3 links externos já no primeiro rascunho**: sem eles o Yoast marca "nenhum link de saída".

**Escreva em frases curtas desde o início.** Frases compostas (vírgula, travessão, "e") derrubam a legibilidade para ~60. Prefira o ponto final quando a frase passar de ~18 a 20 palavras.

**Conte antes de gravar**, com o texto num arquivo ou numa variável:

```js
const txt = c.replace(/<!--[\s\S]*?-->/g,' ').replace(/<[^>]+>/g,' ').replace(/\s+/g,' ').trim();
({ pal: txt.split(' ').length, kw: (txt.match(/<frase-chave>/gi)||[]).length });
```

## 4. Ler a análise

A nota só existe no editor. Abra `post.php?post=<id>&action=edit&nocache=<timestamp>` (o `nocache` é obrigatório, senão a análise vem da versão antiga), espere ~10 s e leia:

```js
const s = wp.data.select('yoast-seo/editor');
s.getResultsForFocusKeyword().overallScore
s.getResultsForFocusKeyword().results.filter(x => x.score > 0 && x.score < 8)
s.getReadabilityResults().overallScore
s.getReadabilityResults().results.filter(x => x.score > 0 && x.score < 8)
```

Antes de confiar na nota, confirme que o editor carregou a versão nova: `wp.data.select('core/editor').getEditedPostContent()` deve conter um trecho recém-gravado. Se a aba saiu do site e voltou, gere o nonce de novo antes de qualquer `fetch`.

## 5. Correção mais barata de cada item amarelo

| Item | Correção |
|---|---|
| Distribuição desigual da frase-chave | Inserir a frase no meio e no fim, não só na abertura |
| Frase-chave nos subtítulos | Colocar em mais um ou dois `<h2>` (mirar 40% a 50%) |
| Transição abaixo de 30% | Abrir mais frases com conectivo, inclusive itens de lista |
| Voz passiva acima de 10% | Reescrever em voz ativa, começando pelo agente |
| Parágrafo acima de 150 palavras | Dividir em dois blocos |
| Muitas frases acima de 25 palavras | Reescrever o parágrafo inteiro trocando vírgula, travessão e "e" por ponto final |
| Metadescrição longa | Cortar para ~123 caracteres |
| Nenhum link de saída | Faltaram os links externos no rascunho |

**Lista de itens curtos:** cada item conta como frase sem conector e derruba a transição. Agrupe 2 ou 3 itens por linha, cada linha começando com "Também", "Além disso", "Por fim".

## 6. Ordem de trabalho

1. Escrever fora do editor, em frases curtas, com links externos; medir por script.
2. Gravar como **rascunho** pela REST e reler com `?context=edit` (em especial os `-image-id`).
3. Abrir o editor com `nocache`, ler as duas análises e corrigir ainda em rascunho.
4. Publicar só se a linha editorial estiver em modo publicar e, sendo tema sensível, só se passar nas proteções e a opção `Assunto sensível em rascunho` não estiver em sim (ver `publicacao-checklist`); depois purgar o cache e validar o compartilhamento (`wordpress-rest-navegador`).

## 7. Relatar

Por post: nota de SEO e de Legibilidade, o item que ficou amarelo e por quê. Item amarelo isolado com os dois indicadores verdes é resultado aceito.
