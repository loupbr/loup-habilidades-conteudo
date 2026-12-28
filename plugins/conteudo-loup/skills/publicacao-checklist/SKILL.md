---
name: publicacao-checklist
description: Use antes e depois de gravar qualquer matéria ou post no WordPress - checklist único de publicação (plugins, campos fixos, SEO, redes, texto, imagem, tabelas, volume, rascunho ou publicar e verificação final).
---

# Checklist de publicação

Conferência de **todo** post. As regras editoriais (crédito da foto, assunto sensível, índice, gráfico, palavra-chave, tags) estão em `regras-editoriais.md`, na pasta do pacote, e valem acima desta habilidade. As outras habilidades cuidam da pauta e da apuração e terminam com "publicar pela `publicacao-checklist`". Em conflito com outra habilidade, vale esta (e, acima dela, `regras-editoriais.md`); o que a linha editorial do cliente disser vale acima das duas, menos para baixar o mínimo de tags.

## 0. Antes de tudo: linha editorial

Leia `conteudo/linha-editorial.md`: tipo de site (portal de notícia ou site de empresa), categorias, autor, tom, fontes preferidas e proibidas, concorrentes que não podem ser citados, quantidade por dia e **modo** (rascunho ou publicar). Se o arquivo não existir, pare e use `automacao-conteudo` primeiro.

Leia também `conteudo/publicadas.md`: se o mesmo assunto saiu nos últimos 90 dias, não publique outro post igual (atualize o antigo ou escolha outro ângulo).

## 1. Detectar os plugins

Rode `plugins-do-site-deteccao` antes de gravar SEO ou campos de redes. Chave de plugin que não está instalado é descartada sem erro. Siga o ramo detectado:
- plugin LB de SEO, se o site tiver: `lb-seo-otimizacao-post`;
- Yoast: `yoast-otimizacao-post`;
- Rank Math: `rank-math-otimizacao-post`.

## 2. Mecânica

Tudo pela REST no navegador do usuário, logado no painel: `wordpress-rest-navegador` (nonce, rascunho primeiro, mídia, limpeza de cache, conferência como visitante). **A senha do painel o próprio cliente digita no navegador, nunca na conversa.**

## 3. Campos fixos

- **Autor e categorias:** os da linha editorial, usando só IDs que existem (lidos na REST). Não crie categoria nova sem o cliente pedir.
- **Tags: 3 a 5, obrigatórias** (`regras-editoriais.md`, regra 7). Pessoas, lugares e temas da matéria; use a tag existente quando houver (busca pela REST) e crie a que faltar; nunca tag genérica com o nome do site, "notícias" ou a categoria repetida. **Com menos de 3 tags, a matéria não é publicada.**
- **Dois títulos** (`regras-editoriais.md`, regra 6):
  - **o que o leitor vê** (título do post, H1 e capa): frase de notícia com sujeito e verbo, que conta o fato; sem o molde "Palavra-chave: complemento" ou "Tema: número"; no máximo um número, só se for o centro da notícia; sem prefixo de formato ("Vídeo:", "Vídeo;", "Fotos:");
  - **o do Google** (título SEO): começa pela palavra-chave, até ~60 caracteres, nunca igual ao do leitor.
- **Conferência dos títulos antes de gravar.** Meça no script (`.length`) e compare os dois. **Não grave** se:
  - os dois títulos forem iguais, ou o título SEO estiver vazio ou só com o modelo do plugin (`{titulo}`, `%%title%%`, `%title%`);
  - o título SEO passar de 65 caracteres;
  - o título do leitor começar com prefixo de formato ou seguir o molde "X: Y".

  Corrija e confira de novo. Exemplo: "Recesso de Natal em Barreiras: prefeitura fecha de 24 a 31 de dezembro e só volta no dia 4" vira, para o leitor, "Prefeitura de Barreiras fecha no recesso de Natal e só reabre em 4 de janeiro" e, para o Google, "Recesso de Natal em Barreiras: prefeitura fecha até 31/12". Mais exemplos na regra 6.
- **SEO:** palavra-chave, título SEO (acima), descrição de 120 a 160, título e imagem de compartilhamento (Open Graph), categoria principal. Aprovado = análise do plugin sem item reprovado e títulos aprovados na conferência acima.
- **Redes** (se o site tiver plugin de redes, no mesmo pedido REST): 3 a 5 pontos de até 140 caracteres; legenda de 1 a 3 frases; hashtags do fato e dos personagens, não só as da marca; roteiro de vídeo de 60 a 110 palavras terminando com "Leia no <nome do site>"; campo "não publicar nas redes" ligado em correção, nota sensível ou morte com nome em destaque.

## 4. Texto

- Matéria de dado, ranking ou explicação: `materia-com-pergunta`.
- Fonte primária citada pelo nome, numa frase do texto (`fonte-primaria-dados-abertos-br`; `regras-editoriais.md`, regra 11). Nada de seção, lista ou parágrafo "Fonte:" ou "Fontes" no fim, nem crédito de foto repetido depois do texto. **Sem fonte confiável, não escreve.** Rede social nunca é fonte única.
- **Links internos: de 2 a 4, no próprio texto** (`regras-editoriais.md`, regra 8): em palavras da frase, para matérias publicadas do mesmo site (achadas no índice, seção 1.2 da `wordpress-rest-navegador`). Nunca "clique aqui", nem link solto, nem para a própria matéria, nem dois para a mesma. Sem matéria relacionada, sai sem link e sem inventar. Nada de bloco "Leia também" no fim.
- **Assunto em série** (`regras-editoriais.md`, regra 9): se o site já tem 3 ou mais matérias publicadas do mesmo fato que continua (concurso, obra, processo), a matéria leva um link para o guia do assunto, o título do Google começa pela busca daquela etapa, com o termo oficial e o ano, e o guia é atualizado depois de gravar. Sem guia: procure um rascunho de guia parado e complete esse; se não houver, crie.
- **Vídeo** (`regras-editoriais.md`, regra 10): matéria com vídeo no texto sai com o formato "Vídeo" (`format: "video"`; no editor, caixa Formato). O vídeo da notícia é o primeiro bloco de vídeo (Incorporar do YouTube ou Vídeo com mp4), no primeiro nível do texto, com legenda e crédito; mp4 com imagem destacada. Sem vídeo, formato Padrão.
- Não copiar texto de outro site: só citação curta, entre aspas, com o nome do veículo.
- Nada de acusação sem documento oficial, boato ou vida privada. Concorrentes proibidos na linha editorial não são citados nem linkados.
- Site de empresa: o texto fala do assunto do cliente e termina com uma chamada simples para o contato ou o serviço. Portal de notícia: pode terminar convidando o leitor a comentar.

## 5. Imagem

1. Use `imagem-licenca-verificada`: foto oficial de divulgação, quadro de vídeo oficial ou licença livre, com crédito na legenda.
2. **Sem licença verificada, não usa imagem.** **Nunca imagem gerada por IA de pessoa real.**
3. A destacada é **sempre foto real** do assunto. Gráfico, tabela ou arte de dados vai só no corpo.
4. A destacada não se repete no corpo.
5. Trocou a destacada? Troque também a imagem de compartilhamento no plugin de SEO.

## 6. Tabelas

Tabela e gráfico seguem a `tabela-e-grafico`: HTML pronto, já no padrão, nas cores do site (`conteudo/marca.json`), dentro de bloco HTML. **Nunca `<table>` solta**: sem o invólucro `<figure class="wp-block-table ... lb-tabela">`, o tema não reconhece a tabela e ela sai crua. Tabelas do mesmo tipo com as mesmas colunas e na mesma ordem. Confira antes de gravar e de novo na releitura (`tabela-e-grafico`, seção 4). No relatório: "tabelas: N no padrão, N convertidas; gráficos: N".

## 7. Volume e modo

- **Padrão: 1 post por dia útil. Máximo: 3 por dia**, mesmo que a linha editorial peça mais. Detalhe em `controle-volume-rodada`.
- Mais vale nenhum post do que um post fraco: o que não passa no portão de qualidade não sai.
- **Assunto sensível** (política, eleição, saúde ou remédio, justiça ou crime com nome de pessoa, finanças ou investimento, acidentes e mortes, menores de idade): publica direto no modo publicar, **se passar nas proteções** da regra 3 de `regras-editoriais.md` (sem nome de menor, sem dado pessoal exposto, imagem revisada, linguagem que não acusa). Vai para rascunho só se a linha editorial tiver `Assunto sensível em rascunho: sim`, ou se falhar em uma proteção que não dá para corrigir.
- Fora desses temas, segue o modo da linha editorial (rascunho ou publicar).

## 8. Depois de gravar

1. **Releia pela REST** (`context=edit`): conteúdo, campos de SEO e de redes, destacada fora do corpo, tabelas no padrão, status certo (rascunho ou publicado).
2. Publicado: limpe o cache e confira a página como visitante (título, imagem de compartilhamento certa).
3. **Registre em `conteudo/publicadas.md`:** data, título, palavra-chave, link, fontes e origem das imagens.
4. Diga ao cliente o que foi feito, com o link de cada post (ou do rascunho no painel) e o que ficou para ele revisar.
