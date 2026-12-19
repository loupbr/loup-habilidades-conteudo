# Modelo de frente e de radar

Uma frente = dois arquivos: `conteudo/frentes/<frente>.md` (o que fazer, que muda pouco) e `conteudo/radar/<frente>.md` (o que está acontecendo, que muda a cada rodada). Nome da frente em minúsculas e com hífen: `politica`, `educacao-concursos`, `guia-cafeteiras`.

## `conteudo/frentes/<frente>.md`

```markdown
# Frente: <nome legível>

- Site: <endereço> | Perfil: <portal regional | portal de nicho | loja virtual | empresa de serviços>
- Agendamento: <dias> às <hora> | Quantidade por rodada: até <n> | Sensível: sim/não (sim = passa nas proteções da regra 3; vai a rascunho só se a linha editorial tiver "Assunto sensível em rascunho: sim")
- Categoria do site: <nome exato> (ID <n>) [+ categorias extras quando couber]
- Área de cobertura: <...> | Fora: <...>
- Atualizada em: AAAA-MM-DD

## Foco
Uma ou duas "pernas", cada uma em uma frase. Ex.:
1. O que a bancada do estado e os vereadores da cidade fizeram (voto, projeto, verba), com a fonte oficial.
2. O que muda para o morador com a decisão (serviço).

## Passo 1: ler
- `conteudo/linha-editorial.md`, `conteudo/radar/<frente>.md`, `conteudo/publicadas.md` (hoje e últimos 90 dias).
- Contar as matérias de hoje somando todas as frentes. Chegou no total do dia? Encerra.

## Passo 2: radar (anotar candidatos antes de escolher)
a) Agenda do radar: evento nos próximos 3 a 10 dias sem guia publicado; evento que terminou sem resultado publicado; data-gatilho do calendário.
b) "A verificar": resolver pelo menos uma pendência por rodada.
c) Fontes da frente (do mapa da região ou do perfil), na ordem:
   - <fonte 1> (<link>, como ler);
   - <fonte 2> ...
d) Só fatos dos últimos <n> dias.

## Passo 3: escolher
- Portão (precisa dos três): ângulo do lugar ou do público do site; fonte primária; informação nova (dado, serviço, explicação que os outros não deram).
- Repetição: busca no próprio site (`?s=` e REST) nos últimos 7 dias e nos concorrentes do mapa. Já deram o mesmo ângulo? Só entra com dado próprio ou serviço melhor.
- Sem publicidade disfarçada, sem promessa, sem "o melhor". Preço só da página oficial, com a data.
- Nunca completar cota: zero matéria é válido, com o motivo em uma linha.

## Passo 4: escrever
- Formatos desta frente: <ex.: guia de serviço do evento; "o que muda para você"; número da cidade com fonte; página pilar atualizada>.
- Tamanho: <600 a 1.000> palavras. Habilidade `materia-com-pergunta`.
- Imagem: `imagem-licenca-verificada`. SEO: habilidade do plugin da linha editorial. Conferência: `publicacao-checklist`.
- Salvar: `wordpress-rest-navegador`, em rascunho (ou publicado, se a linha editorial estiver em modo publicar; frente sensível passa antes nas proteções da regra 3).

## Passo 5: registrar
- Linha em `conteudo/publicadas.md` (com a frente).
- Radar: tirar o que foi feito, mover o que ficou para "a verificar", registrar descartes com o motivo.
- Relatório curto ao cliente: o que saiu, fontes, descartes, o que ele precisa fazer.

## Regras desta frente
- <ex.: nome de pessoa acusada só com processo público e sem adjetivo; resultado de jogo só depois da súmula oficial>
```

## `conteudo/radar/<frente>.md`

```markdown
# Radar: <frente>

## Agenda (próximos 60 dias)
| Data | O quê | Fonte | Situação (a fazer, guia publicado, resultado publicado) |

## A verificar
- <pendência> (desde AAAA-MM-DD; o que falta confirmar)

## Dados de contexto (número que volta sempre)
| Dado | Valor | Fonte | Data |

## Publicadas desta frente (últimas 20)
| Data | Título | Link |

## Descartadas (para não voltar)
| Data | Assunto | Motivo |

## Fontes que falharam
| Fonte | Problema | Desde |
```

## Cuidados ao escrever a frente

- Fonte com nome e link de verdade, tirada do mapa da região ou lida no site. Nunca invente endereço de fonte: se não achou, escreva "a descobrir" e ponha em "A verificar".
- Pessoa com cargo: nome, cargo e partido conforme a fonte oficial, com a data em que foi conferido.
- A frente não repete as regras gerais da habilidade `automacao-conteudo` (senha, fonte, imagem, sensíveis): ela só acrescenta o que é dela.
