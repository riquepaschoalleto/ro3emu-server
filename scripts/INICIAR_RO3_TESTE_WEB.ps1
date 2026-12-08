# RO3Emu - testa o upstream e o painel web sem tocar na instalacao principal.
# Uso: powershell -ExecutionPolicy Bypass -File "D:\PROJETOS\RO3\RO3Emu-Codigo\scripts\INICIAR_RO3_TESTE_WEB.ps1"
# Opcional: -ContaGM NOME_DA_CONTA (login da conta, nao nome do personagem).
# -SomenteValidar compila e roda testes sinteticos; nao inicia jogo/servidor de TESTE nem altera o banco.
# -Suite Servidor ou Setup seleciona apenas uma suite, sem compilar os quatro projetos do iniciador.
# -FiltroTeste permite uma selecao especifica dentro de uma unica suite.
param(
    [string]$BaseDir = 'D:\PROJETOS\RO3',
    [string]$ContaGM,
    [ValidateSet('dev/ro3-stabilization', 'integration/upstream-642-20261128', 'integration/upstream-732-20261129')]
    [string]$Branch = 'integration/upstream-732-20261129',
    [switch]$SomenteValidar,
    [ValidateSet('Todas', 'Servidor', 'Setup')]
    [string]$Suite = 'Todas',
    [string]$FiltroTeste
)
$ErrorActionPreference = 'Stop'

if (!$SomenteValidar -and ($Suite -ne 'Todas' -or ![string]::IsNullOrWhiteSpace($FiltroTeste))) {
    throw 'Suite e FiltroTeste exigem -SomenteValidar.'
}
if ($Suite -eq 'Todas' -and ![string]::IsNullOrWhiteSpace($FiltroTeste)) {
    throw 'FiltroTeste exige uma suite especifica: Servidor ou Setup.'
}
$validacaoDirecionada = $SomenteValidar -and $Suite -ne 'Todas'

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
if (!$validacaoDirecionada) {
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
} else {
    Write-Host "Validacao direcionada: somente $Suite e suas dependencias serao compiladas pelo dotnet test." -ForegroundColor Cyan
}

if ($SomenteValidar) {
    # A separate validation run: only fixture data, no real game data or launcher.
    $resultDir = Join-Path $dados ("validation-results\{0}-{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $resultDir -ErrorAction Stop | Out-Null
    $sha = (& git -C $repo rev-parse HEAD).Trim()
    VerifyExit 'Identificacao do commit'
    $hooksDll = Join-Path $repo 'src\Ro3Emu.ClientHooks\bin\Release\netstandard2.1\Ro3Emu.ClientHooks.dll'
    $filter = 'Category!=Slow'
    if (![string]::IsNullOrWhiteSpace($FiltroTeste)) { $filter = "($filter)&($FiltroTeste)" }
    $receipt = [ordered]@{
        Commit = $sha
        Upstream = $upstream
        Branch = $Branch
        Compilacao = $(if ($validacaoDirecionada) { 'Somente dependencias da suite; resultado nos testes' } else { 'Quatro projetos concluidos' })
        ClientHooksSHA256 = $(if (!$validacaoDirecionada) { (Get-FileHash -LiteralPath $hooksDll -Algorithm SHA256).Hash } else { $null })
        Suite = $Suite
        Filtro = $filter
        TestesServidor = $(if ($Suite -eq 'Setup') { 'Nao selecionado' } else { 'Pendente' })
        TestesSetup = $(if ($Suite -eq 'Servidor') { 'Nao selecionado' } else { 'Pendente' })
        Inicializacao = 'Nao executada'
        BancoTeste = 'Nao migrado por este comando'
    }
    $receiptFile = Join-Path $resultDir 'validacao.json'
    $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
    $oldNoClientData = $env:RO3EMU_NO_CLIENT_DATA
    $env:RO3EMU_NO_CLIENT_DATA = '1'
    $suites = @(
        @{ Name = 'Servidor'; Project = 'Ro3Emu.Tests'; Key = 'TestesServidor'; Report = 'server.trx' },
        @{ Name = 'Setup'; Project = 'Ro3Emu.Setup.Tests'; Key = 'TestesSetup'; Report = 'setup.trx' }
    ) | Where-Object { $Suite -eq 'Todas' -or $_.Name -eq $Suite }
    $failedSuites = @()
    Push-Location -LiteralPath $repo
    try {
        foreach ($entry in $suites) {
            $receipt[$entry.Key] = 'Em execucao'
            $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
            & dotnet test (Join-Path $repo ("tests\" + $entry.Project)) -c Release --nologo --filter $filter --logger ("trx;LogFileName=" + $entry.Report) --results-directory $resultDir
            $testExit = $LASTEXITCODE
            $reportPath = Join-Path $resultDir $entry.Report
            $executed = 0
            $failed = 0
            if (Test-Path -LiteralPath $reportPath -PathType Leaf) {
                [xml]$trx = Get-Content -LiteralPath $reportPath -Raw
                $counters = $trx.SelectSingleNode("//*[local-name()='ResultSummary']/*[local-name()='Counters']")
                if ($counters) {
                    $executed = [int]$counters.GetAttribute('executed')
                    $failed = [int]$counters.GetAttribute('failed')
                }
            }
            $receipt[$entry.Key] = if ($testExit -ne 0 -or $failed -gt 0) {
                "Falhou (exit code $testExit; falhas no TRX: $failed)"
            } elseif ($executed -eq 0) {
                'Inconclusivo: nenhum teste executado ou TRX ausente'
            } else {
                "Concluido sem erro ($executed executados)"
            }
            $receipt | ConvertTo-Json | Set-Content -LiteralPath $receiptFile -Encoding UTF8
            if ($testExit -ne 0 -or $failed -gt 0 -or $executed -eq 0) {
                $failedSuites += $entry.Name
                Write-Warning "$($entry.Name): $($receipt[$entry.Key]). Continuando as suites selecionadas."
            }
        }
    } finally {
        Pop-Location
        $env:RO3EMU_NO_CLIENT_DATA = $oldNoClientData
    }
    if ($failedSuites.Count -gt 0) {
        throw "Validacao com falhas ou inconclusiva: $($failedSuites -join ', '). Relatorios: $resultDir"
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
