# RO3 — Preparação e validação de versão de teste

**Data:** 22/10/2026  
**Estado deste procedimento:** planejamento técnico. **A execução não foi confirmada.**

## Meta

Executar e comparar versões à medida que o autor upstream atualiza o RO3Emu. **Cada versão testada deve ter seu SHA anotado** e um resultado de build e de validação in-game separados.

Executar uma versão recente do servidor RO3Emu construída do código C# `main`, com **dados próprios**, **cliente copiado**, e sem substituir os binários ou o banco da versão que já funciona.

## Pastas previstas

```text
D:\PROJETOS\RO3\
├── ROO_PC\                    # CLIENTE PRINCIPAL — preservar
├── RO3Emu\                    # SERVIDOR PRINCIPAL — preservar
├── ROO_PC-TESTE\              # CÓPIA do cliente (ainda sem confirmação)
├── RO3Emu-TESTE\              # Dados / personagens / logs isolados (ainda sem confirmação)
└── RO3Emu-Fonte-<sha8>\       # Repositório source do commit (ainda sem confirmação)
```

O nome `RO3Emu-Fonte-<sha8>` é um padrão previsto; **não é evidência de que essa pasta já exista**. O jogo principal tem aproximadamente 22,6 GB, então a cópia integral para teste consome espaço adicional.

## Bloqueio encontrado

Primeiro script falhou imediatamente:

```powershell
$home = "$base\RO3Emu-TESTE"  # ERRO: HOME é variável automática protegida
```

Foi enviada uma versão substituindo `$home` por `$pastaTeste`, mas o usuário **não enviou log posterior**; ela pode não ter sido executada.

## Antes de tentar novamente

1. Confirmar se o servidor principal e o jogo estão fechados; não iniciar duas instâncias nas portas `5380`, `20000`, `33100`.
2. Verificar os diretórios já presentes: `ROO_PC-TESTE`, `RO3Emu-TESTE`, `RO3Emu-Fonte-*`.
3. Verificar o .NET 10 SDK com `dotnet --list-sdks`.
4. Confirmar espaço livre na unidade D: antes de copiar o cliente.
5. Conferir se existem dados principais em `D:\PROJETOS\RO3\RO3Emu\data` e manter backup.
6. Fixar e anotar o SHA do commit a testar, evitando que a build mude durante a investigação.

## Abordagem de build respaldada pelo repositório

O repositório possui `start.ps1` / `start.cmd` para desenvolvedores. Segundo o arquivo `start.ps1`, ele compila estes projetos em Release:

```text
src/Ro3Emu.Server
src/Ro3Emu.ClientHooks
src/Ro3Emu.Loc
src/Ro3Emu.Setup
```

Os módulos `ClientHooks` e `Loc` usam o diretório `ro3_Data\Managed` do cliente apontado por `-ClientDir`. O gerenciador compilado pode ser iniciado com `--client` e `--home` apontando para diretórios de teste.

**Atenção técnica importante:** `start.ps1` constrói o código, mas **não deve ser usado com o cliente ou dados principais**. É necessário informar corretamente os caminhos isolados. O arquivo `global.json` consultado exige SDK 10.0.402 com `latestPatch`.

## Comandos apenas de diagnóstico (não modificam o projeto)

```powershell
$base = 'D:\PROJETOS\RO3'
Get-ChildItem $base -Directory | Select-Object Name,FullName
Get-Command dotnet -ErrorAction SilentlyContinue | Select-Object Source
dotnet --list-sdks
Test-Path "$base\ROO_PC-TESTE\ro3.exe"
Test-Path "$base\RO3Emu-TESTE\data"
Get-ChildItem $base -Directory -Filter 'RO3Emu-Fonte-*' | Select-Object FullName
```

Não rodar o teste na mesma pasta ou nos mesmos dados da instalação principal. O novo gerenciador reexporta dados e pode modificar os arquivos do cliente para apontar ao servidor escolhido.

## Critérios de aprovação do teste

| Caso | Comprovação necessária |
|---|---|
| Compilação | Quatro projetos Release compilados sem erro, SHA identificado |
| Isolamento | Banco e arquivos da instalação principal continuam intactos |
| Inicialização | Cliente de teste abre e conecta ao servidor de teste |
| Tecla 1 | Com spam, ritmo de **dano real** respeita as regras de velocidade/cast |
| Tecla 4 | Não reinicia indevidamente animação nem ignora cooldown |
| Automático | Mantém ataques com cadência compatível com a classe |
| Persistência | Reinício mantém dados do personagem de teste |

## Registro de versões (preencher somente com evidências reais)

| Data | Upstream SHA | Fork SHA/branch | Build | Cliente abriu | Tecla 1 | Tecla 4 | Autoataque | Decisão |
|---|---|---|---|---|---|---|---|---|
| 22/10/2026 | A confirmar | Não publicado | Não confirmado | Não confirmado na versão teste | Pendente | Pendente | Pendente | Manter principal |

Quando surgir nova versão, acrescentar linha; nunca sobrescrever registros anteriores.

## Depois do teste

Registrar data, commit SHA, resultado de compilação, erros, logs e comparação com o vídeo original. Se o bug persistir, desenvolver correção no código-fonte **isolado**, acompanhada de teste de regressão. Nunca concluir "estável para servidor público" com base apenas neste teste de combate.

## Integração upstream #642 — 28/11/2026

A branch `integration/upstream-642-20261128` preserva as instalações existentes; NÃO equivale a autorização para atualizar o servidor principal. Para testar antes de integrar em `dev/ro3-stabilization`, executar o iniciador isolado com `-Branch integration/upstream-642-20261128` no Windows e somente depois de instalar o SDK .NET 11. O script confirma a ancestralidade do commit oficial #642 e copia banco de TESTE com seus arquivos WAL/SHM, se presentes.

Após executar, registrar o SHA da build, os resultados do dotnet build/test (sem e com dados do cliente), a versão do cliente de teste e a evidência de migração/reinício. Repetir login, idiomas e tema do painel, combate [1]/[4], cooldowns, habilidades, missão, inventário, personagem e persistência. Só considerar a promoção para `dev/ro3-stabilization` após os testes, preservando também o backup e a branch anterior.

## Validação da integração #958 — 08/12/2026

| Data | Upstream SHA | Fork SHA | Build / inicialização | Evidência | Decisão |
|---|---|---|---|---|---|
| 08/12/2026 | 6bb72e23 | 102408e3 (versão entregue) | Sucesso geral relatado | "tudo ok agora!" | Manter branch TESTE; validação individual pendente |

Novo modo de validação automatizada, sem iniciar o jogo ou o servidor de TESTE, sem migração e sem aplicar DLLs:

```powershell
Set-Location "D:\PROJETOS\RO3\RO3Emu-Codigo"
powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\INICIAR_RO3_TESTE_WEB.ps1" -Branch "integration/upstream-732-20261129" -SomenteValidar
```

Atualizar o código antes de usar o modo novo. Compila os quatro projetos, registra SHA do código e SHA256 da DLL compilada, roda Ro3Emu.Tests e Ro3Emu.Setup.Tests com Category!=Slow e RO3EMU_NO_CLIENT_DATA=1. Testes podem criar servidores temporários com dados sintéticos, não o servidor do jogo. Resultados JSON e TRX ficam em RO3Emu-TESTE\validation-results. Não confundir hash compilado com DLL carregada; testes in-game continuam separados. Não publicar logs/relatórios privados no GitHub.

### Reteste direcionado — 08/12/2026

O usuário enviou saída do PowerShell: 5 testes executados, 5 aprovados, 0 falhas, 0 ignorados, 8,7 s; relatório `reteste.trx` separado do `server.trx` original. Não houve alteração do código nem recompilação para o reteste. Resultado acumulado: todos os 1.937 casos executados passaram ao menos uma vez; 1.814 ignorados não foram validados. Não equivale a uma execução integral sem falhas. Causa das falhas intermitentes não confirmada. Não alterar testes, limites ou código de produção sem reprodução. A suíte Setup não foi executada na primeira tentativa e permanece pendente.

Regra de validação proporcional: ajustes visuais exigem compilação do módulo e teste visual; correções pontuais exigem build e testes direcionados; integrações amplas do DEV exigem regressão ampla. Preservar relatórios originais e retestar apenas falhas inicialmente; não mascarar falhas ou declarar sucesso integral a partir de reteste seletivo.

### Conclusão das duas suítes selecionadas — 08/12/2026

Saída PowerShell fornecida pelo usuário: Ro3Emu.Setup.Tests, 215 casos, 207 aprovados, 0 falhas, 8 ignorados, 10,7 s de testes e 14,6 s de execução total do dotnet. Com o reteste anterior do servidor, total acumulado de 2.144 casos aprovados ao menos uma vez, 1.822 ignorados e 0 falhas persistentes identificadas. Não confundir com uma execução integral sem falhas; os cinco resultados originais do servidor permanecem registrados. Os testes ignorados, os excluídos pelo filtro Category!=Slow e casos manuais não foram validados. Não houve alteração de código de produção. Encerrar esta rodada automatizada, conservar a base de TESTE e aplicar a regra de validação proporcional às próximas mudanças. Não promover para a instalação principal sem autorização e validação pertinente. Evidência do Setup é a saída textual do usuário; não foi fornecido TRX dessa suíte nem o JSON com SHA local.

### Validação proporcional no iniciador — 08/12/2026

- O DEV permanece na PR #958. Sem novas mudanças upstream nem falhas de produção reproduzidas; manter o código do jogo intacto.
- O modo `-SomenteValidar` mantém a validação ampla por padrão. Agora aceita `-Suite Servidor` ou `-Suite Setup`, que compilam somente as dependências da suíte selecionada via dotnet test. `-FiltroTeste` permite filtro VSTest específico em uma única suíte e mantém a exclusão Category!=Slow. O modo direcionado não registra hash de ClientHooks como se tivesse sido compilado.
- Na validação ampla, um resultado de teste não aprovado não impede a outra suíte de executar. Cada resultado fica no JSON e TRX originais; saída final falha se houver falha ou ausência de testes executados. Não considerar filtro vazio de resultados como aprovação. Não repetir a rodada ampla já concluída. Não iniciar jogo, servidor real, migração ou instalação de DLL em modo validação.
- Mudança exclusiva no iniciador/documentação; teste de execução Windows ainda pendente. Para teste rápido da melhoria, selecionar um caso conhecido: `-SomenteValidar -Suite Servidor -FiltroTeste 'FullyQualifiedName=Ro3Emu.Tests.SkillModeCooldownTests.AModeEndingWithoutACooldownLeavesThePlainKeyAlone'`. Nenhum sistema de jogo foi modificado.
