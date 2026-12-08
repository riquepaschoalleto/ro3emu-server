# RAGNAROK 3 / RO3Emu — START HERE

**Última atualização do registro:** 08/12/2026

## Estado atual — 08/12/2026 (prevalece sobre registros históricos)

- Fork: `riquepaschoalleto/ro3emu-server`; origem: `aethai/ro3emu-server`. A `main` do fork é espelho do DEV. A branch ativa de trabalho é **`integration/upstream-732-20261129`**; `dev/ro3-stabilization` e as branches anteriores ficam preservadas.
- Base oficial: PR #958, `6bb72e23ca47d7fa9077f060b42dca0cca5d6b52`; integração remota #7, versão entregue para teste `102408e3ee9c136d6ca4e0ce1aa623579ceb1040`. Em 08/12 o usuário respondeu "tudo ok agora!" após o comando de compilação/inicialização. Aprovação geral por relato; não há log do SHA local, relatório automatizado ou confirmação individual de cada recurso.
- Preservar menu gráfico em pergaminho, presets e FPS, /gfx e /pass, painel PT-BR e tema nativo com controles no rodapé. Não reabrir o layout aprovado sem novo defeito reproduzido.
- Ambiente ativo: `D:\PROJETOS\RO3\RO3Emu-Codigo`, cliente `ROO_PC-TESTE`, dados `RO3Emu-TESTE`; SDK 11.0.100 (latestPatch), executáveis net10.0. Portas teste HTTP 5390, micro 20001, jogo 33102, painel 5391.
- **Estado da validação:** quatro builds concluídos; suíte servidor com 1.932 aprovações, 5 falhas e 1.814 ignorados inicialmente; os cinco casos passaram em reteste direcionado (8,7 s), sem alteração de código. Suíte Setup: 207 aprovados, 8 ignorados, 0 falhas (10,7 s). Ao todo, 2.144 casos aprovados ao menos uma vez, 1.822 ignorados e nenhuma falha persistente identificada. A execução integral original do servidor continua registrada como falha; causa intermitente não comprovada. **Próxima etapa:** manter a base atual de TESTE e prosseguir com estabilização conforme defeitos reproduzidos e novas mudanças do DEV, usando validação proporcional. Não repetir toda a bateria sem necessidade. Não habilitar MapLoops experimental nem promover instalação principal sem autorização. O iniciador agora permite validação direcionada por suíte/filtro e mantém a execução das demais suítes após falha; conferir essa melhoria com um caso específico, sem repetir a bateria completa.
- Ler também [01_AMBIENTE_E_INSTALACAO.md](01_AMBIENTE_E_INSTALACAO.md), [02_BUGS_E_CODIGO.md](02_BUGS_E_CODIGO.md), [03_TESTE_SEPARADO.md](03_TESTE_SEPARADO.md), [04_GITHUB_ROADMAP.md](04_GITHUB_ROADMAP.md), [05_WEB_PANEL_E_TESTES.md](05_WEB_PANEL_E_TESTES.md). Regras upstream em [AGENTS.md](../../AGENTS.md).

## Objetivos e ordem de execução

**PRIORIDADE 1 — AGORA: estabilização.** Preservar o cliente original e o servidor RO3Emu que já funcionam. Em uma instalação **separada**, reproduzir, medir e corrigir bugs — começando por spam da tecla 1, animações da tecla 4 (Rajada de Flechas) e batalha automática. Um build bem-sucedido não comprova correção in-game.

**PRIORIDADE 2 — CONTÍNUA: acompanhar o autor upstream.** Consultar atualizações de [`aethai/ro3emu-server`](https://github.com/aethai/ro3emu-server); registrar commit SHA, diferenças, compilação e testes de regressão. Atualizar a versão de teste primeiro; **nunca substituir automaticamente a versão principal**. Compilar versões conforme o upstream avança, com validação antes de adotar.

**PRIORIDADE 3 — FUTURO, NÃO EXECUTAR AGORA: conteúdo próprio.** Somente quando o RO3Emu estiver suficientemente estável, estudar conteúdo personalizado: chefe com modelo existente; depois variações de texturas; eventualmente modelos/rigs/mapas próprios. **Nenhuma integração de conteúdo novo foi validada neste projeto.** Ragnarok Classic em Rust fica apenas como referência de sistemas; não é o servidor escolhido.

Antes de considerar abertura online, validar combate, contas/GM, persistência e multiplayer.

## Regras do projeto

1. **Não inventar funcionalidades, correções nem testes.** Distinguir relato, observação, hipótese e confirmação por logs/código.
2. **Não sobrescrever a instalação principal** `D:\PROJETOS\RO3\RO3Emu` nem o cliente principal `D:\PROJETOS\RO3\ROO_PC`.
3. **Não baixar novamente 22,6 GB** sem necessidade: o cliente já foi baixado e validado.
4. Trabalhar preferencialmente com PowerShell pronto para copiar e colar, sem exigir experiência de programação.
5. Priorizar o código-fonte C# do RO3Emu. Reservar o REA para questões que realmente exijam examinar binários do cliente Unity.
6. Confirmar o estado real antes de afirmar que uma correção funcionou.
7. Não expor o servidor à internet antes de restringir permissões administrativas e verificar segurança.
8. **Ordem obrigatória de prioridade:** correção de bugs → compilação e regressão das atualizações upstream → conteúdo próprio no futuro. Não antecipar escopo.
9. Registrar `upstream SHA`, `fork SHA`, versão compilada e evidência de teste; distinguir **download**, **build**, **execução** e **validação in-game**.
10. No GitHub, não publicar cliente de 22,6 GB, assets binários, dumps, dados extraídos, banco SQLite de jogadores, executáveis compilados, logs privados ou credenciais.

## Situação comprovada

- Download do cliente original: **37.817 arquivos, 22,6 GB**, versão anunciada como release **140076**, recebida dos servidores de atualização do Genesis.
- `RO3Emu.exe` verificou compatibilidade, exportou **516 tabelas, 381 mapas, 2.222 habilidades, 172 walk maps, 1.090 mensagens e 28.850 textos em inglês**, iniciou o servidor e abriu o jogo.
- Foi possível entrar em um mapa, visualizar NPCs/monstros e jogar. Imagem do jogo mostrava personagem `ADM`, Base 5 / Job 15, e indicador GM.
- O usuário confirmou que **o jogo funciona localmente** e gravou um vídeo demonstrando suspeitas de falhas nos ataques.

## Estado onde paramos (não pular)

O usuário decidiu criar uma **versão de teste** com o código recente do repositório [`aethai/ro3emu-server`](https://github.com/aethai/ro3emu-server), **separada da versão principal**.

O primeiro script PowerShell falhou imediatamente com:

```text
Não é possível substituir a variável HOME porque ela é somente leitura ou constante.
$home = "$base\RO3Emu-TESTE"
```

Motivo: `$HOME` é uma variável automática protegida no PowerShell (sem diferenciação entre maiúsculas e minúsculas).

Posteriormente, foram criadas cópias locais de teste e uma compilação anterior em `RO3Emu-Fonte-4c113c90`. Também existe `RO3Emu-Codigo` associado ao GitHub. Em 22/10, o usuário relatou ter executado o script de compilação mais recente e enviou **duas capturas do jogo rodando**; isso confirma a sessão de teste, mas **não verifica o SHA exato compilado**. Não repetir download do cliente nem criar mais pastas.

**Próxima ação técnica:** confirmar o SHA efetivamente usado pelo iniciador de teste e isolar problemas **visuais** remanescentes: animações provocadas por spam das teclas 1/4 e ausência de overlay para uma habilidade com cooldown positivo. Tooltip de Double Strafe Nv.10 indica recarga 0.0 s; não inventar CD para ela. Ver detalhes no `02_BUGS_E_CODIGO.md`. Preservar a melhoria do dano e não recompilar ou duplicar pastas sem necessidade.

## Arquivos deste conjunto

- `00_START_HERE.md` — visão geral, regras e estado onde paramos.
- `01_AMBIENTE_E_INSTALACAO.md` — diretórios, executáveis, evidências e comandos comprovados.
- `02_BUGS_E_CODIGO.md` — bugs observados, hipóteses técnicas e correções do GitHub.
- `03_TESTE_SEPARADO.md` — organização da versão de teste, precauções e critérios de validação.
- `04_GITHUB_ROADMAP.md` — governança do fork, acompanhamento do upstream e evolução futura.

## GitHub — estado de publicação

- Conta conectada verificada: `riquepaschoalleto`.
- Repositório de origem: `aethai/ro3emu-server`, branch `main`.
- Fork ativo: `riquepaschoalleto/ro3emu-server` (fork).
- **Estado:** fork confirmado; documentação publicada na branch `dev/ro3-stabilization`.
- Estratégia: manter `main` sincronizável com o autor; documentar e desenvolver mudanças próprias numa branch `dev/ro3-stabilization`, preservando a distinção entre upstream e código customizado.

## Para retomar em outro chat — prompt fixo

> Continue o projeto RO3Emu (Ragnarok 3) no fork https://github.com/riquepaschoalleto/ro3emu-server. Consulte a branch ativa indicada no GitHub e leia integralmente AGENTS.md e docs/PROJETO/00_START_HERE.md, seguindo os demais MDs vinculados, antes de agir. Use os MDs como fonte de regras, decisões, estado e próxima etapa; confira o upstream aethai/ro3emu-server e o estado real do fork. Continue exatamente de onde paramos, sem reabrir etapas aprovadas, sem inventar testes ou sobrescrever a instalação principal. Preserve as personalizações, registre cada entrega nos MDs pertinentes e forneça os comandos PowerShell necessários. Não promova código personalizado para a main sem minha autorização.

## Sincronização upstream concluída no GitHub — 23/10/2026

- **Upstream `aethai/ro3emu-server` main:** `191510412757bd6126235113af134a8f5c138d15` (release v1.0.15); avanço de **43 commits** desde `047f05cf` e 70 arquivos alterados.
- **Nosso fork `main`:** atualizado por fast-forward, sem forçar histórico, para o mesmo commit `19151041`.
- **Nossa branch `dev/ro3-stabilization`:** atualizada pela [PR #1](https://github.com/riquepaschoalleto/ro3emu-server/pull/1), merge commit `8ee9c71bbfba28235ced75b9dc564db36358da93`, preservando os documentos em `docs/PROJETO/`.
- **Estado do PC:** a atualização do GitHub **não executa pull, compilação ou testes no Windows**. O usuário deve atualizar `D:\PROJETOS\RO3\RO3Emu-Codigo` e compilar no ambiente de teste existente, sem baixar/duplicar o cliente de 22,6 GB.
- **Regressões prioritárias:** verificar cooldown da PR upstream #63, spam visual [1]/[4], dano de Double Strafe (dois hits, total amarelo) e árvore de habilidades. Nem a atualização do fork nem a existência da release comprovam correção in-game.

## Sincronização completa com upstream, web e cliente — 30/10/2026

- Original aethai/ro3emu-server, main: `7cf31d446d957c9355dc5e9a85910c3faf3624f7` (v1.0.23 e commits posteriores).
- Fork riquepaschoalleto/ro3emu-server, main: fast-forward para o mesmo SHA; 365 commits incorporados desde 19151041.
- Branch dev/ro3-stabilization: [PR #2](https://github.com/riquepaschoalleto/ro3emu-server/pull/2) integrada sem conflitos, merge `b3303c6f703b357665b8db3d5ae0a9ca18c34baf`; os cinco documentos do projeto foram preservados.
- Incluídos: correções de combate e HunterAttack/ASPD, projéteis, painel GM e presets, launcher, `Ro3Emu.Panel` (portal/admin web), exportador de imagens `Ro3Emu.DataExport/IconExport`, dungeons, guildas e War of Emperium.
- Preparado iniciador PowerShell isolado: `scripts/INICIAR_RO3_TESTE_WEB.ps1`. Ele usa o cliente e os dados de TESTE existentes, valida o ambiente, faz backup do banco de teste, compila a versão atual e abre o servidor com painel web local na porta 5391. Ele pede a conta de login GM para o administrador do painel.
- Manual atualizado: [05_WEB_PANEL_E_TESTES.md](05_WEB_PANEL_E_TESTES.md). Manual upstream do painel: [docs/guide/panel.md](../guide/panel.md).
- **Confirmado remotamente:** sincronização GitHub e criação desses arquivos. **Não confirmado no PC:** pull, build, inicialização, exportação dos ~2.500 PNG, acesso HTTP, migrações e testes in-game. Não afirmar que as animações [1]/[4] foram corrigidas antes de testar.
- Instalação principal `RO3Emu` e cliente principal `ROO_PC` permanecem fora do escopo. Sem sobrescrever seus dados ou baixar outra cópia do cliente.

## Referencia atual: upstream PR 358 (03/11/2026)

Integracao na branch de desenvolvimento a partir de aethai/ro3emu-server 945ba9475ac5e97ebce3a07c3eb1f3e1adf9890e, 409 commits posteriores a #207. Os arquivos de teste e docs/PROJETO foram preservados. A traducao PT-BR/English foi estendida para 599 entradas; o tema personalizado foi substituido pelo tema nativo do desenvolvedor, com controles no rodape. A branch principal do fork permanece intocada.

A integracao no GitHub nao comprova build ou execucao no Windows. Validar somente no ambiente TESTE e nao promover automaticamente para a instalacao principal. Os resumos antigos abaixo sao historicos.

## Integração upstream #642 — 28/11/2026

- Nova base oficial escolhida: `aethai/ro3emu-server` `d3dd975413458e0758946e2dc9b0a3c960a9c2bc` (PR #642). O histórico anterior fica preservado acima.
- Branch de preparação: `integration/upstream-642-20261128`, partindo de `dev/ro3-stabilization` `3bb278f7b212e99bc070afc9554261e6a45cd232`. **Não equivale a versão testada ou implantada.**
- O merge incorpora o código oficial e preserva 12 arquivos próprios: seis documentos, iniciador PowerShell isolado, tradução PT-BR/English, preferências e posicionamento dos controles no rodapé do tema nativo.
- A `main` do fork e os dados/cliente PRINCIPAIS não foram alterados. Não executar a nova build contra `RO3Emu` ou `ROO_PC`.
- O upstream agora requer **SDK .NET 11.0.100** para compilação, mas mantém executáveis `net10.0`. A release v1.0.37 migra dados para SQLite schema 5: criar cópia íntegra dos arquivos SQLite do ambiente TESTE antes de qualquer inicialização, pois o rollback requer o banco anterior.
- Combate [1]/[4] e indicadores de CD foram relatados como corrigidos pelo usuário após a integração #358; esta evidência de uso não confirma a ausência de regressão na #642.
- **Validação pendente:** build Release, testes automatizados, painel/idiomas/tema e cliente real com banco TESTE, incluindo migração, login, combate e persistência. Não promover à branch de desenvolvimento ou à instalação principal antes dos testes.
