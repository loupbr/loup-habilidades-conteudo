#!/usr/bin/env bash
# Instalador da automação de conteúdo da Loup (Mac).
# Instala o que falta (ferramentas da Apple com o Git, Claude Code), o pacote de habilidades conteudo-loup
# e cria a pasta de trabalho já ligada ao site. Pode rodar de novo: só instala o que falta e atualiza o pacote.
#
# Uso (cole no Terminal, trocando o endereço do site):
#   curl -fsSL https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.sh | bash -s -- seusite.com.br
#
# Não pede nem grava senha. O usuário e a senha do painel do site são digitados pelo próprio cliente,
# no navegador do Claude, na hora de publicar.

set -u
MARKETPLACE="loupbr/loup-habilidades-conteudo"
MARKETPLACE_NOME="loup-habilidades-conteudo"
PLUGIN="conteudo-loup"

passo() { printf '\n\033[36m==> %s\033[0m\n' "$1"; }
ok() { printf '    \033[32mOK: %s\033[0m\n' "$1"; }
parar() {
  printf '\n\033[31mPAROU: %s\033[0m\n' "$1"
  printf '\033[33mTire um print desta janela e abra um chamado no Portal do Cliente da Loup.\033[0m\n'
  exit 1
}

# 1. Endereço do site (só letras, números, ponto e hífen)
SITE="${1:-}"
[ -n "$SITE" ] || parar "faltou o endereço do site no fim do comando (exemplo: ... | bash -s -- seusite.com.br)."
DOMINIO=$(printf '%s' "$SITE" | tr '[:upper:]' '[:lower:]' | sed -E 's#^[[:space:]]+##; s#[[:space:]]+$##; s#^https?://##; s#^www\.##; s#/.*$##')
printf '%s' "$DOMINIO" | grep -Eq '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$' \
  || parar "o endereço '$SITE' não parece um site (exemplo certo: seusite.com.br)."
printf '\nAutomação de conteúdo da Loup para o site %s\n' "$DOMINIO"

# 2. Computador
passo "Conferindo o computador"
[ "$(uname -s)" = "Darwin" ] || parar "este instalador é para Mac. No Windows, use o comando do PowerShell."
ok "macOS $(sw_vers -productVersion 2>/dev/null)"

# 3. Git (vem nas ferramentas de linha de comando da Apple)
passo "Git"
if xcode-select -p >/dev/null 2>&1 && git --version >/dev/null 2>&1; then
  ok "já estava instalado"
else
  xcode-select --install >/dev/null 2>&1 || true
  parar "o Mac vai abrir uma janela para instalar as ferramentas de linha de comando. Clique em Instalar, espere terminar e rode este comando de novo."
fi

# 4. Claude Code
passo "Claude Code"
export PATH="$HOME/.local/bin:$PATH"
if command -v claude >/dev/null 2>&1; then
  ok "já estava instalado ($(claude --version 2>/dev/null))"
else
  echo "    Instalando o Claude Code (site oficial claude.ai)."
  curl -fsSL https://claude.ai/install.sh | bash || parar "não deu para instalar o Claude Code (confira a internet)."
  command -v claude >/dev/null 2>&1 || parar "o Claude Code não ficou instalado. Feche o Terminal, abra de novo e rode este comando outra vez."
  ok "instalado ($(claude --version 2>/dev/null))"
fi

# 5. Habilidades da Loup
passo "Habilidades da Loup"
if claude plugin marketplace list 2>/dev/null | grep -q "$MARKETPLACE_NOME"; then
  claude plugin marketplace update "$MARKETPLACE_NOME" >/dev/null 2>&1 || true
else
  claude plugin marketplace add "$MARKETPLACE" || parar "não deu para adicionar a loja de habilidades da Loup (confira a internet)."
fi
if claude plugin list 2>/dev/null | grep -q "$PLUGIN@$MARKETPLACE_NOME"; then
  claude plugin update "$PLUGIN@$MARKETPLACE_NOME" >/dev/null 2>&1 || true
  ok "pacote já estava instalado e foi atualizado"
else
  claude plugin install "$PLUGIN@$MARKETPLACE_NOME" || parar "não deu para instalar o pacote de habilidades."
  ok "pacote instalado"
fi

# 6. Pasta de trabalho ligada ao site
passo "Pasta de trabalho do site"
PASTA="$HOME/LOUP-Conteudo/$DOMINIO"
mkdir -p "$PASTA"
if [ -f "$PASTA/CLAUDE.md" ]; then
  ok "a pasta já existia; nada foi apagado ($PASTA)"
else
  HOJE=$(date +%Y-%m-%d)
  cat > "$PASTA/CLAUDE.md" <<EOF
# Automação de conteúdo: $DOMINIO

Esta pasta é a automação de conteúdo do site **https://$DOMINIO**, com as habilidades da Loup (pacote \`conteudo-loup\`).

- Site: https://$DOMINIO
- Painel: https://$DOMINIO/wp-admin
- Pasta ligada ao site em: $HOJE

## Como trabalhar aqui

- Use sempre a habilidade \`automacao-conteudo\`. Ela chama as outras na ordem certa.
- Primeira conversa (o cliente escreve "começar"): siga a seção 1 da habilidade, montando a linha editorial deste site. Não pergunte o endereço: é o de cima.
- Os arquivos da automação ficam nesta pasta: \`linha-editorial.md\`, \`publicadas.md\`, \`fontes-reprovadas.md\` e \`imagens-aprovadas.md\`.
- Senha: o próprio cliente digita usuário e senha do painel no navegador do Claude. Nunca peça, nunca aceite e nunca grave senha nesta pasta nem na conversa.
- Este arquivo vale só para o site $DOMINIO. Outro site tem a sua própria pasta.

## Ajuda

Travou? Abra um chamado no Portal do Cliente da Loup, com print da tela.
EOF
  ok "pasta criada: $PASTA"
fi

printf '\n\033[32mPRONTO. Agora:\033[0m\n'
echo "  1. Abra o aplicativo do Claude e clique em Code (no alto)."
echo "  2. Escolha a pasta: $PASTA"
echo "  3. Escreva: começar"
echo
open "$PASTA" >/dev/null 2>&1 || true
