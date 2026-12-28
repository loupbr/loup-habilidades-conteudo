---
name: tabela-e-grafico
description: Use sempre que uma matéria ou post tiver tabela ou gráfico - monta o HTML já no padrão (tabela responsiva com cabeçalho, linhas alternadas e fonte; gráfico de barras em HTML), nas cores e na fonte do site lidas de conteudo/marca.json, como bloco HTML na origem. Também lê a identidade do site e corrige tabela crua já publicada.
---

# Tabela e gráfico no padrão, na origem

Tabela e gráfico entram no WordPress **já formatados**, no texto que a habilidade grava. Nunca grave `<table>` solta: sem o invólucro, o tema não reconhece a tabela, e ela sai crua (sem cabeçalho destacado, sem linhas, sem rolagem no celular).

Ordem:
1. Identidade do site em `conteudo/marca.json` (seção 1). Uma vez só; refaça quando o site trocar de tema ou de cores.
2. Na hora de escrever, monte a tabela (seção 2) e o gráfico (seção 3) com os modelos abaixo.
3. Antes de gravar, confira o texto inteiro (seção 4).

## 1. Ler a identidade do site (`conteudo/marca.json`)

Rode no Chrome do cliente, numa aba aberta **numa matéria do site** (não no painel), pela `javascript_tool`. Só lê; não grava nada no site.

```js
(() => {
  const css = getComputedStyle(document.documentElement);
  const v = (n) => css.getPropertyValue(n).trim();
  const hex = (c) => { const m = /rgba?\((\d+),\s*(\d+),\s*(\d+)/.exec(c || ''); return m ? '#' + [m[1], m[2], m[3]].map(x => (+x).toString(16).padStart(2, '0')).join('').toUpperCase() : (c || ''); };
  const meta = document.querySelector('meta[name="theme-color"]')?.content || '';
  const corpo = document.querySelector('.lb-conteudo, .entry-content, article') || document.body;
  const link = corpo.querySelector('a');
  // O tema já formata tabela? Põe uma tabela de teste fora da tela, mede e tira.
  const f = document.createElement('figure');
  f.className = 'wp-block-table is-style-stripes';
  f.style.cssText = 'position:absolute;left:-9999px;top:0;width:400px';
  f.innerHTML = '<table><thead><tr><th>a</th></tr></thead><tbody><tr><td>1</td></tr></tbody></table>';
  corpo.appendChild(f);
  const th = getComputedStyle(f.querySelector('th'));
  const formata = !/rgba\(0, 0, 0, 0\)|transparent/.test(th.backgroundColor) || getComputedStyle(f).overflowX === 'auto';
  f.remove();
  return JSON.stringify({
    lido_em: new Date().toISOString().slice(0, 10),
    nome: document.querySelector('meta[property="og:site_name"]')?.content || location.hostname,
    tema_formata_tabela: formata,
    escuro: v('--lb-cor-fundo-escuro') || v('--wp--preset--color--primary') || meta || '#0E3A53',
    destaque: v('--lb-cor-destaque') || v('--wp--preset--color--secondary') || '#F2A20C',
    urgencia: v('--lb-cor-urgencia') || '#D23B1E',
    texto: v('--lb-cor-texto') || hex(getComputedStyle(corpo).color) || '#14202A',
    suave: v('--lb-cor-texto-suave') || '#4B5563',
    linha: v('--lb-cor-linha') || '#E2E5E9',
    cartao: v('--lb-cor-fundo-cartao') || '#F5F6F8',
    link: link ? hex(getComputedStyle(link).color) : '',
    fonte: getComputedStyle(corpo).fontFamily.split(',')[0].replace(/["']/g, '').trim()
  });
})();
```

Grave a resposta em `conteudo/marca.json`. As cores `--lb-cor-*` vêm do LB Núcleo e do tema da Loup; em outros temas, a reserva é a cor principal do tema, a `theme-color` ou o neutro. Alguma cor saiu vazia ou estranha (branco no `escuro`, por exemplo)? Use o neutro do modelo e anote no arquivo.

`tema_formata_tabela`:
- `true`: o tema já desenha a tabela nas cores da identidade (é o caso do tema da Loup, que usa as cores do LB Núcleo). A tabela vai **só com as classes**, sem `style=` (modelo 2.1).
- `false`: o tema não formata. A tabela leva o estilo em linha, nas cores de `marca.json` (modelo 2.2).

## 2. Tabela

Quando: dados que se comparam (valores por lugar, datas, horários, antes e depois). No máximo 4 colunas e células curtas. Antes dela, uma frase que apresenta a tabela terminando em dois-pontos.

Regras do conteúdo:
- `thead` com `th`; `tbody` com `td`. Nunca tabela sem cabeçalho.
- Número só com o valor e a unidade (`R$ 4.978.460,00`, `-2,8%`), nas células da direita, com a classe `has-text-align-right`.
- Quando somar, última linha `<tr><td><strong>Total</strong></td>…</tr>`.
- Tabelas do mesmo tipo com as mesmas colunas e na mesma ordem.
- `figcaption` sempre: `Fonte: órgão, documento ou base, data. Dados consultados em dd/mm/aaaa.` **Exceção:** se `conteudo/linha-editorial.md` disser `Fonte na legenda de tabela e gráfico: não` (`regras-editoriais.md`, regra 11), a origem e a data vão na frase antes da tabela ou do gráfico, e o `figcaption` só descreve o que ele mostra, sem a palavra "Fonte". Vale para todos os modelos abaixo.

### 2.1 Tema que formata (`tema_formata_tabela: true`)

```html
<!-- wp:html -->
<figure class="wp-block-table is-style-stripes lb-tabela"><table>
<thead><tr><th>Comparação</th><th class="has-text-align-right">Resultado</th></tr></thead>
<tbody>
<tr><td>Outubro sobre setembro</td><td class="has-text-align-right">+0,5%</td></tr>
<tr><td>Outubro sobre outubro de 2025</td><td class="has-text-align-right">-2,8%</td></tr>
</tbody></table>
<figcaption class="wp-element-caption">Fonte: IBGE, Pesquisa Industrial Mensal, 10/12/2026. Dados consultados em 18/12/2026.</figcaption></figure>
<!-- /wp:html -->
```

Sem `style=`, sem `width`, sem `border`: o tema faz o responsivo, o cabeçalho na cor escura da marca, as linhas alternadas e a rolagem no celular.

### 2.2 Tema que não formata (`tema_formata_tabela: false`)

Troque `ESCURO`, `LINHA`, `CARTAO`, `TEXTO` e `SUAVE` pelas cores de `marca.json`:

```html
<!-- wp:html -->
<figure class="wp-block-table lb-tabela" style="margin:28px 0;overflow-x:auto;-webkit-overflow-scrolling:touch;border:1px solid LINHA;border-radius:8px;background:#FFFFFF">
<table style="border-collapse:collapse;width:100%;min-width:420px;font-size:15px;line-height:1.4;color:TEXTO">
<thead><tr>
<th style="background:ESCURO;color:#FFFFFF;text-align:left;padding:10px 14px">Comparação</th>
<th style="background:ESCURO;color:#FFFFFF;text-align:right;padding:10px 14px">Resultado</th>
</tr></thead>
<tbody>
<tr style="background:CARTAO"><td style="padding:10px 14px;border-top:1px solid LINHA">Outubro sobre setembro</td><td style="padding:10px 14px;border-top:1px solid LINHA;text-align:right">+0,5%</td></tr>
<tr><td style="padding:10px 14px;border-top:1px solid LINHA">Outubro sobre outubro de 2025</td><td style="padding:10px 14px;border-top:1px solid LINHA;text-align:right">-2,8%</td></tr>
</tbody></table>
<figcaption style="margin:0;padding:8px 14px;border-top:1px solid LINHA;font-size:13px;color:SUAVE">Fonte: IBGE, Pesquisa Industrial Mensal, 10/12/2026. Dados consultados em 18/12/2026.</figcaption></figure>
<!-- /wp:html -->
```

Linhas ímpares com o fundo `CARTAO`, pares sem fundo.

## 3. Gráfico

Só quando compara de verdade:
- 3 barras ou mais, ou 1 a 2 barras com dois momentos diferentes (antes e depois);
- todos os valores maiores que zero e não todos iguais;
- rótulos diferentes entre si; no máximo 10 barras.

Não passou? Sem gráfico: a tabela basta.

Gráfico de barras em HTML: cada barra ocupa a linha toda (rótulo e valor em cima, barra embaixo), então lê bem no celular. Largura da barra = valor ÷ maior valor × 100 (mínimo 2%). Barra comum na cor `escuro`; a barra do lugar da matéria na cor `urgencia`; o momento anterior na cor `escuro` clareada (misture com 60% de branco).

```html
<!-- wp:html -->
<figure class="lb-grafico" style="margin:28px 0;padding:18px;border:1px solid LINHA;border-radius:8px;background:#FFFFFF">
<p style="margin:0;font-size:12px;font-weight:700;letter-spacing:0.08em;color:URGENCIA">INDÚSTRIA</p>
<p style="margin:4px 0 0;font-size:20px;font-weight:700;line-height:1.25;color:ESCURO">Refino e química puxam a queda da indústria baiana</p>
<p style="margin:4px 0 0;font-size:14px;line-height:1.4;color:SUAVE">Variação de janeiro a outubro de 2026 sobre 2025</p>
<p style="margin:12px 0 0;font-size:15px;line-height:1.35;color:TEXTO">Rótulo: <strong>12,4%</strong></p>
<div style="background:#EEF1F4;border-radius:4px;height:14px;margin-top:4px"><div style="width:100%;background:ESCURO;border-radius:4px;height:14px"></div></div>
<p style="margin:12px 0 0;font-size:15px;line-height:1.35;color:TEXTO">Outro rótulo: <strong>6,1%</strong></p>
<div style="background:#EEF1F4;border-radius:4px;height:14px;margin-top:4px"><div style="width:49%;background:URGENCIA;border-radius:4px;height:14px"></div></div>
<figcaption style="margin-top:14px;font-size:12px;line-height:1.4;color:#6B7280">Fonte: órgão, base. Dados consultados em dd/mm/aaaa. · NOME DO SITE</figcaption></figure>
<!-- /wp:html -->
```

- Chapéu em maiúsculas, título que **afirma** o achado, subtítulo com o que foi medido e o período.
- Valor negativo não vira barra: use tabela.
- Com dois momentos: uma linha de legenda antes das barras (quadradinho clareado = momento anterior; escuro = atual) e duas barras por rótulo, a anterior em cima.
- Gráfico vai no corpo, depois do primeiro intertítulo. Nunca vira imagem destacada.

As classes `lb-tabela` e `lb-grafico` são as mesmas da automação do app Loup Suite: o plugin de anúncios da Loup não põe anúncio dentro delas.

## 4. Antes de gravar e na releitura

Confira o `content` inteiro:
1. Nenhuma `<table>` fora de `<figure class="wp-block-table ... lb-tabela">`.
2. Toda tabela com `thead`, `tbody` e `figcaption` com a fonte (ou, na exceção da seção 2, com a descrição, e a origem na frase anterior).
3. Nenhum gráfico fora de `<figure class="lb-grafico">`, e nenhum que não passe na regra da seção 3.
4. Cada tabela e gráfico dentro de `<!-- wp:html -->` … `<!-- /wp:html -->`.

Achou tabela crua (escrita à mão no painel, vinda de rodada antiga ou de outro autor)? Converta, sem mudar nenhum número:
- tire `style`, `width`, `border` e `class` antigos da tabela (no modelo 2.1) ou troque pelos do modelo 2.2;
- primeira linha de títulos vira `thead` com `th`;
- `<caption>` vira `figcaption`; sem fonte na tabela, use a fonte citada no parágrafo de antes ou na seção Fontes, se a matéria antiga tiver uma. Sem fonte nenhuma: não invente; deixe a legenda só com a descrição e avise no relatório;
- envolva no `figure` e no bloco HTML.

No relatório da rodada: "tabelas: N no padrão, N convertidas; gráficos: N".
