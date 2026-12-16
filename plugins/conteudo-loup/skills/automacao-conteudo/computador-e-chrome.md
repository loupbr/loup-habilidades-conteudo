# Computador, Chrome e permissões: a automação rodando sozinha

A automação só é automática se ninguém precisar clicar em "permitir" nem entrar de novo nas contas a cada rodada. Este é o preparo, feito uma vez com o cliente (comando `preparar o computador`). Siga na ordem e marque o que ficou pronto em `conteudo/linha-editorial.md` ("Computador preparado em: AAAA-MM-DD").

## 1. O navegador é o Chrome do cliente

Tudo o que precisa de login (painel do site, Gmail, Google Analytics, Search Console, Google Trends, redes sociais) roda no **Chrome do cliente**, pela extensão Claude in Chrome. As contas da empresa já estão logadas lá. O navegador embutido do app do Claude fica só como plano B, para leitura de página pública.

1. **Um perfil do Chrome só da empresa.** No Chrome, clique na foto no alto à direita, depois em "Adicionar" e crie o perfil com o nome da empresa. Entre nele com a conta Google da empresa e ative a sincronização. O Google mantém as contas logadas no perfil sincronizado.
2. **A extensão.** Nesse perfil, instale a extensão Claude in Chrome (chromewebstore.google.com, procure "Claude"). Entre com a mesma conta do Claude que o cliente usa no aplicativo.
3. **Ligar no Claude.** No aplicativo do Claude, aba Code, escreva `/chrome` e ative a opção de usar o Chrome por padrão ("Enable Chrome by default"). Teste: peça ao Claude para abrir o painel do site no Chrome.
4. **Entrar nas contas uma vez, nesse perfil:**
   - painel do site, marcando **"Lembrar-me"** (a sessão do WordPress dura 14 dias em vez de terminar ao fechar o navegador);
   - Gmail da empresa;
   - Google Analytics, Search Console e Google Trends com a conta que tem acesso ao site;
   - redes sociais da empresa.

   O cliente digita as senhas; o Claude nunca vê.
5. **Deixar o Chrome aberto** nesse perfil nos horários da automação (pode ficar minimizado).
6. **Sessão longa do painel (padrão em toda automação).** Sem ela, o login do WordPress vence em 14 dias e a rodada para na tela de login.
   - Descubra com qual usuário a automação entra no painel: é o usuário logado no Chrome do perfil da empresa.
   - Se o site tem o plugin **LB Núcleo 0.19.0 ou mais novo**, abra no painel **Loup Brasil › Sessão longa**, marque esse usuário e deixe **60 dias** (o padrão). O ideal é um usuário só da automação, que não seja administrador; se for administrador, o cliente fica sabendo que, se o computador sair da empresa, deve trocar a senha desse usuário.
   - Depois de salvar, o cliente sai do painel e entra de novo no Chrome, **marcando "Lembrar-me"**. Só o login feito depois de salvar ganha os 60 dias.
   - Confira na própria tela da Sessão longa ("até quando o login está aberto"): tem de mostrar uma data uns 60 dias à frente. Anote a data em `conteudo/linha-editorial.md` ("Sessão longa até: AAAA-MM-DD").
   - Site sem LB Núcleo (ou com versão antiga): o login dura 14 dias. Avise o cliente que a automação vai pedir login de novo a cada 2 semanas e que a Loup pode instalar ou atualizar o LB Núcleo.
   - **10 dias antes de vencer**, a rodada avisa no relatório para entrar de novo marcando "Lembrar-me" (renova por mais 60 dias).

### Por que as contas deslogam sozinhas, e como evitar

| Causa | Como evitar |
|---|---|
| Chrome apagando os dados dos sites ao fechar | Chrome › Configurações › Privacidade e segurança › Configurações do site › Dados de sites no seu dispositivo: escolha "Permitir que os sites salvem dados" e desligue a opção de excluir os dados ao fechar todas as janelas. |
| Programa de limpeza (antivírus, otimizador) apagando cookies | Tire o Chrome da limpeza automática desse programa. |
| Janela anônima ou perfil trocado | Sempre o perfil da empresa, nunca anônima. |
| Várias contas Google na mesma janela, trocando a toda hora | Uma conta da empresa por perfil. Conta pessoal fica em outro perfil. |
| Login do site sem "Lembrar-me" | Entrar de novo marcando "Lembrar-me". |
| Senha trocada, ou "sair de todos os dispositivos" na conta Google | Entrar de novo uma vez no perfil da empresa. |
| Verificação de segurança do Google (acesso estranho) | Entrar de novo e confirmar no celular. Manter sempre o mesmo computador e perfil ajuda o Google a confiar. |
| Sessão do WordPress vencida (14 dias sem a sessão longa; 60 com ela) | Ligar a sessão longa (passo 6) e entrar de novo marcando "Lembrar-me". A rodada avisa no relatório 10 dias antes de vencer. |

Quando uma rodada encontra a tela de login, ela **não tenta entrar**. Salva o que já fez, encerra e diz no relatório qual conta precisa de login. O cliente entra uma vez e a próxima rodada segue.

## 2. Permissões: o Claude não pode parar para perguntar

Uma tarefa agendada que pede "permitir?" fica parada esperando alguém responder. Por isso:

1. **Regras da pasta.** O instalador da Loup grava `.claude/settings.json` na pasta do site, liberando só o que a automação usa: o Chrome, a leitura de páginas e a busca, os programas do vídeo (`node`, `ffmpeg`, `uv`, `npx`) e a edição de arquivos da pasta. Na primeira vez que o cliente abre a pasta, o Claude pergunta se ele confia nela: é preciso responder que sim para as regras valerem.
2. **Modo de cada tarefa agendada: "Automático".** Ao criar a tarefa (aba Code › Agendadas), escolha o modo de permissão **Automático** na barra da caixa de instruções. Nesse modo, o Claude aprova sozinho as ações normais e uma verificação de segurança barra as arriscadas. Não use o modo que libera tudo sem verificação.
3. **Testar com "Executar agora".** Depois de criar cada tarefa, clique em "Executar agora" e acompanhe. Se aparecer algum pedido de permissão, responda "sempre permitir" (fica salvo na tarefa) e rode de novo até passar sem nenhum pedido.
4. **Manter o computador acordado.** No aplicativo do Claude › Configurações, ligue "Manter o computador acordado". Desligue a suspensão automática nas configurações de energia do computador nos horários da automação.

## 3. O que a habilidade faz em vez de perguntar

- **Rodada agendada não pergunta nada.** Decide pelo padrão da linha editorial e da frente, salva em rascunho o que tiver dúvida, registra a decisão e explica no relatório.
- **Perguntas só na configuração**: as da etapa 2 (uma mensagem só) e a aprovação das frentes (etapa 4). Depois disso, o cliente só é chamado para:
  - entrar numa conta que deslogou;
  - colar ele mesmo uma chave ou senha no campo certo de um site;
  - aprovar algo que vai ao público pela primeira vez (primeira matéria publicada direto, primeira postagem numa rede nova).
- **Na dúvida, rascunho**, nunca uma pergunta no meio da rodada.
