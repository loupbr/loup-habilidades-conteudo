# Regras editoriais da automação de conteúdo

**Versão das regras: 1.3.0 (22/12/2026)**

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
6. **Dois títulos diferentes e palavra-chave natural.** Toda matéria sai com **dois títulos que não se repetem**: o que o leitor vê e o do Google. E com a palavra-chave de foco preenchida no plugin de SEO do site, sem texto forçado.
   - **Título que o leitor vê** (título do post, que aparece no H1 da matéria e na capa):
     - é uma **frase de notícia, com sujeito e verbo**, que conta o fato e dá vontade de clicar. Se a pessoa mandou um título bom, parta dele;
     - **não segue o molde "Palavra-chave: complemento"** (ex.: "Recesso de Natal em Barreiras: prefeitura fecha...") **nem "Tema: número"** (ex.: "Veículos com 20 anos ou mais no Oeste da Bahia: 1 em cada 4"). Esse molde é do título do Google; na capa, parece título de SEO e não convence ninguém a clicar;
     - **no máximo um número**, e só se ele for o centro da notícia;
     - **sem prefixo de formato** ("Vídeo:", "Vídeo;", "Fotos:", "Veja:", "Ao vivo:"). O vídeo e as fotos aparecem dentro da matéria.
   - **Título para o Google** (campo de título do plugin de SEO):
     - **começa pela palavra-chave**, escrita igual. Aqui o molde "palavra-chave: complemento" é permitido;
     - tem **até cerca de 60 caracteres**;
     - **nunca é igual ao título que o leitor vê.** Campo vazio, ou com o modelo do plugin que só repete o título (`{titulo}`, `%%title%%`, `%title%`), conta como igual.
   - **Descrição para o Google:** leva a palavra-chave numa frase natural.
   - **Qual palavra-chave:** sempre do fato principal, nunca de um detalhe secundário (objeto, cor, roupa). Se já foi usada no site, diferencie com o lugar, o nome ou a data (ex.: "drogas 2 de Julho Camaçari"), sem trocar de assunto.
   - **Sem frase forçada:** a palavra-chave entra no texto só onde soa natural. A primeira frase é um lead de notícia. Nenhuma frase do texto, subtítulo ou descrição começa com "Palavra-chave: ...". O subtítulo (h2) não precisa conter a palavra-chave.
   - **Nota de SEO:** vale aceitar uma nota um pouco menor em troca de um texto bom.
   - **Conferência antes de gravar** (`publicacao-checklist`, seção 3, e `wordpress-rest-navegador`, seção 3). A matéria **não é gravada** quando:
     - os dois títulos são iguais (ou o do Google está vazio ou só repete o título);
     - o título do Google passa de **65 caracteres**;
     - o título do leitor começa com prefixo de formato ou segue o molde "X: Y" (tema, dois-pontos, complemento).

     Nesses casos, corrija o título antes de gravar e confira de novo. Uma citação entre aspas dentro de uma frase com verbo não conta como molde "X: Y".
   - **Exemplos (casos reais do Portal do Cerrado, dezembro de 2026):**

     | Antes | Título que o leitor vê (depois) | Título para o Google (depois) |
     |---|---|---|
     | Recesso de Natal em Barreiras: prefeitura fecha de 24 a 31 de dezembro e só volta no dia 4 | Prefeitura de Barreiras fecha no recesso de Natal e só reabre em 4 de janeiro | Recesso de Natal em Barreiras: prefeitura fecha até 31/12 |
     | Veículos com 20 anos ou mais no Oeste da Bahia: 1 em cada 4, e a fatia sobe | Um em cada quatro veículos do Oeste da Bahia já passou dos 20 anos de uso | Veículos com 20 anos no Oeste da Bahia: frota envelhece |
     | Mulher é presa suspeita de ferir homem com arma branca em Formosa do Rio Preto (igual nos dois campos) | Mulher é presa suspeita de ferir homem com arma branca em Formosa do Rio Preto | Mulher presa em Formosa do Rio Preto após ferir homem |
     | Vídeo; "Cortei o umbigo..." | Sem o prefixo: a frase conta o fato, e a fala entra entre aspas só se couber | Começa pela palavra-chave do fato, não por "Vídeo" |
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
| 1.3.0 | 22/12/2026 | Regra 6: título que o leitor vê é frase de notícia com sujeito e verbo, sem molde "X: Y", sem prefixo de formato e com no máximo um número; título do Google começa pela palavra-chave, até ~60 caracteres e nunca igual ao do leitor; conferência antes de gravar barra títulos iguais, Google acima de 65 caracteres, prefixo e molde "X: Y" |
