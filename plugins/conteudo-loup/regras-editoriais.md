# Regras editoriais da automação de conteúdo

**Versão das regras: 1.0.0 (19/12/2026)**

Fonte única das regras editoriais. Vale para toda rodada (frente, matéria avulsa, validação) e para toda automação que use este pacote. As habilidades seguem estas regras; quando uma habilidade disser outra coisa, vale este arquivo.

Quem muda uma regra: muda aqui, sobe a versão das regras e a do pacote e anota na tabela de versões no fim deste arquivo.

## As regras

1. **Foto com crédito.** Toda imagem traz a fonte na legenda: foto oficial, quadro de vídeo oficial ou foto de licença livre (`imagem-licenca-verificada`).
2. **Legenda da cena.** A legenda descreve o que aparece na foto e não repete o título.
3. **Assunto sensível em rascunho.** Política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade: a matéria fica em rascunho para revisão humana, mesmo no modo publicar.
4. **Índice antes de escrever.** Confira o índice do site, **rascunhos inclusos**, para não repetir assunto já publicado ou já em rascunho (`wordpress-rest-navegador`, seção 1.2).
5. **Gráfico só quando compara.** Gráfico entra quando há comparação (tempo, lugar, grupo); número solto vai no texto. Tabela e gráfico já saem formatados (`tabela-e-grafico`).
6. **Palavra-chave de foco.** Toda matéria sai com a palavra-chave de foco preenchida no plugin de SEO do site.
7. **Tags: de 3 a 5, ligadas ao assunto.** Toda matéria, em rascunho ou publicada, sai com **3 a 5 tags** que dizem do que ela fala:
   - **o quê:** pessoas, lugares (cidade, bairro, praia, órgão) e temas da matéria. Ex.: o nome do município, o órgão que anunciou, o evento, o tema ("cesta de Natal", "praias impróprias");
   - **tag existente primeiro:** antes de criar, procure pela REST (`GET /wp-json/wp/v2/tags?search=<termo>&_fields=id,name,count&per_page=20`). Se existir a mesma tag com outra grafia (acento, maiúscula, plural), use a existente;
   - **crie a que faltar:** `POST /wp-json/wp/v2/tags` com `{name}`, nome com a grafia certa (nome próprio com maiúscula, tema em minúscula). Tag nova vale para nome de pessoa, lugar, órgão ou evento que a matéria trata;
   - **nunca tag genérica:** o nome do site, "notícias", "destaque", o nome do estado sozinho num site que só fala daquele estado, a categoria repetida como tag, ou uma frase inteira;
   - **matéria sem tag não sai:** com menos de 3 tags, a matéria não é publicada nem salva como pronta. A conferência antes de gravar (`publicacao-checklist` e `wordpress-rest-navegador`, seção 3) barra. A validação (`validar-materias`) completa as que já estão no ar.

## Versões das regras

| Versão | Data | O que mudou |
|---|---|---|
| 1.0.0 | 19/12/2026 | Arquivo criado com as regras 1 a 6 e a regra 7 (tags de 3 a 5, obrigatórias) |
