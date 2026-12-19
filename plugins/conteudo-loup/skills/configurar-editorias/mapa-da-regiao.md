# Mapa da região (qualquer estado, qualquer cidade)

O mapa diz **quem é quem e onde a informação nasce** no lugar do cliente. Ele é montado das fontes oficiais do estado e da cidade do site, nunca copiado de outro site. Quem mudou de cargo muda no mapa: confira os nomes na fonte oficial a cada revisão (etapa 8) e sempre antes de uma eleição.

Leitura leve: uma chamada por fonte, sem varrer sites inteiros. Guarde o link de cada fonte no mapa.

## 1. O lugar

1. **Código do município no IBGE** (7 dígitos). Lista do estado: `https://servicodados.ibge.gov.br/api/v1/localidades/estados/<UF>/municipios`. Procure o nome sem acento.
2. **Região do município**: `https://servicodados.ibge.gov.br/api/v1/localidades/municipios/<codigo>`. Use `regiao-imediata` e `regiao-intermediaria`. As cidades vizinhas da mesma região imediata estão em `.../localidades/regioes-imediatas/<id>/municipios`.
3. **Região metropolitana**: a lista oficial está na lei estadual que criou a região. Procure "região metropolitana de <capital> lei complementar". Cidade da região metropolitana: a cobertura é a cidade; a capital entra só quando o fato afeta a cidade (transporte, emprego, saúde, segurança).
4. **Fuso**: UTC-3 na maior parte do país; UTC-4 em AM, MT, MS, RO e RR; UTC-5 no AC; UTC-2 em Fernando de Noronha. Os horários dos agendamentos são na hora do cliente.
5. **Números da cidade**: IBGE Cidades (`https://cidades.ibge.gov.br/brasil/<uf>/<cidade>/panorama`): população, PIB, principais atividades. A **economia principal** (indústria, porto, agro, turismo, serviços) vira assunto de frente.

## 2. Quem representa o lugar

| O quê | Onde (público, sem login) |
|---|---|
| Deputados federais do estado | `https://dadosabertos.camara.leg.br/api/v2/deputados?siglaUf=<UF>&itens=100` (nome, partido, foto, e-mail). Votações e proposições também estão nessa API. |
| Senadores do estado | `https://legis.senado.leg.br/dadosabertos/senador/lista/atual.json`. Filtre `IdentificacaoParlamentar.UfParlamentar` = `<UF>`. |
| Governador, vice e secretários | Site oficial do governo do estado (página do secretariado) e a agência de notícias do governo. |
| Deputados estaduais | Site da Assembleia Legislativa do estado (lista de deputados, pauta do plenário, ordem do dia). Muitas têm dados abertos; se não tiver, use a página de deputados. |
| Prefeito, vice e secretários | Site oficial da prefeitura. |
| Vereadores | Site da Câmara Municipal (vereadores, pauta, sessões). |
| Quem foi eleito e votado | Dados abertos do TSE (`https://dadosabertos.tse.jus.br`), resultados por município. |

**Deputados "da cidade"**: são os que tiveram mais votos no município na última eleição (TSE, votação por município), e não só os que nasceram lá. Anote os 5 primeiros federais e os 5 primeiros estaduais da cidade.

**Neutralidade**: o mapa lista cargos e fontes, sem opinião. A frente de política cobre o que o político fez (voto, projeto, verba, agenda oficial), sempre com a fonte oficial, e segue a regra 3 de `regras-editoriais.md` (publica direto, com as proteções; rascunho se o cliente ligar "Assunto sensível em rascunho").

## 3. Onde a informação nasce

| O quê | Onde |
|---|---|
| Diário oficial do estado | Site do diário oficial do estado (edição do dia, busca por palavra). |
| Diário oficial do município | Site da prefeitura ou o diário das associações de municípios. Muitos estão no Querido Diário: `https://api.queridodiario.org.br/gazettes?territory_ids=<codigo>&querystring=<palavra>&sort_by=descending_date`. Confira a data da edição mais nova: a cobertura varia de cidade para cidade e pode estar parada; se estiver, use o site oficial. |
| Notícias do governo do estado | Agência de notícias do governo e as secretarias (Educação, Saúde, Segurança, Infraestrutura, Turismo). |
| Notícias da prefeitura e da câmara | Seção de notícias de cada uma (muitas são WordPress: `/wp-json/wp/v2/posts?per_page=20`). |
| Justiça e controle | Tribunal de Justiça, TRE, Ministério Público do estado, Tribunal de Contas do estado e, onde existe, o dos municípios, Defensoria. |
| Segurança | Secretaria de Segurança Pública do estado, Polícia Militar, Polícia Civil, Corpo de Bombeiros, PRF no estado. |
| Serviço público | Detran, companhia de água e de energia, transporte metropolitano, Procon estadual e municipal. |
| Emprego e concursos | Diários oficiais, Sine e agência de emprego do estado, órgãos que abrem concurso. |
| Educação | Secretaria estadual e municipal, universidades e institutos federais da região (cadastro e-MEC, site de cada uma), Enem e Sisu (Inep e MEC). |
| Clima | Inmet (estação mais próxima) e a Defesa Civil do estado e da cidade. |

## 4. O calendário do lugar

- **Festas e eventos**: calendário oficial do órgão de turismo do estado e da prefeitura. Inclua as festas religiosas, o carnaval, as festas juninas (no Nordeste), as festas de padroeiro, as feiras agropecuárias e o aniversário da cidade.
- **Esporte**: os clubes da região e as competições (federação de futebol do estado e tabelas da CBF), as federações estaduais de outros esportes e os atletas da cidade.
- **Datas oficiais com dado marcado**: calendário de divulgações do IBGE, Enem, Sisu, IPVA e licenciamento do estado, matrícula da rede pública, campanhas de vacinação.

## 5. Concorrentes do lugar

Liste os 5 a 8 sites de notícia mais fortes da cidade e da região. Ache-os pela busca do Google com o nome da cidade e "notícias". Eles servem para ver se o assunto já foi dado e com que ângulo. **Nunca** servem de fonte, nem como texto para reescrever.

## 6. Modelo do arquivo `conteudo/mapa-da-regiao.md`

```markdown
# Mapa da região: <cidade> (<UF>)

- Atualizado em: AAAA-MM-DD
- Código IBGE: 0000000 | Região imediata: <nome> | Região intermediária: <nome>
- Região metropolitana: <nome> (lei <nº>) | sim/não
- Fuso: UTC-3
- População: <n> (IBGE, <ano>) | Economia principal: <ex.: polo industrial, porto, turismo>
- Área de cobertura: <cidade> + <vizinhas>
- Fora da cobertura: <ex.: a capital, salvo quando afeta a cidade; região X, que é de outro site>

## Quem representa
| Cargo | Nome | Partido | Fonte (link) |

## Deputados mais votados na cidade (última eleição)
| Tipo | Nome | Votos na cidade | Fonte |

## Fontes por assunto
| Assunto | Fonte | Link | Como ler (RSS, REST, lista, diário) | Publica em (dias e horas) |

## Calendário (próximos 12 meses)
| Data | Evento | Tipo (festa, esporte, dado oficial, prazo) | Fonte |

## Clubes, universidades e instituições
| Nome | Tipo | Link |

## Concorrentes do lugar (só para checar repetição)
| Site | Link |

## A confirmar com o cliente
- ...
```
