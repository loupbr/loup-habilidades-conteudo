---
name: wordpress-rest-navegador
description: Use para criar e editar posts no WordPress do cliente pela REST API dentro do Chrome do cliente (extensão Claude in Chrome), com o cliente logado no painel - nonce, cache, rascunho e publicação, mídia, meta do plugin de SEO detectado e validação de compartilhamento.
---

# WordPress pela REST API no navegador

Use quando a matéria vai para o site WordPress do cliente. O trabalho acontece no **Chrome do cliente**, pela extensão Claude in Chrome (ferramentas `mcp__claude-in-chrome__*`, carregadas numa busca só), no perfil da empresa, com o cliente já logado no painel. O navegador embutido do app do Claude é só o plano B, quando o Chrome não está disponível. O cookie da sessão autentica as chamadas; não há senha nem chave de API na conversa.

Outras habilidades:
- qual plugin de SEO e de redes o site usa (detectar antes de gravar meta): `plugins-do-site-deteccao`;
- campos e nota do plugin de SEO: `lb-seo-otimizacao-post`, `yoast-otimizacao-post` ou `rank-math-otimizacao-post`;
- conferência final antes de publicar: `publicacao-checklist`.

## 0. Login: o cliente entra, a habilidade nunca vê a senha

1. Leia o endereço do site em `conteudo/linha-editorial.md` e abra `https://seusite.com.br/wp-admin/` numa aba nova do Chrome.
2. Se aparecer a tela de login, **pare e peça ao cliente que digite ele mesmo usuário e senha** no navegador, marcando "Lembrar-me" (e o código de dois fatores, se houver). Numa rodada agendada, ninguém está olhando: encerre e avise no relatório qual conta precisa de login. Diga em uma frase: "Entre no painel do seu site nesta aba; eu não vejo nem guardo a senha."
3. **Nunca** peça, aceite, repita ou guarde senha, senha de aplicação, token ou chave colados na conversa. Se o cliente colar uma, diga que não vai usar, peça que a apague do chat e troque essa senha no painel.
4. Se o painel não estiver em `/wp-admin/` (endereço de login personalizado), pergunte ao cliente qual é e anote na linha editorial.

## 1. Uma aba dedicada ao painel e o nonce

A aba do painel guarda o nonce e as variáveis de `window`. Navegar essa aba para outro domínio derruba tudo: use outras abas para pesquisar fontes. Crie a sua própria aba (não use as que o cliente deixou abertas) e feche-a no fim.

Padrão de chamada, de qualquer tela do painel:

```js
window.__N = window.__N || wp.apiFetch.nonceMiddleware.nonce || wpApiSettings.nonce;
await fetch('/wp-json/wp/v2/posts?cb=' + Date.now(), {
  credentials: 'same-origin',
  headers: { 'X-WP-Nonce': window.__N },
  cache: 'no-store'
}).then(r => r.json());
```

- A rota estável é `wp.apiFetch.nonceMiddleware.nonce`; `wpApiSettings.nonce` só como reserva (já deu `ReferenceError` em algumas telas).
- Tela sem `wp.apiFetch` (ex.: Painel inicial): `await fetch('/wp-admin/admin-ajax.php?action=rest-nonce').then(r=>r.text())`.
- **Mande o `X-WP-Nonce` em toda chamada, inclusive leitura.** Sem ele, a leitura pode vir desatualizada logo depois de uma gravação. Nunca confira uma gravação com leitura sem nonce.
- **Depois de qualquer navegação da aba, gere o nonce de novo** e reconstrua o que estava em `window`.
- **Conteúdo longo em duas chamadas:** guarde o HTML numa global (`window.__CT = \`...\``), confira tamanho e contagens, e só na chamada seguinte faça o POST.
- **A data é a do site.** Antes de decidir "hoje" ou "ontem", use `new Date()` na aba do painel.

### 1.1 Limites das ferramentas do navegador

- `DOMParser` pode falhar em página que exige `TrustedHTML`: use regex.
- O JavaScript da ferramenta tem teto de ~45 s, e resposta grande estoura a ferramenta: devolva só o necessário.
- Resposta com texto parecido com endereço (`chave=valor`, `?`) pode ser bloqueada: troque antes de devolver (`.replace(/=/g,'(eq)')`).
- `window.open` sem clique de verdade volta `null` ou abre na mesma aba, perdendo o que estava em `window`. Não conte com pop-up.
- Não faça POST de uma aba de outro site para o painel, nem tente contornar bloqueio da ferramenta.

### 1.2 O site do cliente só pelo Chrome, devagar e com índice guardado

Muitos sites ficam atrás de um firewall (ModSecurity, cPGuard, Cloudflare, plugin de segurança) que barra IP de nuvem e de proxy e também quem faz muitas chamadas seguidas. Já aconteceu: a leitura do site por fora do Chrome levou 403 com página de bloqueio, enquanto o Chrome do cliente seguia funcionando.

- **Ler o site do cliente, sempre pelo Chrome logado**, com `fetch` dentro da aba do painel (padrão da seção 1). Isso vale para matérias, categorias, busca de repetidos e páginas públicas. **Nunca** use `WebFetch`, `curl`, script nem outro leitor da internet contra o site do cliente: eles saem por IP de nuvem, que o firewall barra, e o bloqueio parece defeito do site. `WebFetch` é para fontes externas (`fonte-primaria-dados-abertos-br`).
- **Ritmo:** no máximo uma chamada por vez, com pausa de 1 a 2 segundos entre elas (`await new Promise(r => setTimeout(r, 1500))`), e no máximo 20 chamadas ao site por minuto. Gravação também conta.
- **Menos chamadas e maiores:** `per_page=100` com `_fields` (só os campos que vai usar), em vez de várias páginas pequenas. Não repita a mesma consulta na rodada.
- **Índice guardado:** mantenha `conteudo/indice-site.json` com as matérias do site (`id`, `date`, `modified`, `status`, `title`, `link`, `categories`), rascunhos inclusos. Na primeira vez, monte com poucas chamadas de `per_page=100`; nas seguintes, traga só o que mudou (`modified_after=<o "atualizado_em" do índice>`, `orderby=modified`, `status=publish,draft,pending,future`, `context=edit`) e grave `atualizado_em`. Para conferir se o assunto já saiu, procure primeiro no índice e em `conteudo/publicadas.md`; a busca no site (`search=`) é a reserva, com um termo só por vez.
- **403, "acesso negado" ou página de bloqueio:**
  1. A resposta veio de fora do Chrome (`WebFetch`, terminal)? Não é o site que bloqueou o cliente: o firewall barrou o IP de nuvem. Não repita por fora; siga pelo Chrome.
  2. Veio do Chrome? Pare na hora, sem tentar de novo, nem pelo `?rest_route=`, nem por outra rota. Salve o que já fez e escreva no relatório: o horário, a chamada que deu 403 (sem o nonce) e o texto da página de bloqueio. Peça ao cliente: "Abra um chamado no Portal com este relato." Só escreva que a Loup já foi avisada se a habilidade de fato avisou.

## 2. Cache: assuma três camadas

1. **REST:** GET pode vir de cache. Sempre `cb=${Date.now()}`, `cache:'no-store'` e nonce.
2. **Painel:** ao reabrir o editor, use `post.php?post=<id>&action=edit&nocache=<timestamp>`, senão a análise de SEO carrega a versão antiga.
3. **Página pública tem duas versões.** Logado, o servidor responde sem cache. Anônimo, o CDN ou o plugin de cache serve uma cópia, **e é essa que o Google, o Facebook e o WhatsApp recebem.**
   - O que o robô vê: `fetch(url, { credentials:'omit', cache:'no-store' })` e o cabeçalho `cf-cache-status` (Cloudflare) ou `x-litespeed-cache` (`hit`/`miss`).
   - Leitura logada (`credentials:'include'`) mostra a versão nova antes da purga: use para conferir a gravação.

**Editor de blocos:** nunca alimente `wp.data.dispatch('core').receiveEntityRecords(...)` com dado lido da REST; se vier desatualizado, sobrescreve o certo. Para corrigir, use `editEntityRecord` + `saveEditedEntityRecord`.

## 3. Criar, rascunho e publicação

**Antes de todo POST com `content`:** confira tabelas e gráficos pela `tabela-e-grafico`, seção 4. `<table>` solta não vai para o site.

**Tags antes de gravar** (`regras-editoriais.md`, regra 7): o POST leva `tags` com 3 a 5 IDs. Para cada termo (pessoa, lugar, tema), procure `GET /wp-json/wp/v2/tags?search=<termo>&_fields=id,name,count&per_page=20` e use a tag existente; se não houver, crie com `POST /wp-json/wp/v2/tags` (`{name}`) e use o `id` devolvido. Uma chamada por vez, no ritmo da seção 1.2. Com menos de 3 IDs, não grave como pronta: fica em rascunho e o relatório diz por quê. Depois de gravar, confira pela REST (`?_fields=id,tags&context=edit`) que as tags ficaram.

**Títulos antes de gravar** (`regras-editoriais.md`, regra 6): no mesmo script do POST, compare `title` com o título SEO do plugin detectado (`_lb_seo_titulo`, `_yoast_wpseo_title` ou `rank_math_title`) e meça com `.length`. Barre a gravação, corrija e confira de novo quando:

- os dois forem iguais (ignorando maiúsculas e espaços), ou o título SEO estiver vazio ou só com o modelo do plugin (`{titulo}`, `%%title%%`, `%title%`);
- o título SEO passar de 65 caracteres;
- o `title` começar com prefixo de formato ("Vídeo:", "Vídeo;", "Fotos:", "Veja:") ou seguir o molde "X: Y" (tema, dois-pontos, complemento). O título do leitor é frase de notícia com sujeito e verbo; o molde com dois-pontos fica só no título SEO.

```js
const seo = meta._lb_seo_titulo ?? meta._yoast_wpseo_title ?? meta.rank_math_title ?? '';
const norm = s => s.trim().toLowerCase().replace(/\s+/g, ' ');
const erros = [];
if (!seo || /^\{titulo\}|^%%?title%%?/.test(seo.trim()) || norm(seo) === norm(title)) erros.push('títulos iguais ou SEO vazio');
if (seo.length > 65) erros.push(`título SEO com ${seo.length} caracteres`);
if (/^(v[íi]deo|fotos?|veja|ao vivo)\s*[:;]/i.test(title)) erros.push('prefixo de formato no título');
if (/^[^:"“]{3,70}:\s(?!["“])/.test(title)) // dois-pontos antes de citação ("Prefeito diz: “...”") passa erros.push('título do leitor no molde "X: Y"');
if (erros.length) throw new Error('Não gravar: ' + erros.join('; '));
```

**Padrão: rascunho.** Publicar direto quando a linha editorial disser **modo publicar**. Assunto sensível (política, eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade) segue o mesmo modo, **depois de passar nas proteções** da regra 3 de `regras-editoriais.md`; só fica em rascunho se a linha editorial tiver `Assunto sensível em rascunho: sim`. Volume: o total do dia da linha editorial, somando todas as frentes (`controle-volume-rodada`).

1. **Crie o rascunho completo pela REST** (`status:'draft'`): `title`, `content`, `excerpt`, `slug`, `categories`, `tags`, `featured_media`, `meta` e `author`, e `format: "video"` quando a matéria tem vídeo no texto (`regras-editoriais.md`, regra 10). Com o rascunho bem montado, o editor só serve para revisar e publicar.
2. Abra o editor (`post.php?post=<id>&action=edit&nocache=<ts>`) e espere ~10 s.
3. **Publicar é clique no botão, não JavaScript.** Ache o botão "Publicar" da barra superior (`find` + clique pelo `ref`). O painel lateral abre com um segundo "Publicar", que às vezes fica fora da tela porque a animação não termina. Destrave:

   ```js
   const p = document.querySelector('.editor-post-publish-panel');
   p.style.setProperty('animation','none','important');
   p.style.setProperty('transform','none','important');
   p.style.setProperty('right','0px','important');
   p.style.setProperty('left','auto','important');
   ```

   Se precisar clicar por coordenada: aumente a janela (ex.: 1600x900), **tire screenshot antes do primeiro clique** e confira a escala do screenshot. Volte o tamanho normal no fim.
4. **Post já publicado:** o botão da barra é **Salvar/Atualizar**. É ele que faz o plugin de SEO recalcular a nota depois de uma edição pela REST.
5. Clicar duas vezes na mesma coordenada fecha o painel sem publicar. Se a confirmação não vier, novo screenshot antes de clicar de novo, e `ref` novo a cada clique.
6. **Se o clique de publicar for bloqueado pela ferramenta ou pelas permissões, não insista nem procure outro caminho.** Deixe o rascunho pronto e diga ao cliente o passo manual: abrir o editor, Publicar, limpar o cache, conferir.
7. **Confirme pela REST:** `?include=<ids>&_fields=id,status,link,author,date&context=edit`. Se pedir dois ids e vier um só, o outro continua em rascunho.

**Editar `content` e `meta` de post já publicado pela REST** é o caminho para correções, links internos e notas de atualização. Toda correção de fato em matéria publicada leva uma nota de atualização no texto.

**Trocar slug de post publicado:** só com autorização do cliente e em post recente. O WordPress guarda o slug antigo e redireciona com 301; confira com `fetch(antiga, {credentials:'omit', redirect:'follow'})` e `r.redirected`.

## 4. Mídia

Só suba imagem com licença verificada e fonte anotada (`imagem-licenca-verificada`). Nunca imagem gerada por IA de pessoa real.

- Suba em `/wp-json/wp/v2/media` com um `FormData` contendo um `File` já nomeado e preencha os **quatro campos**: título, texto alternativo, legenda (o que mostra + crédito) e descrição.
- Grave os campos com `Content-Type: application/json; charset=utf-8`, **com acento**, e confira com leitura autenticada.
- **Nome do arquivo descreve a cena, com sufixo** (`colheita-soja-fazenda.jpg`). **Nunca só o nome de uma cidade ou categoria:** o slug do anexo pode tomar a URL de uma categoria inteira.
- Redimensione antes de subir: `createImageBitmap` + `OffscreenCanvas` + `convertToBlob`.
- **Arte criada por você** (card, imagem de OG sem pessoa): desenhe num `<canvas>` na própria aba (fontes do tema via `new FontFace(...)`), gere `canvas.toBlob(r,'image/jpeg',.9)`, mostre uma prévia para o screenshot, faça o POST e remova a prévia. Sai mais barato que mandar a imagem em base64.

## 5. Campos de meta e Open Graph

**Antes de gravar meta de SEO ou de redes, detecte o plugin** (`plugins-do-site-deteccao`): plugins ativos em `/wp/v2/plugins` e chaves presentes em `?context=edit`. Grave só nas chaves do plugin detectado.

| Plugin | Como grava | Como confere |
|---|---|---|
| **LB SEO** | nativo: `meta` com `_lb_seo_*` no mesmo POST do post | `POST /wp-json/lb/v1/seo/analisar` + HTML público |
| **Yoast** | só se o site expõe os campos com `show_in_rest`; senão, caixa do Yoast no editor + Atualizar | análise no editor + HTML público |
| **Rank Math** | rota `rankmath/v1/updateMeta` | nota no editor + HTML público |

- **Meta não registrado na REST é descartado sem erro:** a resposta vem 200 e o campo não grava. Vale para muitos campos de plugin (SEO, OG, subtítulo do tema, categoria principal). Sempre releia em `?context=edit`. Se não gravar, preencha a caixa no editor e clique em Atualizar.
- **Campos `-image-id` vão como string.** Número volta vazio na releitura, sem erro.
- **Meça o comprimento no script da gravação** (`.length`). Yoast: título até 60 com o sufixo, descrição 120 a 130. LB SEO e Rank Math: título até ~60, descrição 120 a 160.
- **Chave de plugin antigo listada na REST não prova que o plugin está ativo.** Não grave nela.
- **Título de OG diferente do título SEO** quando o plugin permite. Se saírem iguais na página pública, o OG não pegou.
- **Capa com página estática:** a imagem de compartilhamento da home se troca na página definida como inicial (`/wp/v2/settings` → `show_on_front:'page'`). Arte de OG: 1200x630, marca centralizada (o WhatsApp corta a miniatura em quadrado no centro).

## 6. Purga de cache depois de publicar

O plugin de cache costuma limpar a capa sozinho, mas **o CDN à frente não é avisado**: o leitor continua vendo a versão velha até o cache expirar. Troca de meta pela REST também **não** limpa o cache da página.

- Os links de purga ficam na barra do painel ou na tela do plugin, com nonce que muda a cada carregamento. **Use o `href` inteiro do link**:

  ```js
  [...document.querySelectorAll('a')].filter(a => /purge|LSCWP_CTRL/.test(a.href)).map(a => a.href)
  ```

- No LiteSpeed Cache, o nonce é `LSCWP_NONCE` (não `_wpnonce`); os alvos são `purge_all_lscache` (servidor) e `LSCWP_CTRL=CDN\Cloudflare` + `purge_all` (CDN).
- **Se só o CDN precisa ser limpo, purgue só o CDN:** a purga geral deixa o site mais lento até o cache se refazer.
- O aviso de sucesso pode não aparecer e a purga ter funcionado: confie no cabeçalho da validação abaixo, não repita.
- Se o cliente preferir purgar ele mesmo, diga exatamente o que purgar e por quê.

## 7. Validação de compartilhamento, na URL pública e anônima

Purgue o CDN antes e espere ~20 s.

```js
const r = await fetch(link, { credentials:'omit', cache:'no-store' });
const h = await r.text();
const pick = re => (h.match(re) || [])[1];
const og = {
  title: pick(/property="og:title" content="([^"]*)"/),
  desc:  pick(/property="og:description" content="([^"]*)"/),
  image: pick(/property="og:image" content="([^"]*)"/),
  card:  pick(/name="twitter:card" content="([^"]*)"/)
};
const img = await fetch(og.image, { credentials:'omit', cache:'no-store' });
const blob = await img.blob();
({ cf: r.headers.get('cf-cache-status'), ls: r.headers.get('x-litespeed-cache'), og,
   imagem: { status: img.status, tipo: blob.type, kb: Math.round(blob.size/1024) } });
```

Aprovado quando:
- os três campos de OG estão presentes e com o texto gravado;
- `og:image` responde 200, JPEG ou WebP, abaixo de 600 KB, largura mínima 600;
- `twitter:card` = `summary_large_image`;
- a página vem com cache MISS logo após a purga.

Confira no mesmo HTML a categoria principal e o `rel` dos links externos. O WhatsApp guarda a prévia por dias: para forçar uma nova, compartilhe a URL com um sufixo (`?v=2`).

## 8. Links internos e acervo

- Buscar post por `?slug=` é mais confiável que por `search=`.
- Para achar matérias relacionadas, procure primeiro no índice guardado (seção 1.2), só entre as de `status=publish`; a reserva é `?tags=<id>&status=publish&per_page=6&orderby=date`, que rende mais que busca por texto.
- **Link interno no texto** (`regras-editoriais.md`, regra 8): de 2 a 4 por matéria, cada um em uma expressão da própria frase (`<a href="<link da matéria>">expressão</a>`), sem repetir matéria e sem apontar para a própria. Rascunho e agendada não entram. Sem relacionada, nenhum link. Confira o `id` do post que está gravando contra o `id` do link antes de salvar.
- Para ver quais posts recentes têm poucos links internos, leia os últimos 50 a 200 posts (`_fields=id,slug,title,content`, páginas de 50) e conte os `href` para o próprio domínio em cada um.

## 9. Antes de encerrar

- `status` e `author` conferidos **pela REST**, não pela tela.
- Purga feita (se publicou) ou o pedido de purga passado ao cliente.
- Validação de compartilhamento aprovada.
- Linha nova em `conteudo/publicadas.md` (data, título, palavra-chave, link, fontes).
- Feche a aba que você criou. Não peça ao cliente para sair do painel; a sessão é dele.
- Se a ponte com o navegador cair, tente de novo uma vez: costuma voltar sozinha em segundos. Se o Chrome estiver fechado ou a extensão desligada, encerre e avise no relatório.
