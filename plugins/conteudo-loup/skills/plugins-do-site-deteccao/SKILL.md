---
name: plugins-do-site-deteccao
description: Use antes de gravar SEO ou campos de redes em qualquer site WordPress - descobrir se o site usa plugin LB de SEO, Yoast ou Rank Math (e plugin de redes), e seguir o ramo certo.
---

# Qual plugin o site usa: detectar primeiro, depois gravar

Os sites mudam de plugin com o tempo. Uma chave de meta com o nome de um plugin que não está instalado é **descartada sem erro**: a REST responde 200 e nada grava. Por isso, nenhuma habilidade grava SEO ou redes sem antes detectar o plugin.

Habilidades de cada ramo:
- plugin LB de SEO (se o site tiver): `lb-seo-otimizacao-post`;
- Yoast: `yoast-otimizacao-post`;
- Rank Math: `rank-math-otimizacao-post`;
- operar pela REST: `wordpress-rest-navegador`.

Detecte em toda rodada, mesmo que a linha editorial (`conteudo/linha-editorial.md`) já diga qual é o plugin: vale o que o site mostra hoje.

## 1. Detectar (na aba do painel, com nonce)

O cliente entra no painel do WordPress no navegador, com a senha digitada por ele. Depois, numa aba do `/wp-admin`:

```js
const N = await fetch('/wp-admin/admin-ajax.php?action=rest-nonce').then(r=>r.text());
const H = {'X-WP-Nonce': N};
const pl = await fetch('/wp-json/wp/v2/plugins?_fields=plugin,name,version,status', {headers:H}).then(r=>r.json());
const ativo = re => pl.filter(p => p.status==='active' && re.test(p.plugin)).map(p => p.name+' '+p.version);
const post = (await fetch('/wp-json/wp/v2/posts?per_page=1&context=edit&_fields=id,meta', {headers:H}).then(r=>r.json()))[0];
const k = Object.keys(post.meta||{});
({
  seo: { lbseo: ativo(/^lb-seo\//), yoast: ativo(/^wordpress-seo(-premium)?\//), rankmath: ativo(/^seo-by-rank-math/) },
  social: { lb: ativo(/^lb-social\//) },
  chaves: {
    lbseo: k.some(x=>x.startsWith('_lb_seo_')), yoast: k.includes('_yoast_wpseo_focuskw'),
    rankmath: k.some(x=>x.startsWith('rank_math_')), lbsocial: k.some(x=>x.startsWith('_lb_social_'))
  }
});
```

A lista de plugins (`/wp/v2/plugins`) só responde para administrador. Se o usuário não for administrador, use o passo 5.

Como decidir:
1. **Plugin ativo + chaves na REST = ramo confirmado.** Grave só nas chaves desse ramo.
2. **Plugin ativo, mas sem as chaves na REST:** o plugin não expõe o meta. Yoast e Rank Math precisam de um trecho `register_post_meta` com `show_in_rest` (o Rank Math tem ainda a rota `rankmath/v1/updateMeta`). Siga a habilidade do ramo; sem caminho pela REST, preencha a caixa do plugin no editor e clique em Atualizar.
3. **Chave presente, plugin ausente:** é resto de dado de um plugin antigo. Não grave nela e não a tome como prova de que o plugin está lá.
4. **Dois plugins de SEO ativos ao mesmo tempo:** pare e avise o cliente. Os dois imprimem título, descrição, canonical e Open Graph duplicados.
5. **Sem acesso ao painel:** olhe o HTML público. O Yoast deixa o comentário `This site is optimized with the Yoast SEO plugin`; o Rank Math, `Rank Math`. Trate como hipótese até conferir no painel.
6. **Nenhum plugin de SEO:** grave título, conteúdo e resumo (`excerpt`) e avise o cliente que o site não tem plugin de SEO.
7. Anote no relatório da rodada o plugin de SEO e o de redes detectados, com a versão. Se for diferente do que está na linha editorial, atualize a linha editorial e avise o cliente.

## 2. Mapa dos campos de SEO

| O quê | Plugin LB de SEO | Yoast | Rank Math |
|---|---|---|---|
| Palavra-chave | `_lb_seo_foco` | `_yoast_wpseo_focuskw` | `rank_math_focus_keyword` |
| Título SEO | `_lb_seo_titulo` | `_yoast_wpseo_title` | `rank_math_title` |
| Variáveis do título | `{titulo} {separador} {site}` | `%%title%% %%sep%% %%sitename%%` | `%title% %sep% %sitename%` |
| Descrição | `_lb_seo_descricao` | `_yoast_wpseo_metadesc` | `rank_math_description` |
| Open Graph título/descrição | `_lb_seo_og_titulo`, `_lb_seo_og_descricao` | `_yoast_wpseo_opengraph-title`, `-description` | `rank_math_facebook_title`, `_description` |
| Open Graph imagem | `_lb_seo_og_imagem` (URL) | `_yoast_wpseo_opengraph-image` + `-image-id` (id como **texto**) | `rank_math_facebook_image` + `_image_id` (texto) |
| Twitter/X | `_lb_seo_tw_titulo`, `_tw_descricao`, `_tw_imagem` | `_yoast_wpseo_twitter-title`, `-description`, `-image` | `rank_math_twitter_*` (ou `rank_math_twitter_use_facebook: 'on'`) |
| Categoria principal | `_lb_seo_categoria_principal` | `_yoast_wpseo_primary_category` | `rank_math_primary_category` |
| Não indexar | `_lb_seo_noindex` | `_yoast_wpseo_meta-robots-noindex` | `rank_math_robots` |
| Canonical | `_lb_seo_canonical` | `_yoast_wpseo_canonical` | `rank_math_canonical_url` |
| Gravação pela REST | nativa (`meta` do post) | só com `show_in_rest` | `show_in_rest` ou `rankmath/v1/updateMeta` |
| Critério para publicar | análise do plugin sem item reprovado | SEO e Legibilidade verdes | nota do Rank Math |

Limites de tamanho: os da habilidade do ramo. As regras editoriais valem para os três: palavra-chave no começo do título SEO (só nele; o título do post é frase de notícia e nunca igual ao SEO, regra 6), Open Graph diferente do título SEO na forma, imagem JPEG abaixo de 600 KB e com pelo menos 600 px de largura.

Rotas de importação, sincronização ou gravação em lote que alguns plugins de SEO oferecem gravam em massa: **só com pedido do cliente**.

## 3. Campos de redes

Se o site tiver o plugin LB de redes, os campos ficam em `_lb_social_*`: pontos do carrossel (`_pontos`), legenda (`_legenda`), hashtags (`_hashtags`), roteiro de vídeo (`_roteiro`) e "não publicar" (`_nao`). Campos de estado do próprio plugin (vídeo, aprovação, fases, publicação): **só leia**.

Regras de conteúdo (iguais para qualquer plugin de redes): 3 a 5 pontos de até 140 caracteres, legenda de 1 a 3 frases, roteiro de 60 a 110 palavras terminando em "Leia no <nome do site>", "não publicar" ligado quando o nome de quem morreu ficaria em destaque.

Outro plugin de redes: leia as chaves dele na REST (passo 1) antes de gravar. Sem plugin de redes, pule esta parte.

## 4. Quando a detecção diverge do esperado

- Vale o que o site mostra hoje. Grave pelo ramo detectado e registre no relatório: "esperado X, site usa Y".
- Plugin que nenhuma habilidade conhece: **não grave**. Leia as chaves dele na REST, descreva o que achou e pergunte ao cliente. O post pode ir como rascunho sem os campos de SEO, com o aviso.
