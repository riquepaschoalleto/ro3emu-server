# RO3 — GitHub, upstream e roadmap

**Decisão registrada:** 22/10/2026. Este documento descreve a intenção do projeto e não comprova execução.

## Finalidade do GitHub

Manter código e documentação auditáveis e acessíveis neste chat, com histórico de cada alteração. O código de origem é [`aethai/ro3emu-server`](https://github.com/aethai/ro3emu-server), projeto C# / .NET 10. **Não misturar** o código do emulador com os 22,6 GB do cliente Ragnarok 3.

## Estrutura remota planejada

- **Conta:** `riquepaschoalleto` (integração GitHub consultada).
- **Fork confirmado:** [`riquepaschoalleto/ro3emu-server`](https://github.com/riquepaschoalleto/ro3emu-server), originado de `aethai/ro3emu-server`.
- **`main`:** acompanhar o código original, evitando mudanças próprias nessa branch.
- **`dev/ro3-stabilization`:** documentação de projeto e eventuais correções testadas.
- **`docs/PROJETO/`:** os cinco arquivos `00_START_HERE.md` a `04_GITHUB_ROADMAP.md`.
- **Estado do repositório:** fork confirmado, com documentação publicada na branch `dev/ro3-stabilization`.

## Fluxo de atualização do desenvolvedor original

1. Verificar commits, PRs e releases novos do upstream. Escolher um SHA explícito como base; anotar o motivo da atualização.
2. Preservar a versão funcional do usuário. Atualizar **apenas** o código e o ambiente de teste, sem copiar sobre `D:\PROJETOS\RO3\RO3Emu` ou `D:\PROJETOS\RO3\ROO_PC`.
3. Compilar com a toolchain indicada pelo upstream (no registro atual: .NET 10 SDK; `global.json` versão 10.0.402, `latestPatch`). Registrar resultado exato de build.
4. Testar no cliente real com banco e dados de teste: botão 1, Rajada de Flechas, batalha automática, login, persistência e outros cenários afetados pelos commits.
5. Documentar bugs persistentes/regressões antes de mesclar mudanças locais; só adotar a nova versão principal mediante decisão consciente e backup.

**Importante:** acompanhar upstream **não** significa fazer atualização automática sem teste, nem comprova que os commits recentes corrigiram os bugs relatados.

## Roadmap, em ordem de prioridade

### 1. ESTABILIZAÇÃO — ATIVO

- Diagnóstico do spam da tecla `1` (animações e possível aumento indevido de dano real).
- Diagnóstico da tecla `4` (Rajada de Flechas: animação repetida, sem dano adicional relatado).
- Validar cadência e dano efetivo na batalha automática.
- Testes automatizados de cooldown / bloqueio de casts, seguidos de verificação in-game.
- Investigar regressões reveladas por versões novas do autor; não introduzir mudanças arbitrárias na velocidade do jogo.

### 2. SINCRONIZAÇÃO E QUALIDADE — ATIVO CONTÍNUO

- Acompanhar correções do autor `aethai`; compilar e comparar builds isolados.
- Registrar upstream SHA, fork SHA, resultados de testes e decisão de adoção.
- Antes de servidor público, revisar privilégios GM, banco, persistência, multiplayer e segurança.

### 3. CONTEÚDO PRÓPRIO — FUTURO, NÃO INICIAR AGORA

- Primeiro experimento **proposto**, não comprovado: chefe exclusivo usando visual existente, com atributos, comportamento e recompensas configurados por nós.
- Depois, estudar variantes de textura/material e reaproveitamento de rig/animações.
- Somente quando tecnicamente viável, estudar importação de modelos ou mapas 3D totalmente novos no cliente.
- **Não** iniciar sistemas novos, boss próprio, substituição de assets ou mapas agora.
- Ragnarok Classic em Rust é referência de sistemas mais completos, **não** alternativa escolhida para substituir o servidor RO3Emu.

## Restrições de publicação

Não enviar: `ROO_PC/`, executáveis e DLLs compilados, `.bytes`, dados extraídos do cliente, saves/bancos SQLite, arquivos de configuração com credenciais, chaves, dumps, logs de sessão e ZIPs de grandes assets. Só commits de código-fonte e documentação revisados.

## Critério para passar de estabilização para conteúdo próprio

Decisão do usuário **após** testes suficientes de combate e funcionalidade do servidor; não baseada apenas na passagem do tempo, no número de commits ou na existência de uma release.
## Marco 03/11/2026: upstream #358

- Integrar o commit upstream 945ba947 (409 commits apos #207) na branch dev/ro3-stabilization; nao atualizar main do fork.
- Preservar PT-BR/English, atualizar vocabulario das paginas novas e usar exclusivamente o tema oficial claro/escuro, mantendo os controles no rodape.
- Validar primeiro no Windows TESTE: build .NET Release, inicializacao do painel, contas GM/2FA, navegacao, banco, ataques [1]/[4], cooldown visual e Auto-Battle.
- So apos resultado medido considerar a instalacao principal; nao baixar outra copia do cliente.

## Integração upstream #642 — 28/11/2026

- **Fonte oficial:** `d3dd975413458e0758946e2dc9b0a3c960a9c2bc`, PR #642.
- **Base própria preservada:** `dev/ro3-stabilization` `3bb278f7b212e99bc070afc9554261e6a45cd232`.
- **Branch de integração/revisão:** `integration/upstream-642-20261128`, com dois ancestrais no merge (fork e upstream), sem alterar a `main`.
- Os 12 arquivos próprios persistem: documentação, inicialização TESTE, locale PT-BR e preferências. `app.js` e `index.html` oficiais são idênticos aos da base #358, portanto seus ajustes locais não substituem alterações novas nesses arquivos.
- Atualizar documentação e script para SDK .NET 11 e banco SQLite schema 5 apenas no TESTE.
- **Portão obrigatório:** CI/build, teste do painel, tradução e troca de tema, login/contas, regressão in-game, migração e retorno com backup. Sem evidência não mesclar na branch estável; conteúdo próprio continua fora de escopo.

## Integração upstream #732 — 29/11/2026

- Fonte oficial: `cf7fc690d6741adab24bec395d9ac7b841292f87`, PR #732; 177 commits novos em relação ao ancestral #642.
- Branch isolada: `integration/upstream-732-20261129`, criada a partir de `174831463bdc6fdcb2f9915b1473c44a6a16fba2`; [PR #4](https://github.com/riquepaschoalleto/ro3emu-server/pull/4) mesclada sem conflitos, merge `816d935cc84d2979f68cec5dfb747e85e17a74dc`.
- Iniciador atualizado para aceitar a nova branch, verificar ancestral upstream e copiar DB/WAL/SHM do TESTE com os processos parados. SDK exigido: .NET 11.0.100. Não alterar main, dev/ro3-stabilization, cliente ou banco principal.
- A validação de compilação, migração, painel e funcionamento in-game permanece pendente no Windows. Não promover a integração antes dos testes.
- Próxima melhoria autorizada pelo usuário, somente depois da atualização local: integrar os presets existentes do GraphicsEnhancer (#717) ao menu de opções gráficas in-game, mantendo F10 e /gfx, salvamento local e comportamento real do cliente. Conforme documentação upstream, desligar o enhancer não restaura imediatamente todos os valores já modificados; não prometer aplicação/reversão instantânea sem validação. Nenhuma mudança gráfica própria nesta integração.

### Complemento upstream #734 — 29/11/2026

- Fonte oficial: `831eda2402ad6d842665e4a58915d98aaf9f0f2a` (PR #734); dois commits e sete arquivos adicionais desde #732, relativos ao fortalecimento, refinamento, ressonância, poder e planos de armas de duas mãos.
- [PR #5](https://github.com/riquepaschoalleto/ro3emu-server/pull/5) mesclada sem conflitos em `integration/upstream-732-20261129`, merge `e6095facea63c723bb79da4d810ff11c974cd834`. Mantido o nome da branch para não exigir nova troca local.
- Iniciador verifica agora o ancestral #734. Validação Windows, migração, combate e testes do painel pendentes; menu gráfico próprio segue autorizado somente após atualização local.

### Graphics Enhancer — diagnóstico Windows e correção do chat

- Windows confirmou HEAD `8af2aeb4`, hashes SHA256 iguais da DLL compilada e instalada, inicialização `Enhancer initialized: off, HUD: OFF` e falha `Chat hook warning: Specified cast is not valid.`. Usuário relatou que /gfx foi enviado ao chat.
- Causa provável pelo código: PassChallenges.Install já substitui LC_ChatHelper.SendMsg por um delegado C#; GraphicsEnhancer.Install tentava ler a mesma entrada como Obf_Ef (função Lua). Correção: uma única interceptação existente, com despacho dos comandos gráficos em GraphicsEnhancer.TryHandleChat, mantendo /pass e mensagens normais. Commits `2c93c081` e `149d99c9`.
- Pendente: recompilar no Windows, confirmar log do hook compartilhado e troca de preset, chat normal e /pass; F10/F9/F8 também requerem validação. Menu gráfico próprio ainda não implementado. Nenhuma alteração na instalação principal.

## Integração upstream #906 — 05/12/2026

- Fonte oficial: `f9c6429181c984bc0c38494c278a9d7b35761139`; 452 commits e 417 arquivos alterados desde #734, integrados pela [PR #6](https://github.com/riquepaschoalleto/ro3emu-server/pull/6), merge `2e1a166cc4114f758e367da7972af240a29d3a24`, sem conflitos.
- Mantida a branch de teste `integration/upstream-732-20261129` e o histórico próprio; main e dev/ro3-stabilization não foram alteradas. GraphicsEnhancer.cs e PassChallenges.cs mantêm exatamente os blobs da correção própria de /gfx (`52b45bb425c69ca46cc897199a32540508f7cb16` e `a461e9eb6fd4a9d57f78faabf6aecaf782cc84e1`). Os arquivos do painel personalizado continuam presentes; app.js e index.html mantêm os blobs próprios anteriores. LuaPatches.cs incorpora o upstream e ainda chama PassChallenges.Install e GraphicsEnhancer.Install.
- Iniciador verifica o ancestral #906, mantém SDK .NET 11.0.100, backup DB/WAL/SHM e isolamento do cliente e dados de TESTE. A DLL de ClientHooks deve ser compilada localmente para conter a correção própria, não substituída pelo binário oficial prebuilt.
- Novidades relevantes: evolução SoloWorld (perfis/níveis, mapas, habilidades), mecânicas de raids, correções de combate automático e teleporte, ícone de correio e economia/arquitetura. Checkpoints de ganhos comuns em campo passam a ser padrão (#894): gravação agrupada em 7,5–12,5 s ou 200 mortes; validar persistência, recuperação e regressões antes de promover.
- O usuário informou que não executou a atualização que continha a correção do /gfx. Último HEAD Windows comprovado: `8af2aeb4`. A atualização atual deve trazer a correção própria e o novo upstream em uma única compilação. Testar /gfx, F10/F9/F8, /pass e chat normal; depois identificar a hierarquia do menu gráfico real com diagnóstico do cliente para implementar as opções. Build Windows, migração, validação in-game e menu gráfico continuam pendentes.

## Configurações gráficas no cliente — 06/12/2026

- Implementada extensão cliente `GraphicsSettingsMenu.cs` em PT-BR. Usa os métodos e estado reais de `GraphicsEnhancer`, sem novo motor gráfico, sem alterações no servidor, sem duplicar hook de chat e sem editar assets/Lua assinados.
- A extensão procura um ScrollRect vertical ativo sob a hierarquia de Configurações, com pelo menos duas categorias distintas de textos gráficos nativos; adiciona uma seção ao final do conteúdo em layout vertical ou em conteúdo de altura manual com pivô superior. Layout incompatível é ignorado; não substitui nenhuma opção original. A fonte vem de um texto do jogo. Diagnóstico: `[Ro3Emu.GraphicsMenu] Attached:` ou aviso de layout incompatível. A identificação do prefab e o encaixe são heurísticos até validação local, pois os assets do cliente não estão no GitHub.
- Controles: Desativado (restaura ao reiniciar), Vanilla (leve, baseline móvel), Aprimorado, Cinematográfico; monitor FPS salvo em PlayerPrefs; teste comparativo programado ao fechar configurações; relatório da sessão concluída. F8/F9/F10 e /gfx continuam disponíveis. Seleção sincronizada com o estado real, controles de preset bloqueados durante benchmark.
- Pendente: compilar contra DLLs locais e validar abertura/fechamento, troca de abas, rolagem, clique, preferência ao relogar/reiniciar, /gfx e /pass, relatório e layout em resolução do usuário. Se não houver ScrollRect compatível, usar diagnóstico real da UI antes de ajustar a integração; não promover a branch sem validação. O instalador principal não foi modificado.

### Revisão visual das configurações gráficas — 07/12/2026

- O teste Windows relatou CA2249 na linha 106 do menu; corrigido em `4be1eb41` sem desativar analisadores. A captura posterior confirmou que a seção aparece na aba Gráficos, mas não confirmou o funcionamento de todos os controles. Evidência visual: fundo escuro incompatível com o pergaminho nativo e botões sem delimitação visível.
- Revisão `9f6a9d6b`: removido o fundo próprio, preservando o pergaminho original; cabeçalho alinhado à esquerda com fonte do título nativo quando encontrada; divisor, texto marrom, botões claros com contorno independente do estado de tint e sprites explícitos. Marcadores circulares verdes mostram seleção de preset e FPS; estados normal, hover, pressionado e indisponível distintos. Em telas largas, quatro presets em linha; em áreas estreitas, duas linhas. Nenhum asset do cliente é publicado; sprites simples são gerados em memória.
- Preservar permanentemente a integração visual com a interface original e a indicação inequívoca de controles clicáveis/selecionados, sem sobrepor controles nativos. A lógica de presets, chat, HUD, benchmark e relatório não foi alterada nesta revisão. Não promover sem recompilação e validação visual e funcional local (seleção, hover, clique, troca de abas, rolagem e reinício). O estilo foi reconstruído com base na captura, não é uma cópia comprovada dos componentes nativos.

## Sincronização da main e integração upstream #958 — 08/12/2026

- Por autorização expressa do usuário, a `main` do fork avançou por fast-forward de `7cf31d446d957c9355dc5e9a85910c3faf3624f7` (#207) para `6bb72e23ca47d7fa9077f060b42dca0cca5d6b52` (#958): 1.870 commits, sem reescrever histórico. A main é espelho do DEV, não recebe alterações próprias sem autorização. Nenhuma alteração na main do DEV.
- Mantida a branch de trabalho `integration/upstream-732-20261129`. [PR #7](https://github.com/riquepaschoalleto/ro3emu-server/pull/7) integrou a main sincronizada por merge `f78812dcb3efec1e47685437bcfbd5b55e09a023`: 135 commits e 190 arquivos upstream desde #906, sem conflitos nem interseção com os 15 arquivos próprios. Correções /gfx e menu gráfico em pergaminho, painel PT-BR e preferências preservados. `dev/ro3-stabilization` não alterada.
- Iniciador de TESTE atualizado para verificar ancestral #958; mantém backup SQLite e compilação local do cliente. Upstream traz divisão lógica de processamento por mapa (não habilitar experimentalmente sem autorização) e correções de movimentação, voo, efeitos de controle expirados e deslocamentos por habilidade. Validar regressão de combate, teleporte, morte, reconexão, SoloWorld, painel, menu gráfico, chat e persistência em Windows antes de promover.
- Sincronização remota não comprova compilação, atualização local nem validação in-game. Não iniciar jogo/servidor remotamente, não alterar a instalação principal. Em futuras sincronizações: revisar diferenças antes do merge, preservar personalizações, testar após integrar e registrar resultados reais; substituir correção própria somente após confirmar solução equivalente ou superior do DEV.

## Aprovação geral e próxima etapa — 08/12/2026

- Relato do usuário "tudo ok agora!" após compilação e inicialização da integração #958 entregue em `102408e3`. Registrar aprovação geral do ambiente de teste, sem atribuir resultados específicos não apresentados. Upstream consultado novamente: permanece `6bb72e23`, sem novos commits.
- Próxima etapa escolhida: consolidar validação automatizada repetível no modo `-SomenteValidar`, sem iniciar o jogo/servidor real, sem aplicar DLLs ou migrar banco de teste. Relatórios JSON/TRX locais com commit, hash da DLL compilada e resultados de servidor/setup. A branch padrão do iniciador agora é a ativa. Não modificar lógica gráfica, combate ou arquitetura sem evidência de regressão.
- Pendente: execução Windows do modo de validação; verificar resultados antes de novas alterações. Preservar instalações principais, main espelho e branch antiga estável. Prompt fixo registrado em 00_START_HERE.md.

### Primeira validação automatizada no Windows — 08/12/2026

- Captura do PowerShell do usuário: suíte Ro3Emu.Tests total 3.751, 1.932 aprovados, 5 falhos, 1.814 ignorados; duração de testes 532,9 s, total exibido pelo dotnet 565,8 s. O iniciador chegou à etapa de testes após os quatro builds; a suíte Setup não foi executada porque a primeira retornou erro. Não declarar aprovação integral nem atribuir o erro à compilação C#.
- Quatro casos identificáveis na captura: SkillModeCooldownTests.AModeEndingWithoutACooldownLeavesThePlainKeyAlone (mensagem de falha inicial cortada); RoleLifecycleTests.QuiescingFirstTimerRoleIsSkippedAndAttachedSecondStillReconciles (OperationCanceledException em CombatService.RegenAsync/OwnerContext.Pin); DbWriterFaultTests.AGameWriteQueuedDuringUpkeepCommitsInItsOwnGroupAndAFailingHoldCallbackIsNoWriterFault (hold 835,9079 ms; teste exige menos de 150 ms); SocialExtraTests.RecommendationFillsEveryCategoryWhenItHasACandidate (timeout de 5 s). Quinto caso não visível. Todos os arquivos desses testes pertencem ao upstream; isso não prova a causa da falha. Não relaxar limites nem ignorar casos para obter sucesso artificial.
- Próximo passo: ler o TRX original e repetir somente os cinco casos falhos com --no-build --no-restore, RO3EMU_NO_CLIENT_DATA=1, saída separada; investigar os que voltarem a falhar. Não repetir a bateria completa nesta fase. Manter os 1.932 resultados originais, sem afirmar que nova execução substitui o relatório completo. Não há correção de código publicada para estas falhas.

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
