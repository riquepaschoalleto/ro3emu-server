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
