# RO3Emu - testa o upstream e o painel web sem tocar na instalacao principal.
# Uso: powershell -ExecutionPolicy Bypass -File "D:\PROJETOS\RO3\RO3Emu-Codigo\scripts\INICIAR_RO3_TESTE_WEB.ps1"
# Opcional: -ContaGM NOME_DA_CONTA (login da conta, nao nome do personagem).
# -SomenteValidar compila e roda testes sinteticos; nao inicia jogo/servidor de TESTE nem altera o banco.
param(
    [string]$BaseDir = 'D:\PROJETOS\RO3',
    [string]$ContaGM,
    [ValidateSet('dev/ro3-stabilization', 'integration/upstream-642-20261128', 'integration/upstream-732-20261129')]
    [string]$Branch = 'integration/upstream-732-20261129',
    [switch]$SomenteValidar
)
$ErrorActionPreference = 'Stop'

$repo = Join-Path $BaseDir 'RO3Emu-Codigo'
$cliente = Join-Path $BaseDir 'ROO_PC-TESTE'
$dados = Join-Path $BaseDir 'RO3Emu-TESTE'
$managed = Join-Path $cliente 'ro3_Data\Managed'
$executable = Join-Path $repo 'src\Ro3Emu.Setup\bin\Release\net10.0\RO3Emu.exe'

function VerifyExit([string]$step) {
    if ($LASTEXITCODE -ne 0) { throw "$step falhou (exit code $LASTEXITCODE)." }
}

if (!(Test-Path -LiteralPath (Join-Path $repo '.git'))) {
    throw "Repositorio local nao encontrado: $repo. Nao criei outra pasta."
}
if (!(Test-Path -LiteralPath (Join-Path $cliente 'ro3.exe')) -or
    !(Test-Path -LiteralPath (Join-Path $managed 'Assembly-CSharp.dll'))) {
    throw "Cliente de TESTE ausente: $cliente. O cliente principal sera preservado."
}
if (!(Test-Path -LiteralPath $dados -PathType Container)) {
    throw "Dados de TESTE ausentes: $dados. Nao usarei os dados principais."
}
if ([IO.Path]::GetFullPath($cliente).TrimEnd('\') -ieq
    [IO.Path]::GetFullPath((Join-Path $BaseDir 'ROO_PC')).TrimEnd('\')) {
    throw "O cliente informado coincide com o cliente principal."
}
if ([IO.Path]::GetFullPath($dados).TrimEnd('\') -ieq
    [IO.Path]::GetFullPath((Join-Path $BaseDir 'RO3Emu')).TrimEnd('\')) {
    throw "Os dados informados coincidem com o servidor principal."
}
if (Get-Process -Name 'ro3','RO3Emu','Ro3Emu.Server' -ErrorAction SilentlyContinue) {
    throw "Feche o jogo e os servidores antes de atualizar o codigo e iniciar o teste."
}

$sdks = @(& dotnet --list-sdks)
VerifyExit 'Consulta ao SDK'
if (!($sdks | Where-Object { $_ -match '^11\.' })) {
    throw "O SDK .NET 11 e obrigatorio para compilar este upstream (global.json = 11.0.100)."
}
$dirty = @(& git -C $repo status --porcelain)
VerifyExit 'Verificacao Git'
if ($dirty.Count -gt 0) {
    throw "Ha modificacoes locais no repositorio. Nenhuma foi sobrescrita."
}

Write-Host "Atualizando a branch de testes $Branch (sem force/reset)..." -ForegroundColor Cyan
& git -C $repo fetch origin
VerifyExit 'git fetch'
& git -C $repo show-ref --verify --quiet "refs/heads/$Branch"
if ($LASTEXITCODE -eq 0) {
    & git -C $repo switch $Branch
} else {
    & git -C $repo switch --track "origin/$Branch"
}
VerifyExit 'git switch'
& git -C $repo merge --ff-only "origin/$Branch"
VerifyExit 'git merge --ff-only'
$upstream = if ($Branch -eq 'integration/upstream-732-20261129') { '6bb72e23ca47d7fa9077f060b42dca0cca5d6b52' } else { 'd3dd975413458e0758946e2dc9b0a3c960a9c2bc' }
& git -C $repo merge-base --is-ancestor $upstream HEAD
VerifyExit 'Confirmacao do upstream sincronizado'

$db = Join-Path $dados 'data\ro3emu.db'
if (!$SomenteValidar -and (Test-Path -LiteralPath $db -PathType Leaf)) {
    # Preservar o banco antes de qualquer migracao upstream.
    # Preservar o conjunto SQLite, inclusive WAL/SHM quando existirem, com o servidor parado.
    $backupDir = Join-Path $dados 'backups-before-upstream'
    $backup = Join-Path $backupDir ("before-{0}-{1}" -f ($Branch -replace '/', '-'), (Get-Date -Format 'yyyyMMdd-HHmmss'))
    New-Item -ItemType Directory -Path $backup -Force | Out-Null
    foreach ($name in @('ro3emu.db', 'ro3emu.db-wal', 'ro3emu.db-shm')) {
        $from = Join-Path (Split-Path -Parent $db) $name
        if (Test-Path -LiteralPath $from -PathType Leaf) {
            Copy-Item -LiteralPath $from -Destination (Join-Path $backup $name) -ErrorAction Stop
        }
    }
    Write-Host "Copia pre-migracao do banco de TESTE: $backup" -ForegroundColor Green
}

$env:RO3_CLIENT_DIR = $cliente
Write-Host 'Compilando servidor + painel web + cliente + exportador...' -ForegroundColor Cyan
Push-Location -LiteralPath $repo
try {
    foreach ($project in @('Ro3Emu.Server','Ro3Emu.ClientHooks','Ro3Emu.Loc','Ro3Emu.Setup')) {
        $args = @('build', (Join-Path $repo "src\$project"), '-c','Release','-v','q','--nologo')
        if ($project -in @('Ro3Emu.ClientHooks','Ro3Emu.Loc')) {
            $args += "-p:ClientManaged=$managed"
        }
        & dotnet @args
        VerifyExit "Build $project"
    }
} finally {
    Pop-Location
}
if (!(Test-Path -LiteralPath $executable -PathType Leaf)) {
    throw "Executavel do gerenciador compilado nao encontrado: $executable"
}

if ($SomenteValidar) {
    # A separate validation run: only fixture data, no real game data or launcher.
    $resultDir = Join-Path $dados ("validation-results\{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $resultDir -ErrorAction Stop | Out-Null
    $sha = (& git -C $repo rev-parse HEAD).Trim()
    VerifyExit 'Identificacao do commit'
    $hooksDll = Join-Path $repo 'src\Ro3Emu.ClientHooks\bin\Release\netstandard2.1\Ro3Emu.ClientHooks.dll'
    $receipt = [ordered]@{
        Commit = $sha
        Upstream = $upstream
        Branch = $Branch
        Compilacao = 'Concluida'
        ClientHooksSHA256 = (Get-FileHash -LiteralPath $hooksDll -Algorithm SHA256).Hash
        TestesServidor = 'Pendente'
        TestesSetup = 'Pendente'
        Inicializacao = 'Nao executada'
        BancoTeste = 'Nao migrado por este comando'
    }
    $receiptFile = Join-Path $resultDir 'validacao.json'
    $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
    $oldNoClientData = $env:RO3EMU_NO_CLIENT_DATA
    $env:RO3EMU_NO_CLIENT_DATA = '1'
    Push-Location -LiteralPath $repo
    try {
        foreach ($suite in @(
            @{ Project = 'Ro3Emu.Tests'; Key = 'TestesServidor'; Report = 'server.trx' },
            @{ Project = 'Ro3Emu.Setup.Tests'; Key = 'TestesSetup'; Report = 'setup.trx' }
        )) {
            $receipt[$suite.Key] = 'Em execucao'
            $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
            & dotnet test (Join-Path $repo ("tests\" + $suite.Project)) -c Release --nologo --filter 'Category!=Slow' --logger ("trx;LogFileName=" + $suite.Report) --results-directory $resultDir
            $testExit = $LASTEXITCODE
            $receipt[$suite.Key] = if ($testExit -eq 0) { 'Concluido sem erro' } else { "Falhou (exit code $testExit)" }
            $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
            if ($testExit -ne 0) { throw "Testes $($suite.Project) falharam. Relatorios: $resultDir" }
        }
    } finally {
        Pop-Location
        $env:RO3EMU_NO_CLIENT_DATA = $oldNoClientData
    }
    Write-Host "Validacao automatizada concluida. Relatorios: $resultDir" -ForegroundColor Green
    Write-Host "Nenhum jogo ou servidor de TESTE iniciado. Validacao in-game e instalacao de DLLs nao realizadas." -ForegroundColor Cyan
    return
}

if ([string]::IsNullOrWhiteSpace($ContaGM)) {
    $ContaGM = Read-Host 'Conta de LOGIN que tera acesso administrativo ao painel web'
}
if ([string]::IsNullOrWhiteSpace($ContaGM)) {
    throw 'Informe a conta de login GM para acessar a administracao web.'
}
$env:Ro3Emu__GmAccounts__0 = $ContaGM.Trim()

Write-Host ('Commit de teste: ' + (& git -C $repo rev-parse --short HEAD)) -ForegroundColor Green
Write-Host 'Painel web, quando o servidor iniciar: http://127.0.0.1:5391' -ForegroundColor Cyan
Write-Host 'O gerenciador exporta os icones do cliente de TESTE quando necessario.' -ForegroundColor Cyan
& $executable start --client $cliente --home $dados --http-port 5390 --micro-port 20001 --game-port 33102 --panel-port 5391
VerifyExit 'Inicio do RO3Emu TESTE'
