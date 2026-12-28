---
name: fonte-primaria-dados-abertos-br
description: Use quando a matéria ou o post precisar de número, data, nome ou citação de origem oficial brasileira - qual rota de acesso tentar e em que ordem, como diferenciar CORS, 404 e firewall, e o catálogo de APIs públicas nacionais já testadas.
---

# Apuração com fonte primária em dados abertos do Brasil

Use quando um texto precisar de número, data, nome ou citação que venha de origem oficial, e não de resumo de terceiro.

Antes de começar, leia a linha editorial (`conteudo/linha-editorial.md`): ela diz a cidade ou região do site, as fontes preferidas e as fontes proibidas. Se o arquivo não existir, use primeiro a habilidade `automacao-conteudo`.

## 1. A regra dura

**Nenhum fato entra no texto sem fonte verificada nesta conversa.**
- Não escrever de memória nem completar lacuna com estimativa.
- Número só entra se saiu da fonte consultada.
- Citação entre aspas só se for textual na fonte.
- Rede social nunca é fonte única.
- Não copiar texto de outro site: só citação curta, entre aspas, com o nome do veículo.

**Se a fonte primária do fato central não abrir** (404, robots, captcha, página desatualizada), **a pauta cai.** Não substituir por reescrita de concorrente.

Sempre dizer no texto **de onde veio o número** e como o leitor refaz a conta.

Quando a fonte oficial e o que circula não batem:
- **Versão que circula diferente da oficial:** publicar só o que a fonte oficial diz, sem repetir o boato.
- **O setor noticia algo que a norma oficial não prevê:** omitir a parte que falta.
- **O ato normativo não abre:** citar a data da publicação e a base legal, sem inventar o número do ato.

**Número que vai para uma tabela ou ferramenta do leitor nunca passa pelo teclado.** Dado lido e redigitado à mão sai com erro. Copie direto da resposta da fonte (script, arquivo original importado ou leitura programática).

## 2. Ordem de acesso que economiza tempo

Cada ambiente tem um alcance de rede diferente. Tentar na ordem errada queima meia hora.

1. **`WebFetch` primeiro.** É o mais barato e devolve o erro HTTP de verdade. **Exceção: o site do próprio cliente.** Ele é lido só pelo Chrome logado (`wordpress-rest-navegador`, seção 1.2); `WebFetch` sai por IP de nuvem e leva 403 do firewall do site.
2. **Falhou?** Tente a mesma URL com `fetch(...)` **de dentro do navegador**, a partir de **uma aba que já esteja no domínio da fonte**. Muita API pública tem CORS aberto e funciona assim. Qual aba tem CORS para qual API varia: anote. No navegador embutido do app, peça acesso ao site (`request_access`) antes.
3. **Falhou de novo?** `navigate` + `get_page_text`. É a rota para página que só monta no navegador (SPA), para `ROBOTS_DISALLOWED` e para site que barra robô mas serve o navegador.
4. **Falhou as três?** A fonte está fechada. Procure outra origem oficial; não force.

### 2.1 Três ambientes, três alcances

| Ambiente | Alcance |
|---|---|
| **Terminal** (curl, script) | Em alguns ambientes passa por proxy que recusa domínios públicos (`connect_rejected`). Não insista: use WebFetch ou o navegador |
| **Navegador** | Passa por firewall que exige "gente", mas esbarra em CORS fora da aba do domínio |
| **Servidor do site** (plugin no WordPress) | Sem proxy e sem CORS, mas com IP de hospedagem, que alguns firewalls barram |

O que o servidor do site vai buscar sozinho precisa ser testado a partir do próprio servidor antes de depender dele.
- **404 vindo do servidor = a conexão funciona** (o arquivo ainda não existe).
- **403 = firewall.**
- Fonte que barra o servidor e aceita o navegador: a saída é importar pelo navegador do dono do site, e quem clica é ele. Não faça POST de uma aba de terceiro para o painel do site.
- O CDN do site (Cloudflare ou outro) filtra a entrada, não a saída. Um 403 de fonte externa não se resolve nele.

### 2.2 Diagnóstico de erro

| Sintoma | O que é | O que fazer |
|---|---|---|
| `TypeError: Failed to fetch` no navegador | **CORS, quase nunca 404** | Abrir aba no próprio domínio e refazer, ou usar `WebFetch` |
| `CONNECT tunnel failed, 403` / `connect_rejected` no terminal | Proxy de saída | Navegador ou WebFetch |
| 403 no servidor do site, 200 no navegador | Firewall que barra IP de hospedagem | Importação pelo navegador do dono |
| 404 num arquivo que ainda vai sair | Conexão ok, arquivo não publicado | Testar de novo perto da data |
| `ROBOTS_DISALLOWED` no `WebFetch` | robots.txt | `navigate` + `get_page_text`, ou `fetch` numa aba do domínio |
| 410 num arquivo de site Plone (vários `.jus.br` e `gov.br`) | Página de download sem o sufixo | Acrescente `/@@download/file` |
| Conteúdo vazio no `get_page_text` | SPA que não renderizou | Esperar e tentar **uma** vez; se repetir, trocar de fonte |
| "ERRO 404" em toda rota, ou "Nova versão em breve" | SPA servindo template de erro, ou sistema fora do ar entre ciclos | Ler o `h1` depois de alguns segundos; testar de novo perto da data |
| `HEAD` 403 num arquivo | Servidor que só aceita `GET` | `fetch` com `Range: bytes=0-200` |
| 403 "Access Denied" (Akamai) ou 405 "Human Verification" | Ambiente restrito ou WAF | **Não contornar.** Trocar de fonte |
| "Conteúdo Restrito" num `gov.br` | Defeso eleitoral | Ver 3.1 |

**Nunca use `fetch` do navegador para testar se um link externo abre.** Um `Failed to fetch` ali é CORS e faz descartar link bom. O teste válido de link é o `WebFetch`; se o domínio não abre nele, a prova é o `get_page_text` devolvendo conteúdo real.

### 2.3 Filtro no servidor ou baixar tudo

- **Teste se o serviço aceita filtro antes de baixar tudo.** Se aceita, um recorte por chamada, várias em paralelo (`Promise.all`). Se não aceita, baixe uma vez, guarde numa variável e agrupe em JavaScript, sem refazer chamada já feita.
- Em OData, sempre use `$select`; `$apply`/`groupby` costuma estourar o tempo: agregue no cliente.
- Resposta grande no navegador: devolva só contagem e estrutura (chaves, valores distintos), não o conteúdo inteiro.

## 3. Catálogo de rotas nacionais

Ponto de partida: **reverifique antes de publicar**, endpoints mudam.

| Fonte | Endpoint | Serve para |
|---|---|---|
| **IBGE / SIDRA (valores)** | `apisidra.ibge.gov.br/values/t/<tabela>/n6/<códigos>/v/<var>/p/<períodos>/c<class>/<cat>?formato=json` | A rota mais curta para dado municipal, com CORS aberto. Primeira linha = cabeçalho. `n3/<uf>` = estado, `n1/1` = Brasil. "..." = sem dado |
| **IBGE / SIDRA (metadados)** | `servicodados.ibge.gov.br/api/v3/agregados/<tabela>/metadados` | Variáveis e classificações. **Ler antes; nunca chutar código** |
| Sidra 6579 | `v/9324` | Estimativa de população por município |
| Sidra 1612 | `v/109` área, `v/214` produção, `v/215` valor; `c81/<produto>` | Produção agrícola municipal |
| Sidra 3939 / 74 | `v/105` (rebanhos) / `v/106` (produção animal) | Pecuária municipal |
| Sidra 5938 | `v/37` | PIB municipal (o detalhe por setor costuma vir com anos de atraso) |
| **IBGE Localidades** | `servicodados.ibge.gov.br/api/v1/localidades/estados/<uf>/municipios` e `/mesorregioes/<id>/municipios` | Lista oficial de municípios e recortes regionais; o código IBGE liga com quase tudo |
| **IBGE Cidades** | `cidades.ibge.gov.br/brasil/<uf>/<slug>/historico` | Lei de criação e aniversário do município. Só pelo navegador |
| **Inmet previsão/avisos** | `apiprevmet3.inmet.gov.br/previsao/<cód. IBGE>`, `/avisos/ativos` | Previsão por turno e avisos meteorológicos. Projete só os campos (traz ícones em base64) |
| **Inmet estações e normais** | `apitempo.inmet.gov.br/estacoes/T`; normais 1991-2020 em `portal.inmet.gov.br/normais` | Catálogo de estações e séries de 30 anos. Conte as estações com valor antes de escolher a variável |
| **INPE focos de calor** | `dataserver-coids.inpe.br/queimadas/queimadas/focos/csv/diario/Brasil/...` | Focos por município (código IBGE). Filtre por um satélite só, para a série ser comparável |
| **BCB / SICOR** | `olinda.bcb.gov.br/olinda/servico/SICOR/versao/v2/odata/CusteioMunicipioProduto?$filter=codIbge eq '<cód>' and AnoEmissao eq '<ano>'&$select=...` | Crédito rural por município; aceita `$filter`. O recurso de investimento é `InvestMunicipioProduto` (filtra por nome do município e código Bacen da UF, que não é o código IBGE) |
| **ANP preços** | `www.gov.br/anp` (levantamento de preços, planilhas semanais) | Preço de combustível por município. Leia os links da página de listagem: o nome do arquivo às vezes foge do padrão |
| **MDS Bolsa Família** | `www.gov.br/mds` (relatórios mensais por UF) | Famílias, valor e cobertura por município |
| **MEC Normas** | `mecnormas.mec.gov.br/pesquisa/detalhar/<id>` | Texto integral de portarias e editais do MEC/Inep, com anexos em tabela. Contorna o Diário Oficial |
| **Inep** | `download.inep.gov.br/...` | Planilhas educacionais; CORS a partir de aba em `gov.br` |
| **Fipe** | `veiculos.fipe.org.br/api/veiculos/...` (POST) | Preço de veículo. Só do próprio domínio; ~3 s entre chamadas |
| **Loterias Caixa** | `servicebus2.caixa.gov.br/portaldeloterias/api/<modalidade>/<n>` | Resultado por concurso; funciona no `WebFetch` |
| **TSE / candidaturas** | `divulgacandcontas.tse.jus.br/divulga/rest/v1/eleicao/ordinarias` (ids) e `/candidatura/listar/...` | Lista oficial de candidatos. Só no navegador, numa aba do próprio domínio. Traz título de eleitor: **não guardar** |
| **TSE / resultados** | `resultados.tse.jus.br/oficial/...` | Apuração oficial; fica fora do ar entre eleições |
| **Planalto** | `planalto.gov.br/ccivil_03/...` | Lei e decreto com notas de alteração. Lei longa estoura o `WebFetch`: abrir no navegador e extrair o trecho |
| **Câmara e Senado** | `camara.leg.br`, `senado.leg.br` (página da proposição) | Texto e tramitação de projeto de lei |
| **Promoções comerciais** | `api.scpc.estaleiro.serpro.gov.br/v1/promocao-comercial/export/json?anoPromocao=<ano>` | Promoções autorizadas pelo governo federal |
| **Commons** | `commons.wikimedia.org/w/api.php?...&origin=*` | Ver `imagem-licenca-verificada` |

**Estado e município:** procure o portal de dados abertos do seu estado e da sua prefeitura (secretarias de Fazenda, Saúde, Educação, Segurança, Diário Oficial do município). Teste com o mesmo protocolo da seção 2 e anote o que funcionou.

**PDF oficial:** o `WebFetch` resume bem, mas pode errar campo isolado. Número crítico: abra o PDF no navegador e confira na tela.

Política, eleição, saúde, justiça e finanças apurados aqui seguem a regra 3 de `regras-editoriais.md`: publicam direto, com as proteções, e só ficam em rascunho se a linha editorial tiver `Assunto sensível em rascunho: sim`.

### 3.1 Defeso eleitoral

No período eleitoral, várias páginas de órgão voltam "Conteúdo Restrito". As notícias federais costumam ter mudado de pasta, não sumido: `www.gov.br/<órgão>/pt-br/assuntos/noticias-defeso-eleitoral/`. Teste antes de descartar; o caminho não existe em todos os órgãos.

### 3.2 Bloqueios conhecidos: não insistir

| Alvo | Situação |
|---|---|
| `in.gov.br` (Diário Oficial da União) | Navegação negada e robots. Use MEC Normas ou a reprodução do ato no site do órgão, citando o número |
| `agenciagov.ebc.com.br` | `ROBOTS_DISALLOWED`. A mesma nota costuma estar no `gov.br` do órgão |
| Novo Caged por município | Painel e microdado compactado, sem rota simples |
| Portal da Transparência sem chave | WAF depois de poucas chamadas. Com chave cadastrada pelo dono, funciona |
| Simulações e ambientes de teste de órgãos | 403 de CDN. Não contornar |

## 4. Registre o que reprovou

Mantenha, em `conteudo/fontes-reprovadas.md`, uma lista de **fontes testadas e reprovadas, com o motivo** (403, 404, captcha, host errado, dado só por UF, série parada) **e de qual ambiente** (terminal, navegador, servidor). A mesma fonte pode abrir num e fechar no outro. Anote também hosts e nomes que parecem certos e não são. Essa lista vale tanto quanto o catálogo: evita repetir a mesma tentativa perdida.

## 5. O achado costuma ser o recorte, não o total

O zero é dado ("nenhum caso na região em N períodos", com a janela dita); a ponta de um ranking, inclusive a de baixo, é manchete; o conjunto pequeno que só aparece cruzando bases é achado; a soma das cidades da região do site é um número que ninguém publica (diga que a soma é do site e sobre qual base). Para montar o texto, use `materia-com-pergunta`.

## 6. Ressalvas obrigatórias

- **Diga o que a base não cobre.** Toda contagem de base incompleta é piso, não total.
- **Não atribua causa** sem fonte primária que afirme a causa.
- **Estimativa não é contagem.** Projeção populacional não mede migração.
- **Números oficiais que se contradizem** derrubam a pauta ou exigem explicar a diferença no texto.
- **Diferença de uma unidade** entre a sua conta e o oficial costuma ser linha duplicada: ache a causa e publique o oficial.
- **Percentual de um recorte não é o do todo.** Percentual calculado pelo site é dito como tal.
- **Dado parcial é dito como parcial** (ex.: resultado eleitoral com % de seções apuradas e hora).
- **Dado pessoal identificável nunca entra.** Só agregados. Resposta com CPF, título de eleitor ou e-mail: descarte o campo antes de gravar.
- Anote as fontes usadas na linha da matéria em `conteudo/publicadas.md`.
