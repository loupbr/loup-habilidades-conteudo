# Instalador da Loup (Windows): automação de conteúdo e edição de vídeo, já ligadas ao site.
# Instala o que falta e cria a pasta LOUP\<site> (CLAUDE.md, marca, conteudo, video).
# Pode rodar de novo quantas vezes quiser: só instala o que falta, atualiza os pacotes e nunca apaga trabalho.
#
# Uso (cole no PowerShell, trocando o endereço do site; -Modulos é conteudo, video ou conteudo,video):
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.ps1))) -Site seusite.com.br -Modulos conteudo,video
#
# Não pede nem grava senha. O usuário e a senha do painel do site são digitados pelo próprio cliente,
# no navegador do Claude, na hora de publicar.

param(
  [Parameter(Mandatory = $true)][string]$Site,
  [string]$Modulos = 'conteudo',
  [string]$Loja = 'loupbr/loup-habilidades-conteudo'  # só para teste: caminho local da loja
)

$ErrorActionPreference = 'Stop'
$Marketplace = $Loja
$MarketplaceNome = 'loup-habilidades-conteudo'

function Passo($t) { Write-Host ''; Write-Host "==> $t" -ForegroundColor Cyan }
function Ok($t) { Write-Host "    OK: $t" -ForegroundColor Green }
function Parar($t) {
  Write-Host ''
  Write-Host "PAROU: $t" -ForegroundColor Red
  Write-Host 'Tire um print desta janela e abra um chamado no Portal do Cliente da Loup.' -ForegroundColor Yellow
  throw 'instalacao interrompida'
}
function AtualizarPath {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
  foreach ($p in @((Join-Path $env:USERPROFILE '.local\bin'), 'C:\Program Files\Git\cmd', 'C:\Program Files\nodejs')) {
    if ((Test-Path $p) -and ($env:Path -notlike "*$p*")) { $env:Path = "$p;$env:Path" }
  }
}
function TemWinget {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Parar 'este Windows não tem o winget (Instalador de Aplicativo). Instale pela Microsoft Store e rode este comando de novo.' }
}
function Garantir($comando, $id, $nome) {
  AtualizarPath
  if (Get-Command $comando -ErrorAction SilentlyContinue) { Ok "$nome já estava instalado"; return }
  TemWinget
  Write-Host "    Instalando $nome. Se o Windows perguntar se quer permitir, clique em Sim."
  winget install --id $id -e --source winget --accept-source-agreements --accept-package-agreements
  AtualizarPath
  if (-not (Get-Command $comando -ErrorAction SilentlyContinue)) { Parar "o $nome não ficou instalado. Feche o PowerShell, abra de novo e rode este comando outra vez." }
  Ok "$nome instalado"
}
function Plugin($marketplace, $mktNome, $plugin) {
  $ErrorActionPreference = 'Continue'
  $lista = (& claude plugin marketplace list 2>&1) -join "`n"
  if ($lista -match [regex]::Escape($mktNome)) { & claude plugin marketplace update $mktNome 2>&1 | Out-Null }
  else {
    & claude plugin marketplace add $marketplace
    if ($LASTEXITCODE -ne 0) { $ErrorActionPreference = 'Stop'; Parar "não deu para adicionar a loja $marketplace (confira a internet)." }
  }
  $inst = (& claude plugin list 2>&1) -join "`n"
  if ($inst -match [regex]::Escape("$plugin@$mktNome")) { & claude plugin update "$plugin@$mktNome" 2>&1 | Out-Null; Ok "$plugin atualizado" }
  else {
    & claude plugin install "$plugin@$mktNome"
    if ($LASTEXITCODE -ne 0) { $ErrorActionPreference = 'Stop'; Parar "não deu para instalar o pacote $plugin." }
    Ok "$plugin instalado"
  }
  $ErrorActionPreference = 'Stop'
}
function Gravar($arquivo, $texto) { [IO.File]::WriteAllText($arquivo, $texto, (New-Object Text.UTF8Encoding $false)) }

# 1. Endereço do site e módulos
$dominio = $Site.Trim().ToLower() -replace '^https?://', '' -replace '^www\.', '' -replace '/.*$', ''
if ($dominio -notmatch '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$') {
  Parar "o endereço '$Site' não parece um site (exemplo certo: seusite.com.br)."
}
$pedidos = @($Modulos.ToLower() -split '[,; ]+' | Where-Object { $_ })
foreach ($m in $pedidos) { if ($m -notin @('conteudo', 'video')) { Parar "módulo '$m' não existe (use conteudo, video ou conteudo,video)." } }
# Quem já tinha a pasta antiga (LOUP-Conteudo\<site>, versão 1.1) continua com o conteúdo.
$antiga = Join-Path (Join-Path $env:USERPROFILE 'LOUP-Conteudo') $dominio
if ((Test-Path $antiga) -and ($pedidos -notcontains 'conteudo')) { $pedidos += 'conteudo' }
Write-Host ''
Write-Host "Instalador da Loup para o site $dominio (módulos: $($pedidos -join ', '))" -ForegroundColor White

# 2. Computador
Passo 'Conferindo o computador'
if (-not [Environment]::Is64BitOperatingSystem) { Parar 'o Claude só roda em Windows 64 bits. Use outro computador ou o caminho "Pelo portal".' }
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { Parar 'o Claude ainda não roda em Windows ARM. Use outro computador ou o caminho "Pelo portal".' }
Ok 'Windows 64 bits'

# 3. Base: Git (o Claude Code usa o terminal do Git no Windows e baixa os pacotes pelo Git) e Claude Code
Passo 'Base: Git e Claude Code'
Garantir 'git' 'Git.Git' 'Git'
AtualizarPath
if (Get-Command claude -ErrorAction SilentlyContinue) { Ok ('Claude Code já estava instalado (' + ((& claude --version) -join ' ') + ')') }
else {
  Write-Host '    Instalando o Claude Code (site oficial claude.ai).'
  Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
  AtualizarPath
  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { Parar 'o Claude Code não ficou instalado. Feche o PowerShell, abra de novo e rode este comando outra vez.' }
  Ok ('Claude Code instalado (' + ((& claude --version) -join ' ') + ')')
}

# 4. Módulos
if ($pedidos -contains 'conteudo') {
  Passo 'Módulo conteúdo: habilidades da Loup'
  Plugin $Marketplace $MarketplaceNome 'conteudo-loup'
}
if ($pedidos -contains 'video') {
  Passo 'Módulo vídeo: programas grátis (FFmpeg, Node, uv) e habilidades'
  Garantir 'ffmpeg' 'Gyan.FFmpeg' 'FFmpeg'
  Garantir 'node' 'OpenJS.NodeJS.LTS' 'Node.js'
  Garantir 'uv' 'astral-sh.uv' 'uv (Python para a transcrição)'
  Plugin $Marketplace $MarketplaceNome 'video-loup'
  Write-Host '    Instalando as habilidades do HyperFrames (monta e renderiza o vídeo; grátis, Apache-2.0).'
  $ErrorActionPreference = 'Continue'
  & npx -y hyperframes@latest skills 2>&1 | Out-Null
  $codigoHf = $LASTEXITCODE
  $ErrorActionPreference = 'Stop'
  if ($codigoHf -ne 0) { Parar 'não deu para instalar as habilidades do HyperFrames (confira a internet).' }
  Ok 'HyperFrames pronto'
}

# 4a. Atualização automática: todo dia, só os pacotes da Loup (nenhum outro plugin), sem senha nem chave.
Passo 'Atualização automática dos pacotes da Loup (todo dia)'
$raizLoup = Join-Path $env:USERPROFILE 'LOUP'
$metaLoup = Join-Path $raizLoup '.loup'
New-Item -ItemType Directory -Force -Path $metaLoup | Out-Null
$atualizador = Join-Path $metaLoup 'atualizar-loup.ps1'
Gravar $atualizador @'
# Atualiza os pacotes da Loup (loja loup-habilidades-conteudo). Criado pelo instalador da Loup.
# Roda sozinho todo dia pela tarefa "Loup - atualizar habilidades". Não mexe em outro plugin.
$ErrorActionPreference = 'Continue'
$loja = 'loup-habilidades-conteudo'
$log = Join-Path $PSScriptRoot 'atualizacao.log'
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + (Join-Path $env:USERPROFILE '.local\bin')
$linhas = @("== $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { $linhas += 'Claude Code não encontrado' }
else {
  $linhas += (& claude plugin marketplace update $loja 2>&1 | Out-String).Trim()
  $instalados = (& claude plugin list 2>&1) -join "`n"
  foreach ($p in @('conteudo-loup', 'video-loup')) {
    if ($instalados -match [regex]::Escape("$p@$loja")) { $linhas += "$p`: " + ((& claude plugin update "$p@$loja" 2>&1 | Out-String).Trim()) }
  }
}
$antigo = @(); if (Test-Path $log) { $antigo = @(Get-Content $log -Encoding UTF8 | Select-Object -Last 200) }
[IO.File]::WriteAllLines($log, @($antigo + $linhas), (New-Object Text.UTF8Encoding $false))
'@
$tarefa = 'Loup - atualizar habilidades'
$agendou = $false
try {
  $acao = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ("-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$atualizador`"")
  $quando = New-ScheduledTaskTrigger -Daily -At '07:43'
  $ajustes = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 15)
  Register-ScheduledTask -TaskName $tarefa -Action $acao -Trigger $quando -Settings $ajustes -Description 'Atualiza os pacotes da Loup (conteudo-loup e video-loup). Criada pelo instalador da Loup.' -Force | Out-Null
  $agendou = $true
} catch { }
if ($agendou) { Ok "tarefa '$tarefa' agendada (todo dia às 07:43; registro em $metaLoup\atualizacao.log)" }
else { Write-Host "    AVISO: não deu para agendar a atualização diária. Os pacotes atualizam quando este instalador rodar de novo." -ForegroundColor Yellow }

# 5. Pasta do site
Passo 'Pasta do site'
$raiz = Join-Path $env:USERPROFILE 'LOUP'
$pasta = Join-Path $raiz $dominio
$meta = Join-Path $pasta '.loup'
foreach ($p in @($pasta, $meta, (Join-Path $pasta 'marca'))) { New-Item -ItemType Directory -Force -Path $p | Out-Null }
if ($pedidos -contains 'conteudo') { New-Item -ItemType Directory -Force -Path (Join-Path $pasta 'conteudo') | Out-Null }
if ($pedidos -contains 'video') { New-Item -ItemType Directory -Force -Path (Join-Path $pasta 'video') | Out-Null }

# Pasta antiga (LOUP-Conteudo\<site>, da versão 1.1): os arquivos vão para conteudo\, sem apagar nada que já exista.
if (Test-Path $antiga) {
  $destino = Join-Path $pasta 'conteudo'
  New-Item -ItemType Directory -Force -Path $destino | Out-Null
  Get-ChildItem $antiga -Force | Where-Object { $_.Name -ne 'CLAUDE.md' } | ForEach-Object {
    $alvo = Join-Path $destino $_.Name
    if (-not (Test-Path $alvo)) { Move-Item $_.FullName $alvo }
  }
  if (-not (Get-ChildItem $antiga -Force | Where-Object { $_.Name -ne 'CLAUDE.md' })) { Remove-Item -Recurse -Force $antiga }
  Ok "arquivos da pasta antiga trazidos para $destino"
}

# Módulos desta pasta (soma do que já havia com o que foi pedido agora)
$arqMod = Join-Path $meta 'modulos.txt'
$todos = @()
if (Test-Path $arqMod) { $todos = @(Get-Content $arqMod | Where-Object { $_ }) }
$todos = @($todos + $pedidos | Sort-Object -Unique)
Gravar $arqMod (($todos -join "`n") + "`n")
$hoje = Get-Date -Format 'yyyy-MM-dd'

$secConteudo = if ($todos -contains 'conteudo') { @"

## Conteúdo (pacote ``conteudo-loup``)

- Use a habilidade ``automacao-conteudo``. Ela chama as outras na ordem certa; a configuração (tipo de site, editorias, mapa da região, frentes e agendamentos) é da habilidade ``configurar-editorias``.
- Arquivos em ``conteudo/``: ``linha-editorial.md``, ``mapa-da-regiao.md``, ``frentes.md``, ``frentes/``, ``radar/``, ``publicadas.md``, ``fontes-reprovadas.md`` e ``imagens-aprovadas.md``.
- Comandos: ``começar``, ``mapa da região``, ``propor frentes``, ``montar frentes``, ``testar frente <nome>``, ``agendar frentes``, ``revisar frentes``, ``validar matérias``, ``agendar validação``.
- Primeira conversa: siga a etapa 1 de ``configurar-editorias``. Não pergunte o endereço: é o de cima.
"@ } else { '' }
$secVideo = if ($todos -contains 'video') { @"


## Vídeo (pacote ``video-loup``, com o HyperFrames)

- Use a habilidade ``video-do-cliente``. Cada vídeo ganha a sua pasta em ``video/<aaaa-mm-dd-assunto>/``, com ``00-roteiro``, ``01-bruto``, ``02-projeto``, ``03-render`` e ``04-final``.
- O que o cliente gravou (áudio ou vídeo) vai para ``01-bruto`` e nunca é alterado.
- Cores, fontes e logos saem de ``marca/marca.json`` (a habilidade ``marca-do-cliente`` monta esse arquivo a partir do que estiver em ``marca/``). Logo nunca é redesenhado nem gerado por IA.
"@ } else { '' }

$texto = @"
# $dominio (pasta da Loup)

Esta pasta é do site **https://$dominio**. Ela foi criada pelo instalador da Loup.

- Site: https://$dominio
- Painel: https://$dominio/wp-admin
- Módulos instalados: $($todos -join ', ')
- Atualizada pelo instalador em: $hoje

## Como esta pasta é organizada

- ``marca/``: identidade visual do site (baixe o pacote em Identidade visual, no Portal do Cliente da Loup, e coloque os arquivos aqui).$(if ($todos -contains 'conteudo') { "`n- ``conteudo/``: automação de conteúdo do site." })$(if ($todos -contains 'video') { "`n- ``video/``: um vídeo por pasta, com a data e o assunto no nome." })
- ``NOTAS.md``: anotações suas. Este ``CLAUDE.md`` é refeito pelo instalador, então não escreva nele.

## Regras que valem em tudo

- Navegador: o Chrome do cliente, no perfil da empresa (extensão Claude in Chrome). Lá estão logados o painel do site, o Gmail, o Google Analytics e o Trends. Preparo: comando ``preparar o computador``.
- Senha: o próprio cliente digita usuário e senha no Chrome, marcando "Lembrar-me". Nunca peça, nunca aceite e nunca grave senha, token ou chave nesta pasta nem na conversa.
- Nada sai para o público sem o ok do cliente: matéria em rascunho e vídeo entregue em ``04-final`` para ele conferir.
- Rodada agendada não pergunta nada: na dúvida, salva em rascunho, registra a decisão e explica no relatório. Perguntas só na configuração.
- Conta deslogada ou Chrome fechado: não tente entrar; encerre e diga no relatório o que o cliente precisa fazer.
$secConteudo$secVideo

## Ajuda

Travou? Abra um chamado no Portal do Cliente da Loup, com print da tela.
"@
Gravar (Join-Path $pasta 'CLAUDE.md') $texto
if (-not (Test-Path (Join-Path $pasta 'NOTAS.md'))) { Gravar (Join-Path $pasta 'NOTAS.md') "# Notas`n`nEscreva aqui o que o Claude deve lembrar sobre este site.`n" }
# Permissões da pasta: só o que a automação usa, para as tarefas agendadas não pararem pedindo "permitir".
# Nunca sobrescreve um arquivo que já existe (pode ter regras do cliente).
$cfgDir = Join-Path $pasta '.claude'
$cfg = Join-Path $cfgDir 'settings.json'
if (-not (Test-Path $cfg)) {
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
    Gravar $cfg @'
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
'@
    Ok 'permissões da pasta gravadas (.claude\settings.json)'
} else { Ok '.claude\settings.json já existia: mantido como está' }
Ok "pasta pronta: $pasta"

Write-Host ''
Write-Host 'PRONTO. Agora:' -ForegroundColor Green
Write-Host '  1. Abra o aplicativo do Claude e clique em Code (no alto).'
Write-Host "  2. Escolha a pasta: $pasta"
Write-Host '     Se o Claude perguntar se você confia nesta pasta, responda que sim.'
if ($todos -contains 'conteudo') { Write-Host '  3. Para o conteúdo, escreva: começar (e, antes de agendar, preparar o computador)' }
if ($todos -contains 'video') { Write-Host "  $(if ($todos -contains 'conteudo') { 4 } else { 3 }). Para um vídeo, escreva: novo vídeo (e mande o áudio ou o vídeo gravado)" }
Write-Host ''
try { Start-Process explorer.exe $pasta } catch { }
