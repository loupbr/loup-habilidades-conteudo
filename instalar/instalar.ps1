# Instalador da automação de conteúdo da Loup (Windows).
# Instala o que falta (Git, Claude Code), o pacote de habilidades conteudo-loup e cria a pasta de trabalho
# já ligada ao site. Pode rodar de novo quantas vezes quiser: só instala o que falta e atualiza o pacote.
#
# Uso (cole no PowerShell, trocando o endereço do site):
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/loupbr/loup-habilidades-conteudo/main/instalar/instalar.ps1))) -Site seusite.com.br
#
# Não pede nem grava senha. O usuário e a senha do painel do site são digitados pelo próprio cliente,
# no navegador do Claude, na hora de publicar.

param(
  [Parameter(Mandatory = $true)][string]$Site
)

$ErrorActionPreference = 'Stop'
$Marketplace = 'loupbr/loup-habilidades-conteudo'
$MarketplaceNome = 'loup-habilidades-conteudo'
$Plugin = 'conteudo-loup'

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
  $local = Join-Path $env:USERPROFILE '.local\bin'
  if ((Test-Path $local) -and ($env:Path -notlike "*$local*")) { $env:Path = "$local;$env:Path" }
}

# 1. Endereço do site (só letras, números, ponto e hífen)
$dominio = $Site.Trim().ToLower() -replace '^https?://', '' -replace '^www\.', '' -replace '/.*$', ''
if ($dominio -notmatch '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$') {
  Parar "o endereço '$Site' não parece um site (exemplo certo: seusite.com.br)."
}
Write-Host ''
Write-Host "Automação de conteúdo da Loup para o site $dominio" -ForegroundColor White

# 2. Computador
Passo 'Conferindo o computador'
if (-not [Environment]::Is64BitOperatingSystem) { Parar 'o Claude só roda em Windows 64 bits. Use outro computador ou o caminho "Pelo portal".' }
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { Parar 'o Claude ainda não roda em Windows ARM. Use outro computador ou o caminho "Pelo portal".' }
Ok 'Windows 64 bits'

# 3. Git (o Claude Code precisa dele no Windows)
Passo 'Git'
AtualizarPath
if (Get-Command git -ErrorAction SilentlyContinue) {
  Ok 'já estava instalado'
} else {
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Parar 'falta o Git e este Windows não tem o winget. Baixe o Git em https://git-scm.com/download/win, instale e rode este comando de novo.'
  }
  Write-Host '    Instalando o Git. Se o Windows perguntar se quer permitir, clique em Sim.'
  winget install --id Git.Git -e --source winget --accept-source-agreements --accept-package-agreements
  AtualizarPath
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $gitPadrao = 'C:\Program Files\Git\cmd'
    if (Test-Path (Join-Path $gitPadrao 'git.exe')) { $env:Path = "$gitPadrao;$env:Path" }
  }
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Parar 'o Git não ficou instalado. Feche o PowerShell, abra de novo e rode este comando outra vez.' }
  Ok 'instalado'
}

# 4. Claude Code
Passo 'Claude Code'
AtualizarPath
if (Get-Command claude -ErrorAction SilentlyContinue) {
  Ok ('já estava instalado (' + ((& claude --version) -join ' ') + ')')
} else {
  Write-Host '    Instalando o Claude Code (site oficial claude.ai).'
  Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression
  AtualizarPath
  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { Parar 'o Claude Code não ficou instalado. Feche o PowerShell, abra de novo e rode este comando outra vez.' }
  Ok ('instalado (' + ((& claude --version) -join ' ') + ')')
}

# 5. Habilidades da Loup
Passo 'Habilidades da Loup'
$ErrorActionPreference = 'Continue'
$lista = (& claude plugin marketplace list 2>&1) -join "`n"
if ($lista -match [regex]::Escape($MarketplaceNome)) {
  & claude plugin marketplace update $MarketplaceNome 2>&1 | Out-Null
} else {
  & claude plugin marketplace add $Marketplace
  if ($LASTEXITCODE -ne 0) { $ErrorActionPreference = 'Stop'; Parar 'não deu para adicionar a loja de habilidades da Loup (confira a internet).' }
}
$instalados = (& claude plugin list 2>&1) -join "`n"
if ($instalados -match [regex]::Escape("$Plugin@$MarketplaceNome")) {
  & claude plugin update "$Plugin@$MarketplaceNome" 2>&1 | Out-Null
  Ok 'pacote já estava instalado e foi atualizado'
} else {
  & claude plugin install "$Plugin@$MarketplaceNome"
  if ($LASTEXITCODE -ne 0) { $ErrorActionPreference = 'Stop'; Parar 'não deu para instalar o pacote de habilidades.' }
  Ok 'pacote instalado'
}
$ErrorActionPreference = 'Stop'

# 6. Pasta de trabalho ligada ao site
Passo 'Pasta de trabalho do site'
$pasta = Join-Path (Join-Path $env:USERPROFILE 'LOUP-Conteudo') $dominio
New-Item -ItemType Directory -Force -Path $pasta | Out-Null
$claudeMd = Join-Path $pasta 'CLAUDE.md'
if (Test-Path $claudeMd) {
  Ok "a pasta já existia; nada foi apagado ($pasta)"
} else {
  $hoje = Get-Date -Format 'yyyy-MM-dd'
  $texto = @"
# Automação de conteúdo: $dominio

Esta pasta é a automação de conteúdo do site **https://$dominio**, com as habilidades da Loup (pacote ``conteudo-loup``).

- Site: https://$dominio
- Painel: https://$dominio/wp-admin
- Pasta ligada ao site em: $hoje

## Como trabalhar aqui

- Use sempre a habilidade ``automacao-conteudo``. Ela chama as outras na ordem certa.
- Primeira conversa (o cliente escreve "começar"): siga a seção 1 da habilidade, montando a linha editorial deste site. Não pergunte o endereço: é o de cima.
- Os arquivos da automação ficam nesta pasta: ``linha-editorial.md``, ``publicadas.md``, ``fontes-reprovadas.md`` e ``imagens-aprovadas.md``.
- Senha: o próprio cliente digita usuário e senha do painel no navegador do Claude. Nunca peça, nunca aceite e nunca grave senha nesta pasta nem na conversa.
- Este arquivo vale só para o site $dominio. Outro site tem a sua própria pasta.

## Ajuda

Travou? Abra um chamado no Portal do Cliente da Loup, com print da tela.
"@
  [IO.File]::WriteAllText($claudeMd, $texto, (New-Object Text.UTF8Encoding $false))
  Ok "pasta criada: $pasta"
}

Write-Host ''
Write-Host 'PRONTO. Agora:' -ForegroundColor Green
Write-Host '  1. Abra o aplicativo do Claude e clique em Code (no alto).'
Write-Host "  2. Escolha a pasta: $pasta"
Write-Host '  3. Escreva: começar'
Write-Host ''
try { Start-Process explorer.exe $pasta } catch { }
