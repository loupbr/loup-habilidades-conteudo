---
name: rank-math-otimizacao-post
description: Use para levar um post WordPress com Rank Math à nota máxima possível e para otimizar matéria publicada por outro autor sem inventar fato - o que vale ponto, como gravar, como achar o teste reprovado e o freio editorial.
---

# Otimização com Rank Math

Antes de usar, confirme que o Rank Math está **ativo** no site (`plugins-do-site-deteccao`). Chaves `rank_math_*` podem continuar na REST depois de o site trocar de plugin; se o SEO estiver no LB SEO ou no Yoast, use `lb-seo-otimizacao-post` ou `yoast-otimizacao-post`.

Serve para post novo e para post já publicado (inclusive de outro autor). Nonce, cache, purga e validação de compartilhamento estão em `wordpress-rest-navegador`.

## 1. O teto real

- **Content AI** (recurso pago) e **Table of Contents** (sem plugin de índice) nunca ficam verdes: o teto fica entre **79 e 83**. Abaixo de 79 há teste reprovado para caçar.
- `keywordNotUsed` zerado depois do rascunho gravado é o próprio post se detectando. Repetição de verdade: busque a frase e os slugs na REST.

## 2. O que vale ponto e costuma falhar

| Item | Regra |
|---|---|
| Frase-chave | 2 a 4 palavras de conteúdo, repetível literalmente, nunca usada antes no site |
| **Slug** | Contém a frase-chave **inteira, com as preposições** (`feira-do-livro-da-cidade`, não `feira-livro-cidade`). Vale ~6 pontos. Acima de ~75 caracteres reprova o tamanho da URL |
| Título SEO | Até 60 caracteres, frase-chave no começo, **com um número** (vale 1 ponto) |
| Metadescrição | 120 a 160 caracteres, com a frase-chave |
| **Alt da imagem destacada** | Contém a frase-chave **literal e inteira** (2 pontos) |
| Tamanho | Mínimo 600 palavras **pela contagem do Rank Math** (~6% abaixo da bruta). Mirar 650+ |
| Subtítulo | Frase-chave num H2 só quando ficar natural (a regra 6 de `regras-editoriais.md` manda; aceite perder esse ponto a forçar o subtítulo) |
| Densidade | 0,5% a 2,5%: para 900 palavras, 5 a 7 ocorrências literais, do começo ao fim |
| Links externos | 2 a 3 oficiais, **sem nofollow** (seção 4) |
| Primeiro bloco | Parágrafo, nunca título; lead de notícia, com a frase-chave só se couber natural |

Nota abaixo de 79: confira nesta ordem tamanho, frase-chave no slug, alt da imagem, número no título, frase-chave em subtítulo e links externos.

## 3. Ler e gravar

- **A nota só se lê no editor:** `wp.data.select('rank-math').getAnalysisScore()`. Campos: `getSerpTitle()`, `getSerpDescription()` (`getDescription()` volta vazio) e `getKeywords()`.
- **Gravar pela rota do próprio Rank Math** (funciona sem configuração extra, para post ou página):

  ```js
  await fetch('/wp-json/rankmath/v1/updateMeta', { method:'POST',
    headers:{'X-WP-Nonce':N,'Content-Type':'application/json'},
    body: JSON.stringify({ objectID:<id>, objectType:'post', meta:{
      rank_math_title:'…', rank_math_description:'…', rank_math_focus_keyword:'…',
      rank_math_facebook_title:'…', rank_math_facebook_image:'<url>',
      rank_math_facebook_image_id:'<id como string>', rank_math_twitter_use_facebook:'on' } }) });
  // resposta 200 {"slug":true,...}
  ```

  Pela rota `/wp/v2/posts`, `rank_math_*` só grava se exposto com `show_in_rest`. Releia pela página **logada** (`credentials:'include'`); a anônima só muda depois da purga.
- **Gravar pela REST não recalcula a nota.** Abra `post.php?post=<id>&action=edit&nocache=<timestamp>`, espere ~10 a 13 s e clique no botão **Salvar/Atualizar** da barra superior (em post ainda rascunho, "Salvar rascunho"). Só assim a nota nova é persistida.
- Ajuste fino no editor: `wp.data.dispatch('rank-math').updateSerpTitle(...)` (e `updateSerpDescription`, `updateKeywords`) e salvar pelo botão.
- OG é separado do título SEO (card mais chamativo sem mexer na busca); o Twitter repete o OG por padrão.

**Qual teste reprovou:** o cabeçalho mostra só "1 Erros". Abra o painel e expanda os acordeões:

```js
[...document.querySelectorAll('button')]
  .find(x => /rank ?math/i.test(x.getAttribute('aria-label')||'')).click();
[...document.querySelectorAll('.components-panel__body-toggle, button')]
  .filter(b => /SEO básico|Legibilidade|Adicional/i.test(b.innerText||''))
  .forEach(b => { if (b.getAttribute('aria-expanded')==='false') b.click(); });
[...document.querySelectorAll('.components-panel__body')]
  .filter(x => /SEO básico|Adicional|Legibilidade/i.test(x.innerText||''))
  .map(x => x.innerText).join('\n===\n');
```

## 4. Links externos e nofollow

- Com "links externos nofollow" ligado no site inteiro, quem libera é a lista **Domínios excluídos** (Configurações gerais › Links). **Casa por host exato:** `gov.br` não libera `ibge.gov.br`.
- Prefira um host já liberado a pedir um novo: duas páginas do mesmo domínio oficial valem tanto quanto dois domínios.
- Mudar a lista é configuração do site: só com o ok do cliente. Depois de salvar, recarregue e releia o campo (a tela pode falhar em silêncio) e confira o `rel` no HTML público.

## 5. Otimizar post de outro autor

**Como achar:** liste os posts publicados desde a última passagem e decida **pelos sintomas**, não pelo id do autor: frase-chave vazia, sem tags, uma categoria só, resumo vazio, nenhum link interno.

**Ordem:**

1. Frase-chave: se vazia, uma que **já esteja no slug publicado** (slug não se troca).
2. Título SEO, metadescrição, Facebook e Twitter; resumo nos tamanhos do site.
3. `alt` da imagem com a frase-chave, escrito **a partir do título e da legenda do autor**. **Não trocar a foto nem o crédito.**
4. Categorias: acrescentar a que falta, nunca remover a do autor. Tags: completar até 3 a 5 ligadas ao assunto (`regras-editoriais.md`, regra 7), existente primeiro.
5. Links internos 3 a 5 e externos 2 a 3 oficiais.
6. Tamanho até 600 palavras (Rank Math), só com os blocos permitidos abaixo; limpar parágrafo vazio e erro de digitação evidente.
7. Abrir o editor, Salvar/Atualizar, purgar e conferir a URL pública.

**Ampliar sem inventar fato**, só com quatro tipos de bloco:

- **Ficha ou linha do tempo** que só reorganiza fatos já no texto.
- **Aritmética** sobre números publicados.
- **Serviço genérico verificável** (telefone de emergência, onde consultar o sistema oficial).
- **Contexto do acervo:** parágrafo que remete a matérias já publicadas no site, com link para cada uma.

Nunca acrescentar declaração, causa provável, número de vítimas ou dado que não esteja no texto, no acervo ou em fonte primária aberta na sessão (`fonte-primaria-dados-abertos-br`). **Se não der para chegar a 600 sem inventar, pare e relate**: nota baixa é melhor que fato inventado na assinatura de outra pessoa.

Frase-chave ausente do corpo: complete a expressão onde o texto já fala do assunto e num H2, sem reescrever o autor.

**Freio editorial.** Post com crime, vítima identificada por nome (inclusive acidente), menor de idade, vídeo vazado ou conteúdo de choque recebe só **higiene mínima**: resumo, `alt`, categoria correta e tags. **Sem links internos, sem externos, sem ampliação.** Nota de 50 a 70 aí é o resultado correto. Registre a decisão.

**Nunca se mexe:** título do autor (só o título SEO), assinatura, foto, crédito, slug publicado (exceção: autorização do cliente, post recente e redirecionamento 301 conferido depois) e o juízo editorial do texto.

## 6. Relatar

Por post: nota antes e depois, o que foi acrescentado, o que ficou pendente e por quê (slug longo, freio editorial, texto sem matéria para ampliar).
