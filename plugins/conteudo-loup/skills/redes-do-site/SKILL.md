---
name: redes-do-site
description: Cria, liga e valida as redes sociais do site, uma de cada vez, pelo Chrome do cliente, e deixa cada uma publicando sozinha a partir do site (plugin LB Social ou o plugin de redes que o site usar). Use quando o cliente escrever "redes sociais", "conectar <rede>" (facebook, instagram, threads, bluesky, telegram, x, linkedin, pinterest, mastodon, tumblr, google meu negócio, buffer, tiktok, youtube), "validar redes" ou "como estão as redes".
---

# Redes sociais do site

Cada matéria publicada no site vai sozinha para as redes. Quem envia é o plugin de redes do site; no LB Social, o painel fica no item **Redes sociais** do menu do painel, endereço `https://<site>/wp-admin/admin.php?page=lb-social`, com uma aba por rede. Cada aba tem um passo a passo próprio, os campos e o botão **Testar conexão**.

Esta habilidade conduz o cliente rede por rede, pelo Chrome dele, no perfil da empresa (ver `automacao-conteudo/computador-e-chrome.md`). Os passos e os termos da rede saem da aba do plugin, que é atualizada junto com ele: leia a aba antes de cada rede e siga o que está lá.

## Regras

- **Senha, token e chave secreta: quem digita é o cliente.** O Claude abre a página certa, mostra onde clicar e preenche só o que não é segredo: nome do app, endereço do site, endereço de retorno (OAuth), política de privacidade, nome do canal. A chave, o token, a senha e o código de verificação o cliente copia e cola ele mesmo no campo do plugin. Se o cliente colar um segredo na conversa, não use; peça para apagar e gerar outro.
- **Criar conta**: a conta é sempre da empresa do cliente, com o e-mail da empresa. Quem aceita os termos da rede é o cliente.
- **Uma rede por vez**, do começo ao teste. Não abra três cadastros ao mesmo tempo.
- **Teste de verdade antes de dizer "pronto"**: botão Testar conexão e, quando o plugin oferece, uma publicação de teste. Só depois a rede conta como ligada.
- **Nunca publicar em nome do cliente fora do plugin**: a habilidade não posta direto nas redes. Ela só deixa a ligação pronta.

## Comandos

| O cliente escreve | O que acontece |
|---|---|
| `redes sociais` | Mostra a situação de cada rede (lê `conteudo/redes.md` e a tela do plugin) e sugere a ordem. |
| `conectar <rede>` | Passo a passo daquela rede, do cadastro ao teste. |
| `validar redes` | Clica em Testar conexão em todas as redes ligadas e atualiza `conteudo/redes.md`. Serve também como rotina mensal. |

## Ordem sugerida (do mais simples ao mais demorado)

1. **Bluesky, Mastodon, Telegram**: minutos, sem aprovação.
2. **Facebook e Instagram** (um app só da Meta) e **Threads** (o mesmo app, mais um caso de uso).
3. **Google Meu Negócio**: perfil verificado da empresa; direto pelo Google ou pelo Buffer.
4. **Buffer**: cobre TikTok, YouTube Shorts, página do LinkedIn, X e Pinterest sem esperar aprovação.
5. **LinkedIn, Pinterest e X direto**: dependem de aprovação da rede (dias ou semanas).
6. **YouTube**: canal da empresa e envio dos vídeos longos pela API, com a habilidade `youtube-do-cliente` do pacote de vídeo. Os Shorts vão pelo Buffer.

Rede que o cliente não usa e não quer criar fica de fora. Anote em `conteudo/redes.md` com o motivo, para não oferecer de novo.

## `conectar <rede>`: o roteiro

1. **Abrir a aba da rede no painel do site**, no Chrome: `admin.php?page=lb-social&aba=<rede>`. Abas: `facebook` (Facebook e Instagram), `threads`, `bluesky`, `telegram`, `x`, `google`, `buffer`, `pinterest`, `mastodon`, `tumblr`, `linkedin`, `video` (vídeo curto e avatar). Leia o passo a passo da aba ("Passo a passo: ...", o tempo e o custo) e diga ao cliente, em 3 linhas, o que vai acontecer e quanto tempo leva.
2. **A conta existe?** Procure o perfil da empresa na rede (busca pelo nome do site). Achou: confirme com o cliente que é dele. Não achou: abra a página de cadastro da rede numa aba nova e acompanhe o cliente.
   - Nome do perfil: o nome do site.
   - Usuário: o mais curto disponível, igual ao das outras redes, quando der.
   - Foto e capa: da pasta `marca/` (logo em quadrado; capa no tamanho da rede).
   - Bio: uma linha com o que o site cobre e o endereço do site.
3. **Criar o app ou o acesso**, quando a rede pede (Meta, Google, LinkedIn, Pinterest, Tumblr, X direto): siga os passos da aba. Preencha os campos que não são segredo e copie os valores que o plugin mostra (endereço de retorno, domínio, política de privacidade).
4. **O cliente cola os segredos** nos campos do plugin e clica em Salvar. Se a rede usa login (botão **Conectar** no plugin), o cliente clica e autoriza na tela da rede.
5. **Testar**: botão Testar conexão. Deu erro? Leia a mensagem do plugin (ela diz o que falta) e corrija com o cliente. Ainda com erro depois de 2 tentativas: pare e anote o erro exato em `conteudo/redes.md`, sem nenhum segredo.
6. **Escolher o destino**, quando a rede pede (página do Facebook, conta do Instagram, quadro do Pinterest, local do Google, página do LinkedIn): botões de buscar e escolher do plugin.
7. **Publicação de teste**, quando o plugin oferece: confira na rede que apareceu certo (imagem, texto, link) e apague a de teste se o cliente quiser.
8. **Registrar** em `conteudo/redes.md` e dizer ao cliente o que ficou pronto e qual é a próxima rede.

## `conteudo/redes.md`

```markdown
# Redes sociais do site

| Rede | Perfil (endereço) | Como publica (direto, Buffer, não usa) | Situação (ligada, falta aprovação, erro, fora) | Testada em | Observação |
|---|---|---|---|---|---|

## Avisos de validade
- LinkedIn: o acesso vale 60 dias; reconectar até AAAA-MM-DD.
- Meta: reconectar se o cliente trocar a senha do Facebook.
```

Nunca anote senha, token, chave ou código neste arquivo.

## Depois de ligar

- **Painel do cliente da Loup**: com o LB Social ativo e o site ligado à Loup, as redes ligadas aparecem no relatório do site, no Portal do Cliente.
- **Automação de conteúdo**: as rodadas preenchem os campos de redes da matéria (pontos do carrossel, legenda, hashtags, roteiro do vídeo), conforme a aba "Automação e revisão" do plugin. Habilidade `plugins-do-site-deteccao` para os nomes dos campos.
- **Revalidar todo mês** (`validar redes`), ou quando o relatório de uma rodada disser que uma rede falhou.

## Quando parar e avisar

- A rede pediu verificação por documento, telefone ou selfie: é do cliente. Explique e espere.
- A rede bloqueou a conta ou pediu revisão: não insista; anote e avise.
- O site não tem plugin de redes: diga que as redes precisam de um plugin no site (o LB Social, para os clientes da Loup) e pare.
