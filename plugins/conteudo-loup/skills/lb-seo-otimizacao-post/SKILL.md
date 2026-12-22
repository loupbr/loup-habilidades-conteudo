---
name: lb-seo-otimizacao-post
description: Use para otimizar um post ou página em site WordPress que usa o plugin LB SEO (caixa SEO (LB)) - palavra-alvo, título, descrição, Open Graph e Twitter, conferindo pela análise do plugin e pelo HTML público.
---

# Otimização no LB SEO

Use quando `plugins-do-site-deteccao` (ou a linha editorial, `conteudo/linha-editorial.md`) indicar o **LB SEO**. Com Yoast ou Rank Math, use `yoast-otimizacao-post` ou `rank-math-otimizacao-post`. Chaves `_yoast_*` ou `rank_math_*` que sobram na REST são resto de plugin antigo: não grave nelas. Não há "nota verde": a medida é a `seo.nota` do plugin mais o HTML público. Nonce, cache e compartilhamento: `wordpress-rest-navegador`.

## Gravação pela REST

Nonce em `GET /wp-admin/admin-ajax.php?action=rest-nonce`; depois `POST /wp-json/wp/v2/posts/<id>` (ou `/pages/<id>`) com `X-WP-Nonce` e `{"meta": {...}}`:

- `_lb_seo_foco`: uma palavra-alvo só.
- `_lb_seo_titulo`: até ~60 caracteres, palavra-alvo no começo. Variáveis `{titulo}` `{site}` `{separador}` `{categoria}` `{autor}`; vazio = modelo do tipo de conteúdo.
- `_lb_seo_descricao`: 120 a 160 caracteres, palavra-alvo + motivo para clicar; vazio = resumo.
- `_lb_seo_og_titulo` e `_lb_seo_og_descricao`: diferentes do título SEO na forma, mesma tese do lead. `_lb_seo_og_imagem`: URL de JPEG com menos de 600 KB e no mínimo 600x315, trocada sempre que trocar a destacada. `_lb_seo_tw_*` espelham o OG.
- `_lb_seo_tipo_pagina` e `_lb_seo_artigo_tipo` (NewsArticle, Article, BlogPosting): deixar em auto, salvo necessidade clara.
- `_lb_seo_titulo_trilha`, `_lb_seo_noindex` (1 noindex, 2 forçar index), `_lb_seo_nofollow`, `_lb_seo_canonical`, `_lb_seo_categoria_principal`: só com motivo.

Campos de redes do plugin detectado (ex.: LB Social, se o site tiver) vão no mesmo pedido. **Releia** (`context=edit&_fields=id,meta`). Se não gravou, preencha a caixa "SEO (LB)" no editor, clique em Atualizar e anote a falha.

## Conferência

1. `POST /wp-json/lb/v1/seo/analisar` com `{post_id}` e nonce: `seo.nota` e os itens foco, tam_titulo, tam_descricao, tam_texto, destaque e leitura. Aprovado = nenhum item reprovado.
2. HTML público: `<title>`, meta description, canonical, `og:*` e JSON-LD. Página montada por template pode dar "0 palavras" na análise: julgue pelo HTML.
3. Se o HTML não refletir, purgue o cache ou confira com um parâmetro de busca único.

## Regras

- Portal de notícia: só o título SEO (o do Google) começa pela palavra-alvo e pode usar "palavra-alvo: complemento"; o título da matéria é frase de notícia com sujeito e verbo, sem esse molde, sem prefixo ("Vídeo:") e com no máximo um número. `_lb_seo_titulo` nunca fica vazio nem igual ao título do post, e passa de 65 caracteres nunca (conferência da regra 6). Site de empresa: palavra-alvo ligada ao serviço da página, conforme a linha editorial.
- Palavra-alvo só onde soa natural (`regras-editoriais.md`, regra 6): de preferência no lead e uma ou duas vezes no texto; H2 não precisa conter. Nunca "Palavra-chave: ..." no começo de frase, título ou subtítulo. Links internos em palavras do texto, pela regra 8.
- Reescrita mantém o slug. Não inventar fato nem prometer posição.
- Relatar: nota do LB SEO, campos gravados e pendências.
