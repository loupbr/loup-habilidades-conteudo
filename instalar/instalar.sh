#!/usr/bin/env bash
# Instalador da Loup (Mac): automação de conteúdo e edição de vídeo, já ligadas ao site.
# Instala o que falta e cria a pasta ~/LOUP/<site> (CLAUDE.md, marca, conteudo, video).
# Pode rodar de novo: só instala o que falta, atualiza os pacotes e nunca apaga trabalho.
#
# Uso (cole no Terminal, trocando o endereço do site; o segundo item é conteudo, video ou conteudo,video):
#   curl -fsSL https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.sh | bash -s -- seusite.com.br conteudo,video
#
# Não pede nem grava senha. O usuário e a senha do painel do site são digitados pelo próprio cliente,
# no navegador do Claude, na hora de publicar.

set -u
MARKETPLACE="${LOUP_LOJA:-loupbr/loup-habilidades-conteudo}"  # LOUP_LOJA: só para teste
MARKETPLACE_NOME="loup-habilidades-conteudo"

passo() { printf '\n\033[36m==> %s\033[0m\n' "$1"; }
ok() { printf '    \033[32mOK: %s\033[0m\n' "$1"; }
parar() {
  printf '\n\033[31mPAROU: %s\033[0m\n' "$1"
  printf '\033[33mTire um print desta janela e abra um chamado no Portal do Cliente da Loup.\033[0m\n'
  exit 1
}
plugin() { # plugin <loja> <nome-da-loja> <pacote>
  if claude plugin marketplace list 2>/dev/null | grep -q "$2"; then
    claude plugin marketplace update "$2" >/dev/null 2>&1 || true
  else
    claude plugin marketplace add "$1" || parar "não deu para adicionar a loja $1 (confira a internet)."
  fi
  if claude plugin list 2>/dev/null | grep -q "$3@$2"; then
    claude plugin update "$3@$2" >/dev/null 2>&1 || true; ok "$3 atualizado"
  else
    claude plugin install "$3@$2" || parar "não deu para instalar o pacote $3."; ok "$3 instalado"
  fi
}
garantir_brew() { # garantir_brew <comando> <fórmula> <nome>
  if command -v "$1" >/dev/null 2>&1; then ok "$3 já estava instalado"; return; fi
  command -v brew >/dev/null 2>&1 || parar "falta o Homebrew, que instala os programas de vídeo. Cole no Terminal: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\" , siga o que ele pedir e rode este comando de novo."
  echo "    Instalando $3."
  brew install "$2" || parar "não deu para instalar o $3."
  ok "$3 instalado"
}

# 1. Endereço do site e módulos
SITE="${1:-}"
MODULOS="${2:-conteudo}"
[ -n "$SITE" ] || parar "faltou o endereço do site no fim do comando (exemplo: ... | bash -s -- seusite.com.br conteudo)."
DOMINIO=$(printf '%s' "$SITE" | tr '[:upper:]' '[:lower:]' | sed -E 's#^[[:space:]]+##; s#[[:space:]]+$##; s#^https?://##; s#^www\.##; s#/.*$##')
printf '%s' "$DOMINIO" | grep -Eq '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$' \
  || parar "o endereço '$SITE' não parece um site (exemplo certo: seusite.com.br)."
PEDIDOS=$(printf '%s' "$MODULOS" | tr '[:upper:]' '[:lower:]' | tr ',; ' '\n\n\n' | grep -v '^$' | sort -u)
for m in $PEDIDOS; do case "$m" in conteudo|video) ;; *) parar "módulo '$m' não existe (use conteudo, video ou conteudo,video)." ;; esac; done
ANTIGA="$HOME/LOUP-Conteudo/$DOMINIO"  # pasta da versão 1.1: quem tinha continua com o conteúdo
[ -d "$ANTIGA" ] && PEDIDOS=$(printf "%s\nconteudo\n" "$PEDIDOS" | grep -v "^$" | sort -u)
tem() { printf '%s\n' "$PEDIDOS" | grep -qx "$1"; }
printf '\nInstalador da Loup para o site %s (módulos: %s)\n' "$DOMINIO" "$(printf '%s' "$PEDIDOS" | paste -sd, - | sed 's/,/, /g')"

# 2. Computador
passo "Conferindo o computador"
[ "$(uname -s)" = "Darwin" ] || parar "este instalador é para Mac. No Windows, use o comando do PowerShell."
ok "macOS $(sw_vers -productVersion 2>/dev/null)"

# 3. Base: Git (ferramentas da Apple) e Claude Code
passo "Base: Git e Claude Code"
for b in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do [ -d "$b" ] && PATH="$b:$PATH"; done
export PATH
if xcode-select -p >/dev/null 2>&1 && git --version >/dev/null 2>&1; then
  ok "Git já estava instalado"
else
  xcode-select --install >/dev/null 2>&1 || true
  parar "o Mac vai abrir uma janela para instalar as ferramentas de linha de comando. Clique em Instalar, espere terminar e rode este comando de novo."
fi
if command -v claude >/dev/null 2>&1; then
  ok "Claude Code já estava instalado ($(claude --version 2>/dev/null))"
else
  echo "    Instalando o Claude Code (site oficial claude.ai)."
  curl -fsSL https://claude.ai/install.sh | bash || parar "não deu para instalar o Claude Code (confira a internet)."
  command -v claude >/dev/null 2>&1 || parar "o Claude Code não ficou instalado. Feche o Terminal, abra de novo e rode este comando outra vez."
  ok "Claude Code instalado ($(claude --version 2>/dev/null))"
fi

# 4. Módulos
if tem conteudo; then
  passo "Módulo conteúdo: habilidades da Loup"
  plugin "$MARKETPLACE" "$MARKETPLACE_NOME" conteudo-loup
fi
if tem video; then
  passo "Módulo vídeo: programas grátis (FFmpeg, Node, uv) e habilidades"
  garantir_brew ffmpeg ffmpeg FFmpeg
  garantir_brew node node Node.js
  garantir_brew uv uv "uv (Python para a transcrição)"
  plugin "$MARKETPLACE" "$MARKETPLACE_NOME" video-loup
  echo "    Instalando as habilidades do HyperFrames (monta e renderiza o vídeo; grátis, Apache-2.0)."
  npx -y hyperframes@latest skills >/dev/null 2>&1 < /dev/null || parar "não deu para instalar as habilidades do HyperFrames (confira a internet)."
  ok "HyperFrames pronto"
fi

# 4a. Atualização automática: todo dia, só os pacotes da Loup (nenhum outro plugin), sem senha nem chave.
passo "Atualização automática dos pacotes da Loup (todo dia)"
META_LOUP="$HOME/LOUP/.loup"
mkdir -p "$META_LOUP" "$HOME/Library/LaunchAgents"
ATUALIZADOR="$META_LOUP/atualizar-loup.sh"
cat > "$ATUALIZADOR" <<'ATUALIZAR'
#!/usr/bin/env bash
# Atualiza os pacotes da Loup (loja loup-habilidades-conteudo). Criado pelo instalador da Loup.
# Roda sozinho todo dia pelo agendador do Mac (br.com.loupbr.atualizar). Não mexe em outro plugin.
LOJA="loup-habilidades-conteudo"
LOG="$HOME/LOUP/.loup/atualizacao.log"
PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"; export PATH
{
  echo "== $(date '+%Y-%m-%d %H:%M')"
  if ! command -v claude >/dev/null 2>&1; then echo "Claude Code não encontrado"; else
    claude plugin marketplace update "$LOJA" 2>&1
    INST=$(claude plugin list 2>/dev/null)
    for p in conteudo-loup video-loup; do
      if printf '%s' "$INST" | grep -q "$p@$LOJA"; then echo "$p: $(claude plugin update "$p@$LOJA" 2>&1)"; fi
    done
  fi
} >> "$LOG" 2>&1
tail -n 200 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
ATUALIZAR
chmod +x "$ATUALIZADOR"
PLIST="$HOME/Library/LaunchAgents/br.com.loupbr.atualizar.plist"
cat > "$PLIST" <<PLISTXML
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>br.com.loupbr.atualizar</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$ATUALIZADOR</string></array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>7</integer><key>Minute</key><integer>43</integer></dict>
  <key>RunAtLoad</key><false/>
</dict>
</plist>
PLISTXML
launchctl unload "$PLIST" >/dev/null 2>&1 || true
if launchctl load "$PLIST" >/dev/null 2>&1; then ok "atualização diária agendada (todo dia às 07:43; registro em $META_LOUP/atualizacao.log)"
else printf '    \033[33mAVISO: não deu para agendar a atualização diária. Os pacotes atualizam quando este instalador rodar de novo.\033[0m\n'; fi

# 5. Pasta do site
passo "Pasta do site"
PASTA="$HOME/LOUP/$DOMINIO"
mkdir -p "$PASTA/.loup" "$PASTA/marca"
tem conteudo && mkdir -p "$PASTA/conteudo"
tem video && mkdir -p "$PASTA/video"

# Pasta antiga (LOUP-Conteudo/<site>, da versão 1.1): os arquivos vão para conteudo/, sem apagar nada que já exista.
if [ -d "$ANTIGA" ]; then
  mkdir -p "$PASTA/conteudo"
  for f in "$ANTIGA"/* "$ANTIGA"/.[!.]*; do
    [ -e "$f" ] || continue
    n=$(basename "$f"); [ "$n" = "CLAUDE.md" ] && continue
    [ -e "$PASTA/conteudo/$n" ] || mv "$f" "$PASTA/conteudo/$n"
  done
  [ -z "$(ls -A "$ANTIGA" | grep -vx CLAUDE.md)" ] && rm -rf "$ANTIGA"
  ok "arquivos da pasta antiga trazidos para $PASTA/conteudo"
fi

ARQ_MOD="$PASTA/.loup/modulos.txt"
TODOS=$( { [ -f "$ARQ_MOD" ] && cat "$ARQ_MOD"; printf '%s\n' "$PEDIDOS"; } | grep -v '^$' | sort -u)
printf '%s\n' "$TODOS" > "$ARQ_MOD"
tem_t() { printf '%s\n' "$TODOS" | grep -qx "$1"; }
HOJE=$(date +%Y-%m-%d)
LISTA=$(printf '%s' "$TODOS" | paste -sd, - | sed 's/,/, /g')

{
  cat <<EOF
# $DOMINIO (pasta da Loup)

Esta pasta é do site **https://$DOMINIO**. Ela foi criada pelo instalador da Loup.

- Site: https://$DOMINIO
- Painel: https://$DOMINIO/wp-admin
- Módulos instalados: $LISTA
- Atualizada pelo instalador em: $HOJE

## Como esta pasta é organizada

- \`marca/\`: identidade visual do site (baixe o pacote em Identidade visual, no Portal do Cliente da Loup, e coloque os arquivos aqui).
EOF
  tem_t conteudo && echo '- `conteudo/`: automação de conteúdo do site.'
  tem_t video && echo '- `video/`: um vídeo por pasta, com a data e o assunto no nome.'
  cat <<'EOF'
- `NOTAS.md`: anotações suas. Este `CLAUDE.md` é refeito pelo instalador, então não escreva nele.

## Regras que valem em tudo

- Navegador: o Chrome do cliente, no perfil da empresa (extensão Claude in Chrome). Lá estão logados o painel do site, o Gmail, o Google Analytics e o Trends. Preparo: comando `preparar o computador`.
- Senha: o próprio cliente digita usuário e senha no Chrome, marcando "Lembrar-me". Nunca peça, nunca aceite e nunca grave senha, token ou chave nesta pasta nem na conversa.
- Nada sai para o público sem o ok do cliente: matéria em rascunho e vídeo entregue em `04-final` para ele conferir.
- Rodada agendada não pergunta nada: na dúvida, salva em rascunho, registra a decisão e explica no relatório. Perguntas só na configuração.
- Conta deslogada ou Chrome fechado: não tente entrar; encerre e diga no relatório o que o cliente precisa fazer.
EOF
  tem_t conteudo && cat <<'EOF'

## Conteúdo (pacote `conteudo-loup`)

- Use a habilidade `automacao-conteudo`. Ela chama as outras na ordem certa; a configuração (tipo de site, editorias, mapa da região, frentes e agendamentos) é da habilidade `configurar-editorias`.
- Arquivos em `conteudo/`: `linha-editorial.md`, `mapa-da-regiao.md`, `frentes.md`, `frentes/`, `radar/`, `publicadas.md`, `fontes-reprovadas.md` e `imagens-aprovadas.md`.
- Comandos: `começar`, `mapa da região`, `propor frentes`, `montar frentes`, `testar frente <nome>`, `agendar frentes`, `revisar frentes`, `validar matérias`, `agendar validação`.
- Primeira conversa: siga a etapa 1 de `configurar-editorias`. Não pergunte o endereço: é o de cima.
EOF
  tem_t video && cat <<'EOF'

## Vídeo (pacote `video-loup`, com o HyperFrames)

- Use a habilidade `video-do-cliente`. Cada vídeo ganha a sua pasta em `video/<aaaa-mm-dd-assunto>/`, com `00-roteiro`, `01-bruto`, `02-projeto`, `03-render` e `04-final`.
- O que o cliente gravou (áudio ou vídeo) vai para `01-bruto` e nunca é alterado.
- Cores, fontes e logos saem de `marca/marca.json` (a habilidade `marca-do-cliente` monta esse arquivo a partir do que estiver em `marca/`). Logo nunca é redesenhado nem gerado por IA.
EOF
  cat <<'EOF'

## Ajuda

Travou? Abra um chamado no Portal do Cliente da Loup, com print da tela.
EOF
} > "$PASTA/CLAUDE.md"
[ -f "$PASTA/NOTAS.md" ] || printf '# Notas\n\nEscreva aqui o que o Claude deve lembrar sobre este site.\n' > "$PASTA/NOTAS.md"
# Permissões da pasta: só o que a automação usa, para as tarefas agendadas não pararem pedindo "permitir".
# Nunca sobrescreve um arquivo que já existe (pode ter regras do cliente).
if [ ! -f "$PASTA/.claude/settings.json" ]; then
  mkdir -p "$PASTA/.claude"
  cat > "$PASTA/.claude/settings.json" <<'EOF'
{
  "permissions": {
    "allow": [
      "mcp__claude-in-chrome__*",
      "WebFetch",
      "WebSearch",
      "Edit(*)",
      "Bash(node *)",
      "Bash(npx *)",
      "Bash(ffmpeg *)",
      "Bash(ffprobe *)",
      "Bash(uv *)"
    ]
  }
}
EOF
  ok "permissões da pasta gravadas (.claude/settings.json)"
else
  ok ".claude/settings.json já existia: mantido como está"
fi
ok "pasta pronta: $PASTA"

printf '\n\033[32mPRONTO. Agora:\033[0m\n'
echo "  1. Abra o aplicativo do Claude e clique em Code (no alto)."
echo "  2. Escolha a pasta: $PASTA"
echo "     Se o Claude perguntar se você confia nesta pasta, responda que sim."
tem_t conteudo && echo "  3. Para o conteúdo, escreva: começar (e, antes de agendar, preparar o computador)"
tem_t video && echo "  $(tem_t conteudo && echo 4 || echo 3). Para um vídeo, escreva: novo vídeo (e mande o áudio ou o vídeo gravado)"
echo
open "$PASTA" >/dev/null 2>&1 || true
