---
name: youtube-do-cliente
description: Cria o canal do YouTube da empresa, liga o envio automático pela API do YouTube (uma vez só, pelo Chrome do cliente) e publica os vídeos prontos da pasta 04-final direto no canal, como privados para o cliente liberar. Use quando o cliente escrever "conectar youtube", "criar canal", "publicar no youtube", "enviar vídeo para o youtube" ou quando um vídeo da habilidade video-do-cliente estiver pronto para subir.
---

# YouTube do cliente

O vídeo pronto sobe para o canal da empresa sem ninguém abrir o YouTube Studio. O envio usa a API oficial do YouTube com um acesso que o próprio cliente cria e autoriza uma vez, na conta Google dele. As chaves ficam só no computador dele, numa pasta por site:

```
<pasta do usuário>/.loup-youtube/<site>/client_secret.json   (baixado do Google Cloud)
<pasta do usuário>/.loup-youtube/<site>/token.json           (criado no primeiro login)
```

Essa pasta fica **fora** da pasta do site e nunca é lida, copiada ou mostrada na conversa.

Script: `scripts/youtube-publicar.mjs`, nesta habilidade. Só precisa do Node, sem instalar mais nada.

## Regras

- Tudo pelo Chrome do cliente, no perfil da empresa, logado na conta Google **dona do canal** (ver `automacao-conteudo/computador-e-chrome.md`, no pacote de conteúdo).
- O cliente aceita os termos, confirma pelo celular e baixa o arquivo de credenciais. O Claude mostra onde clicar e preenche só nomes e opções.
- Todo vídeo sobe como **privado**. Público só com o ok do cliente para aquele vídeo (`--confirmo-publico`), ou agendado, se ele pedir.
- Nunca envie o mesmo vídeo duas vezes: o script recusa se já existe `resultado-youtube.json` na pasta de publicação.

## 1. `criar canal` (se a empresa ainda não tem)

1. No Chrome, entre em youtube.com com a conta Google da empresa.
2. Foto no alto › **Criar um canal**. Use o nome do site ou da empresa. Prefira canal de marca (nome da empresa), não o nome da pessoa.
3. **Personalizar o canal** (YouTube Studio › Personalização):
   - foto e banner da pasta `marca/` (o banner tem 2560 × 1440 px, com o conteúdo importante no centro, 1546 × 423 px);
   - descrição: o que o canal mostra, para quem, e o endereço do site;
   - link do site.
4. **Verificar o canal pelo telefone** (youtube.com/verify): quem faz é o cliente. Sem isso, não dá para pôr miniatura personalizada nem vídeo com mais de 15 minutos.
5. Anote o endereço e o ID do canal (Studio › Personalização › Informações básicas) em `conteudo/redes.md` (ou em `NOTAS.md`, se não houver conteúdo).
6. Se o site usa o plugin LB YouTube, ponha o ID do canal na tela dele, para a página de vídeos e a faixa "Ao vivo" funcionarem.

## 2. `conectar youtube` (uma vez, cerca de 15 minutos)

Faça com o cliente, no Chrome, logado na conta dona do canal:

1. **Projeto**: console.cloud.google.com › seletor de projetos › **Novo projeto**, com o nome `YouTube <site>`.
2. **API**: APIs e serviços › Biblioteca › **YouTube Data API v3** › Ativar.
3. **Tela de consentimento** (APIs e serviços › Tela de consentimento OAuth, ou "Google Auth Platform"):
   - tipo **Externo**;
   - nome do app `Publicador <site>`;
   - e-mail de suporte e de contato: o e-mail da empresa;
   - em **Público-alvo › Usuários de teste**, adicione o e-mail da conta do canal.
4. **Publicar o app**: em Público-alvo, clique em **Publicar app** (fica "Em produção"). Em modo de teste, o login vence a cada 7 dias e a automação para. Para uso da própria empresa não precisa de verificação do Google; o aviso "app não verificado" aparece no login, e o cliente segue em Avançado › Continuar.
5. **Credencial**: Credenciais › Criar credenciais › **ID do cliente OAuth** › tipo **App para computador** › Criar › **Baixar JSON**.
6. **Guardar o arquivo** (o cliente move, o Claude não abre o arquivo): crie a pasta `.loup-youtube\<site>` dentro da pasta do usuário e mova o JSON baixado para lá com o nome `client_secret.json`.
   - Windows: `C:\Users\<você>\.loup-youtube\<site>\client_secret.json`
   - Mac: `~/.loup-youtube/<site>/client_secret.json`

   Para criar a pasta, o Claude pode rodar `node -e "require('fs').mkdirSync(require('path').join(require('os').homedir(),'.loup-youtube','<site>'),{recursive:true})"`.
7. **Primeiro login**: rode `node <esta habilidade>/scripts/youtube-publicar.mjs auth --site=<site>`. O navegador abre a tela do Google: o cliente escolhe a conta do canal, segue em Avançado › Continuar e autoriza. O script grava o `token.json` e mostra "OK".
8. **Teste sem enviar nada**: com um vídeo pronto, rode `publicar <pasta> --site=<site> --simular` (seção 3). Depois, o primeiro envio de verdade, como privado.
9. Anote em `conteudo/redes.md`: "YouTube: envio pela API ligado em AAAA-MM-DD (privado por padrão)". Nada de chave nem token.

## 3. `publicar no youtube`

Para um vídeo pronto em `video/<aaaa-mm-dd-assunto>/04-final/`:

1. Monte `video/<aaaa-mm-dd-assunto>/05-publicacao/publicacao.json` com o modelo `scripts/publicacao.exemplo.json`:
   - `arquivos`: vídeo, miniatura (1280 × 720, JPG) e legenda `.srt` (caminhos relativos à pasta `05-publicacao`, ou copie os arquivos para lá);
   - `titulo` com até 100 caracteres e a palavra-chave no começo;
   - `descricao` com resumo, capítulos com tempo (`0:00 ...`), fontes e o link do site;
   - `tags`, `categoria`, `idioma`;
   - `privacidade` = `private`; `agendar` (data e hora ISO, só com `private`) quando o cliente pedir;
   - `conteudoSintetico` = `true` quando houver voz ou imagem feita por IA;
   - `playlist` com o nome da lista (o script cria se não existir);
   - `comentarioFixado`, se houver (a API não fixa: o script mostra o texto para o cliente fixar).
2. Simule: `node <esta habilidade>/scripts/youtube-publicar.mjs publicar "<pasta 05-publicacao>" --site=<site> --simular`.
3. Envie: o mesmo comando sem `--simular`. O resultado (link do vídeo e do Studio) fica em `resultado-youtube.json`.
4. Diga ao cliente o link do Studio para ele assistir e liberar, e o que ficou pendente (miniatura, legenda, lista, comentário fixado).
5. Anote no `ESTADO.md` do vídeo: enviado em, link, situação (privado, agendado ou público).

## Limites do YouTube

- **Projeto novo da API**: o Google pode travar os vídeos enviados como privados até o projeto passar pela auditoria ("YouTube API Services - Audit"). Se acontecer, o cliente libera o vídeo no Studio (Visibilidade › Público) ou pede a auditoria. É regra do Google.
- **Cota**: 10.000 unidades por dia; cada envio gasta cerca de 2.100 (uns 4 vídeos por dia).
- **Shorts e redes**: os vídeos curtos vão pelo plugin de redes do site (Buffer), com a habilidade `redes-do-site` do pacote de conteúdo.
- **Para revogar o acesso**: myaccount.google.com/permissions e apague a pasta `.loup-youtube/<site>`.

## Quando parar e avisar

- "Token expirado" ou "invalid_grant": o app ficou em modo de teste (passo 2.4) ou o cliente revogou o acesso. Refaça o passo 2.7.
- "quotaExceeded": acabou a cota do dia; tente amanhã.
- O Google pediu verificação da conta ou do telefone: é do cliente.
