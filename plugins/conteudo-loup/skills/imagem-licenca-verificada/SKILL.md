---
name: imagem-licenca-verificada
description: Use para achar e preparar a imagem de uma matéria ou post - foto oficial de divulgação, quadro de vídeo oficial ou foto de licença livre (Commons, Flickr) - sempre com a fonte na legenda e o arquivo no tamanho certo.
---

# Imagem da matéria: divulgação oficial, reprodução de vídeo ou licença livre

Use sempre que um post, página ou peça do site precisar de foto que não é do próprio cliente.

Regras que não mudam:
- **Sem licença ou origem verificada, a imagem não entra.** Melhor publicar sem imagem do que com imagem de origem duvidosa.
- **Nunca imagem gerada por IA de pessoa real**, nem imagem sintética passando por foto.
- Fontes proibidas listadas na linha editorial (`linha-editorial.md`, na pasta do site) valem também para imagem.

## 0. Ordem de escolha: foto do fato primeiro

**A matéria tem de mostrar o assunto de que fala.** Foto genérica só quando não existir imagem oficial do fato.

1. **Foto oficial de divulgação** do fato: sala de imprensa ou site oficial da empresa, do órgão, do clube ou do evento; perfil oficial verificado; agência oficial de governo (seção 3).
2. **Reprodução de vídeo oficial:** quadro do vídeo publicado pelo canal oficial do dono do fato (seção 4).
3. **Foto de licença livre** do próprio fato ou do mesmo objeto (Commons, Flickr; seções 5 e 6).
4. **Foto ilustrativa ou de arquivo**, de licença livre e declarada como tal na legenda. Só quando as três primeiras não existirem.

Vale para a imagem destacada, a imagem de compartilhamento (Open Graph) e o corpo. **Toda imagem leva a fonte na legenda** (seção 8).

## 1. O que é proibido

- **Foto de outro veículo de imprensa** e **foto de agência paga** (Reuters, AP, AFP, Getty e semelhantes), mesmo quando todo mundo está usando. A foto vem do **dono do fato** ou de licença livre.
- **Print de vídeo de outro veículo** ou de canal não oficial (fã, reupload). Confira o dono do canal (seção 4).
- **Montar, editar o conteúdo ou aplicar filtro** que mude o que a imagem mostra. Recortar e redimensionar pode, inclusive recortar fora um letreiro sobreposto, desde que a cena não mude.
- **Pessoa em situação sensível:** vítima, velório, hospital, menor de idade identificável. Vale mesmo para foto oficial.
- **Foto de arquivo apresentada como foto do fato.**
- **Uso que os termos da divulgação vetam por escrito** ("não usar em publicidade", "só até tal data"). "For media use only" cobre matéria jornalística, não anúncio nem post patrocinado. Registre os termos lidos.

## 2. Por que divulgação e reprodução podem

A fotografia é obra protegida (Lei 9.610/1998), mas o art. 46 permite a reprodução para informação **com indicação da origem**, e o material de divulgação existe para isso. Licença livre (CC0, Domínio Público, CC BY, CC BY-SA) vale; **NC e ND ficam fora**, porque o site é comercial e o fluxo recorta.

## 3. Foto oficial de divulgação

Onde procurar, nesta ordem:
1. **Sala de imprensa ou kit de mídia** do dono do fato (`/imprensa`, `/press`, `/media`, `/newsroom`).
2. **Notícia oficial** do órgão (gov.br, sites de secretarias e prefeituras), com o crédito que ela traz.
3. **Perfil oficial verificado** da instituição ou thumbnail do vídeo oficial (seção 4).
4. **Agências oficiais de governo** (Agência Brasil, Agência Senado, Agência Câmara e as agências de comunicação do governo do estado). Se a mesma foto estiver no Commons com licença, prefira a cópia do Commons.

Ao achar:
- Anote a **URL da página** onde a foto foi publicada, o autor e o crédito exigido. Se a sala de imprensa pede um crédito específico, use exatamente esse.
- Sala de imprensa bloqueada (login, Access Denied): tente notícia oficial, perfil verificado ou vídeo oficial. **Não** pegue a foto de outro veículo que a republicou.
- Sem autor identificado: `Foto: Divulgação/<Instituição>`.

## 4. Reprodução de vídeo oficial

Serve para lançamento, evento, coletiva, discurso oficial e demonstração.

**Confirme o dono do canal antes** (oEmbed do YouTube, pela aba do navegador):

```js
const o = await (await fetch('https://www.youtube.com/oembed?format=json&url=' +
  encodeURIComponent('https://www.youtube.com/watch?v=' + id))).json();
// o.author_name e o.author_url precisam ser o canal oficial do dono do fato
```

- **Achar o vídeo:** a página de vídeos do canal lista os vídeos; leia os IDs com `document.querySelectorAll('a[href*="watch?v="]')`. Vídeos curtos de cada demonstração rendem quadros melhores que a transmissão inteira.
- **O quadro mais simples é a thumbnail oficial:** `https://i.ytimg.com/vi/<id>/maxresdefault.jpg` (1280x720; se faltar, `hqdefault.jpg`). Responde com CORS e vai direto para o canvas. **Olhe a imagem antes:** às vezes é arte promocional sem a cena do fato; nesse caso, outro vídeo do mesmo canal.
- Letreiro sobreposto: recorte fora com `drawImage(bmp, sx, sy, sw, sh, ...)` sem cortar o objeto da notícia.
- Numa matéria com várias imagens, **varie os quadros**.
- **Legenda:** o que a imagem mostra + quando + `Imagem: Reprodução/YouTube <Canal>`. Na descrição da mídia, registre a URL do vídeo.

## 5. Licença livre: Wikimedia Commons

```
https://commons.wikimedia.org/w/api.php?action=query&format=json&origin=*
  &generator=search&gsrnamespace=6&gsrsearch=<termo>&gsrlimit=20
  &prop=imageinfo&iiprop=url|extmetadata|mime|size&iiurlwidth=1200
```

- Acervo inteiro: `generator=categorymembers&gcmtitle=Category:<categoria>&gcmtype=file&gcmlimit=20`. Arquivos já escolhidos: `&titles=<t1>|<t2>`. Mais recentes: `&gsrsort=create_timestamp_desc`.
- **Não esqueça o `action=query`.** Sem ele a API devolve HTML e o `JSON.parse` quebra com `Unexpected token '<'`. Use try/catch que mostre os primeiros 120 caracteres da resposta.
- Filtre JPEG e horizontal (`width > height`) antes de escolher. Prefira CC0/PD > CC BY > CC BY-SA.
- **Leia `extmetadata.ImageDescription`** antes de usar: é lá que se descobre que a foto é do tema certo mas do lugar errado.

O que faz a busca render: instituição ou cena em vez de objeto; palavra curta e específica em vez de frase longa; `"<nome próprio>" <tipo de equipamento>` entre aspas; condição ("seca", "inauguração") + região. **Confirme o lugar pelas categorias do arquivo**, não pelo nome da cidade, que se repete entre estados e países.

## 6. Licença livre: Flickr

1. Abra **sempre com o filtro de licença na URL**: `https://www.flickr.com/search/?text=<termo>&license=4%2C5%2C7%2C9%2C10&sort=date-taken-desc`
2. Leia os resultados com `document.querySelectorAll('a.overlay')` na aba navegada, depois de ~3 s (a busca monta no navegador).
3. **Confirme a licença na página da foto:** `document.querySelector('a[href*="creativecommons.org"]').href`. Se tiver `-nc` ou `-nd`, descarte.
4. URL direta em `document.querySelector('meta[property="og:image"]').content`.
5. Anote autor, título e URL da página.

## 7. Processamento

```js
const r = await fetch(srcUrl, {cache:'no-store'});
const bmp = await createImageBitmap(await r.blob());
const w = Math.min(1200, bmp.width), h = Math.round(bmp.height * w / bmp.width);
const c = new OffscreenCanvas(w, h); c.getContext('2d').drawImage(bmp, 0, 0, w, h);
const out = await c.convertToBlob({type:'image/jpeg', quality:0.86});
```

- Alvo: **JPEG de 1200 px de largura, abaixo de 600 KB, mínimo 600x315.** Capa e Open Graph: 1200x630 com recorte centralizado (`scale = Math.max(W/sw, H/sh)`).
- No Commons, baixe pelo `thumburl` ou `url` do `imageinfo`; **nunca reescreva a largura no sufixo da URL** (dá HTTP 400).
- Preencha os quatro campos da mídia no WordPress: **título**, **texto alternativo** (o que a imagem mostra, com a palavra-chave quando for a destacada), **legenda** (seção 8) e **descrição** (URL de origem e termos de uso lidos).
- Para enviar a mídia pela REST, use `wordpress-rest-navegador`.

## 8. Fonte na legenda: sempre

A legenda diz **o que a imagem mostra + quando/onde + crédito**:

| Origem | Formato do crédito |
|---|---|
| Divulgação com autor | `Foto: <Autor>/<Instituição>` (ou o crédito exato pedido pela sala de imprensa) |
| Divulgação sem autor | `Foto: Divulgação/<Instituição>` |
| Quadro de vídeo oficial | `Imagem: Reprodução/YouTube <Canal>` (ou Instagram, X, com o perfil oficial) |
| Print de página de site | `Reprodução/<domínio>, em DD/MM/AAAA.` |
| Licença livre | `Foto: <Autor>/<Acervo>, sob licença <licença>` |
| Foto que não é do fato | começa com `Foto ilustrativa:` ou `Foto de arquivo:` + crédito e licença |

Exemplo:

> Foto de arquivo: fachada da sede do banco, em Brasília. Crédito: Nome do Fotógrafo/Agência Senado, via Wikimedia Commons, sob licença CC BY 2.0.

## 9. Print de página de site de terceiro

Dentro da matéria, só o recorte do elemento que é a notícia (quadro de prazos, número do certificado). Como destacada, só a página oficial do dono do fato mostrando o fato. Legenda com domínio e data; nunca editar a arte da marca; nunca print de outro veículo.

## 10. Registro

Para cada imagem usada, anote no relatório da rodada e na linha da matéria em `publicadas.md` (na pasta do site): origem (divulgação, reprodução ou licença), URL da página ou do vídeo, dono do canal confirmado, crédito usado e termos de uso lidos. Foto ilustrativa: diga por que não havia foto do fato.

Mantenha também uma pequena tabela de **imagens já aprovadas** (arquivo, origem, crédito, para que serve) em `imagens-aprovadas.md` (na pasta do site). Evita reverificar a mesma foto e evita repetir a mesma imagem em posts seguidos, o que é rastro de produção automática.
