---
name: controle-volume-rodada
description: Use em toda rodada de conteúdo para decidir quantas matérias publicar no dia (padrão 1 por dia útil, máximo 3), quais saem como rascunho, como manter o portão de qualidade e a deduplicação, e como fechar a rodada com relatório.
---

# Controle de volume da rodada

Decide **quantas** matérias saem por dia e **como** fechar a rodada. O que publicar: `pauta-trends-ganho-de-informacao`. Como publicar: `publicacao-checklist`.

Leia a linha editorial (`linha-editorial.md`, na pasta do site): quantidade por dia, modo (rascunho ou publicar), assuntos e fontes. Se não existir, use primeiro `automacao-conteudo`.

## 1. Regra de volume

- **Padrão: 1 matéria por dia útil.** A linha editorial pode pedir mais, **no máximo 3 por dia**.
- **É teto, não meta.** Dia sem pauta boa fecha com zero. Nunca complete cota nem divida uma pauta em duas.
- **Volume nunca baixa o portão:** ganho de informação (mínimo 3 pontos), fonte primária e deduplicação valem sempre.
- Mais pautas boas que vagas: fique com as de ângulo próprio e as que perdem valor se esperarem; as outras vão para a lista da semana, com a fonte.

## 2. Rascunho ou publicado

- Siga o modo da linha editorial.
- Saem **sempre como rascunho**: política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade.
- Sem fonte confiável, não escreve. Rede social nunca é fonte única. Imagem só com licença verificada (`imagem-licenca-verificada`), nunca gerada por IA de pessoa real.
- A senha do painel o cliente digita no navegador; nunca na conversa.

## 3. Início da rodada

1. Data pelo relógio do site. Quantas já saíram hoje (`publicadas.md` (na pasta do site) e o site).
2. Vagas = limite do dia menos o que já saiu. Sem vaga, a rodada só anota pautas.
3. Liste os fatos do dia ligados à linha editorial: é o checklist da rodada.

## 4. Fechamento

- Cada fato tem matéria **ou** motivo de descarte (repetido, sem fonte, abaixo do portão, sem vaga).
- Cada matéria ganha uma linha em `publicadas.md` (na pasta do site): data, título, palavra-chave, link, fontes.
- Tabelas legíveis no celular; foto com crédito.

## 5. Dia fraco

- Não baixe o portão. Puxe o calendário sazonal (`pesquisa-palavra-chave-duas-colunas`), uma página perene a atualizar ou um levantamento (`fonte-primaria-dados-abertos-br`). Nada passou: zero.
- Zeros seguidos no mesmo horário indicam horário errado: proponha mudar o horário ao cliente. Zero por falha de acesso não conta.

## 6. Alerta de indexação

Ação manual, muitos posts recentes "Rastreada, mas não indexada" ou queda forte de impressões no Search Console: **avise o cliente** e volte ao padrão de 1 por dia útil até entender a causa.

## 7. Relatório

Curto: matérias no dia e limite; o que virou matéria (título, link, rascunho ou publicado); o que foi descartado e por quê; alertas.
