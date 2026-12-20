# Regras editoriais da automação de conteúdo

**Versão das regras: 1.2.0 (20/12/2026)**

Fonte única das regras editoriais. Vale para toda rodada (frente, matéria avulsa, validação) e para toda automação que use este pacote. As habilidades seguem estas regras; quando uma habilidade disser outra coisa, vale este arquivo.

Quem muda uma regra: muda aqui, sobe a versão das regras e a do pacote e anota na tabela de versões no fim deste arquivo.

## As regras

1. **Foto com crédito.** Toda imagem traz a fonte na legenda: foto oficial, quadro de vídeo oficial ou foto de licença livre (`imagem-licenca-verificada`).
2. **Legenda da cena.** A legenda descreve o que aparece na foto e não repete o título.
3. **Assunto sensível publica direto, com todas as proteções.** Política e eleição, saúde e remédio, justiça ou crime com nome de pessoa, finanças e investimento, acidentes e mortes, menores de idade: a matéria segue o modo do site (rascunho ou publicar) como qualquer outra, **desde que passe nas proteções**:
   - **sem nome de menor de idade** (nem foto, escola ou endereço que o identifique);
   - **sem dado pessoal exposto** (CPF, telefone, endereço, placa, documento de pessoa);
   - **imagem revisada** (`imagem-licenca-verificada`: sem vítima, velório ou pessoa em situação sensível, mesmo com foto oficial);
   - **linguagem que não acusa:** quem é só suspeito ou investigado aparece como tal, com a fonte oficial; nada de condenação sem decisão, boato ou vida privada;
   - fonte oficial citada e conferida. Falhou em qualquer item: corrija o texto; se não der para corrigir, a matéria vai para rascunho e o relatório diz o motivo.

   **Exceção escolhida pelo cliente:** se a linha editorial tiver `Assunto sensível em rascunho: sim`, esses assuntos saem sempre em rascunho, para o cliente revisar. Sem a opção, ou com `não`, vale a regra de cima (padrão: publica direto). A opção vem da configuração do cliente no Portal (campo `sensivel_rascunho` do agente do site, booleano, padrão falso: ligado = rascunho, desligado = publica direto); enquanto o Portal não a enviar, vale a linha `Assunto sensível em rascunho` de `conteudo/linha-editorial.md` (`automacao-conteudo`, seção 1).
4. **Índice antes de escrever.** Confira o índice do site, **rascunhos inclusos**, para não repetir assunto já publicado ou já em rascunho (`wordpress-rest-navegador`, seção 1.2).
5. **Gráfico só quando compara.** Gráfico entra quando há comparação (tempo, lugar, grupo); número solto vai no texto. Tabela e gráfico já saem formatados (`tabela-e-grafico`).
6. **Palavra-chave de foco, natural.** Toda matéria sai com a palavra-chave de foco preenchida no plugin de SEO do site, sem texto forçado:
   - **título que o leitor vê:** jornalístico, com o fato principal (quem fez o quê, onde). Não precisa começar pela palavra-chave. Se a pessoa mandou um título bom, parta dele;
   - **título para o Google:** é o único que começa pela palavra-chave, escrita igual. A palavra-chave entra também na descrição para o Google, numa frase natural;
   - **qual palavra-chave:** sempre do fato principal, nunca de um detalhe secundário (objeto, cor, roupa). Se já foi usada no site, diferencie com o lugar, o nome ou a data (ex.: "drogas 2 de Julho Camaçari"), sem trocar de assunto;
   - **sem frase forçada:** ela entra no texto só onde soa natural. A primeira frase é um lead de notícia. Nenhuma frase, título, subtítulo ou descrição começa com "Palavra-chave: ...". O subtítulo (h2) não precisa conter a palavra-chave;
   - **nota de SEO:** vale aceitar uma nota um pouco menor em troca de um texto bom.
7. **Tags: de 3 a 5, ligadas ao assunto.** Toda matéria, em rascunho ou publicada, sai com **3 a 5 tags** que dizem do que ela fala:
   - **o quê:** pessoas, lugares (cidade, bairro, praia, órgão) e temas da matéria. Ex.: o nome do município, o órgão que anunciou, o evento, o tema ("cesta de Natal", "praias impróprias");
   - **tag existente primeiro:** antes de criar, procure pela REST (`GET /wp-json/wp/v2/tags?search=<termo>&_fields=id,name,count&per_page=20`). Se existir a mesma tag com outra grafia (acento, maiúscula, plural), use a existente;
   - **crie a que faltar:** `POST /wp-json/wp/v2/tags` com `{name}`, nome com a grafia certa (nome próprio com maiúscula, tema em minúscula). Tag nova vale para nome de pessoa, lugar, órgão ou evento que a matéria trata;
   - **nunca tag genérica:** o nome do site, "notícias", "destaque", o nome do estado sozinho num site que só fala daquele estado, a categoria repetida como tag, ou uma frase inteira;
   - **matéria sem tag não sai:** com menos de 3 tags, a matéria não é publicada nem salva como pronta. A conferência antes de gravar (`publicacao-checklist` e `wordpress-rest-navegador`, seção 3) barra. A validação (`validar-materias`) completa as que já estão no ar.
8. **Links internos no próprio texto: de 2 a 4.** Toda matéria leva de **2 a 4 links** para matérias do mesmo site sobre o assunto, colocados **em palavras do próprio texto**. Motivo: o "Leia também" no fim da matéria afasta o leitor dos comentários e dos outros chamados para ação; o link no meio do texto não.
   - **onde:** na expressão que já faz parte da frase (o nome do órgão, do lugar, do tema ou do fato que a outra matéria cobre). Nunca "clique aqui", "saiba mais", "leia também" nem o endereço solto;
   - **para onde:** só matérias **publicadas** do próprio site. Rascunho, agendada e página de outro site não valem;
   - **como achar:** no índice do site que a regra 4 já consulta (`wordpress-rest-navegador`, seção 1.2), procure pelo assunto e pelas tags da matéria e escolha as mais próximas. Guarde o endereço (`link`) de cada uma;
   - **sem repetir:** nenhum link para a própria matéria e nenhum par de links para a mesma matéria. Cada link vai em uma expressão diferente;
   - **sem relacionada, sem link:** se o site não tem matéria publicada sobre o assunto, a matéria sai sem link interno, sem inventar e sem forçar uma ligação fraca. Se achar só uma, vale uma. O relatório diz "sem link interno: nenhuma matéria relacionada";
   - **não substitui** o link para a fonte oficial; esse segue como está.

## Versões das regras

| Versão | Data | O que mudou |
|---|---|---|
| 1.0.0 | 19/12/2026 | Arquivo criado com as regras 1 a 6 e a regra 7 (tags de 3 a 5, obrigatórias) |
| 1.1.0 | 19/12/2026 | Regra 3: assunto sensível publica direto, com as proteções; rascunho só se o cliente ligar "Assunto sensível em rascunho" |
| 1.2.0 | 20/12/2026 | Regra 8: de 2 a 4 links internos no próprio texto, para matérias publicadas do mesmo site; sem relacionada, sem link. Regra 6: palavra-chave natural (título jornalístico, só o título do Google começa pela palavra-chave, sem frase forçada) |
