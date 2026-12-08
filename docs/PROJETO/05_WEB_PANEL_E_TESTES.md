# RO3Emu — sincronizacao upstream e teste do painel web (30/10/2026)

## Estado confirmado no GitHub

- Upstream: aethai/ro3emu-server, main = 7cf31d446d957c9355dc5e9a85910c3faf3624f7.
- Fork: riquepaschoalleto/ro3emu-server, main atualizado por fast-forward ao mesmo SHA (365 commits integrados).
- Testes: dev/ro3-stabilization recebeu o upstream pela PR #2, merge b3303c6f703b357665b8db3d5ae0a9ca18c34baf.
- Os cinco documentos de docs/PROJETO foram preservados sem conflitos.
- O GitHub foi atualizado. **Nenhuma compilacao, exportacao de imagens, migracao do banco nem sessao in-game foi feita no PC do usuario por esta operacao remota.**

## O que ja vem no codigo sincronizado

1. RO3Emu v1.0.23 e commits posteriores, com correcoes de ataque normal/Archer ASPD, projeteis, auto-batalha, PvP, GM, dungeons, War of Emperium, equipamentos e outros sistemas.
2. Projeto src/Ro3Emu.Panel, compilado automaticamente como referencia de src/Ro3Emu.Server. Portal publico, rankings, noticias, itens, monstros, mapas; conta do jogador e ficha do personagem; dashboard, contas, bans, correio, codigos, console GM, noticias, avisos e log da economia para administradores.
3. Projeto src/Ro3Emu.DataExport: icones de itens e cartas, monstros, classes, skills e imagens dos mapas. A exportacao gera icons/ na pasta data/ escolhida, normalmente ~2.500 PNGs. O servidor nao precisa de arquivos de imagens no GitHub.
4. Novo src/Ro3Emu.Launcher (nao obrigatorio para o teste via RO3Emu.exe). O gerenciador de linha de comando e o painel web funcionam independentemente do launcher grafico.

Consulte docs/guide/panel.md para a documentacao original do painel e docs/guide/gm-panel.md para as operacoes do GM.

## Separacao no Windows

Pastas documentadas (o script **verifica a existencia**, nao as cria nem copia jogos):

- Codigo existente: D:\PROJETOS\RO3\RO3Emu-Codigo
- Cliente de teste: D:\PROJETOS\RO3\ROO_PC-TESTE
- Dados e personagens de teste: D:\PROJETOS\RO3\RO3Emu-TESTE
- Preservar: D:\PROJETOS\RO3\ROO_PC e D:\PROJETOS\RO3\RO3Emu

**Nao iniciar sem confirmar que o cliente de teste e o home de teste existem.** O gerenciador modifica DLLs do cliente escolhido para conectar ao RO3Emu, e o servidor pode migrar o banco escolhido. Por isso o iniciador nao aceita os caminhos principais e cria um backup do banco de teste antes de iniciar.

Portas **exclusivas da sessao de teste**: jogo HTTP 5390, micro 20001, game 33102 e painel 5391. Para uso local o endereco e http://127.0.0.1:5391. Na instalacao principal o painel pode usar a porta padrao 5381, se for ativado com codigo atualizado.

## Iniciador preparado

O arquivo scripts/INICIAR_RO3_TESTE_WEB.ps1:

1. Verifica cliente de TESTE, banco/pasta de TESTE, processos que precisam estar encerrados, SDK .NET 10 e arvore Git sem alteracoes locais.
2. Faz git fetch e merge --ff-only da branch dev/ro3-stabilization, sem usar force/reset.
3. Confirma a presenca do commit upstream 7cf31d44 no historico.
4. Faz copia do arquivo data/ro3emu.db do TESTE (se existir) para backups-before-upstream/.
5. Compila os quatro projetos do gerenciador via dotnet build Release, com ClientManaged do cliente de TESTE. A referencia a Ro3Emu.Panel compila o painel web; Ro3Emu.Setup referencia Ro3Emu.DataExport.
6. Pede a **conta de login**, nao o nome do personagem, para fornecer Ro3Emu__GmAccounts__0 ao processo. Sem esta lista explicita, GM aberto no jogo local nao garante acesso ao painel de administracao.
7. Executa RO3Emu.exe start --client <CLIENTE_TESTE> --home <DADOS_TESTE> com portas separadas. Como --no-icons nao foi passado, o gerenciador exporta as imagens do proprio cliente se estiverem faltando.

### Primeiro uso: trazer o iniciador para o Windows

No PowerShell, se o codigo ja estiver clonado no caminho documentado:

    $repo = 'D:\PROJETOS\RO3\RO3Emu-Codigo'
    git -C $repo fetch origin
    if ($LASTEXITCODE -ne 0) { throw 'git fetch falhou' }
    git -C $repo switch dev/ro3-stabilization
    if ($LASTEXITCODE -ne 0) { throw 'Nao foi possivel selecionar dev/ro3-stabilization' }
    git -C $repo pull --ff-only origin dev/ro3-stabilization
    if ($LASTEXITCODE -ne 0) { throw 'git pull falhou' }
    powershell -ExecutionPolicy Bypass -File "$repo\scripts\INICIAR_RO3_TESTE_WEB.ps1"

**Se a branch so existir no remoto** e o git switch falhar, use git switch --track origin/dev/ro3-stabilization, depois repita o pull (sem force/reset).

Nas proximas execucoes, basta iniciar o script PowerShell. O script nao baixa novamente os ~22,6 GB do jogo. Nao abre portas publicas e nao modifica a instalacao principal.

## O que validar no computador (ainda pendente)

- O comando de build conclui com sucesso (.NET 10 SDK presente).
- RO3Emu inicia com os diretórios de teste, abre o cliente e conecta.
- Painel abre em http://127.0.0.1:5391, mostra pagina publica e permite login com a conta de jogo.
- Login GM aparece com paginas administrativas; conta precisa ser **conta**, nao apelido do char.
- Exportacao de icones: D:\PROJETOS\RO3\RO3Emu-TESTE\data\icons\ com items/, monsters/, classes/, maps/, skills/; imagens aparecem nos bancos e nas fichas.
- Personagem e banco permanecem na pasta de teste. Nao ha migracao ou exclusao de dados principais.
- Regressoes: ataque [1] e spam de animacao; Rajada [4], projeteis e dano por hit; cooldowns; funcionalidades e pontos da arvore de skills; auto-batalha; scripts do painel GM.
- Conferir log de inicio e SHA do codigo compilado antes de declarar correcao.

Nao considerar nenhum item acima validado apenas pela sincronizacao no GitHub.

## PT-BR e tema claro/escuro — implementação de 31/10/2026

**Estado:** recursos publicados na branch de desenvolvimento, ainda não compilados nem validados no Windows do usuário.

- `www/locale-ptbr.js`: catálogo de 448 entradas PT-BR separado dos textos originais do upstream em inglês.
- `www/preferences.js`: português brasileiro como padrão, English como opção, preferências `ro3p-language` e `ro3p-theme` salvas no navegador e tradução de textos, placeholders, títulos e rótulos de acessibilidade.
- `www/preferences.css`: tema escuro, cores e contraste em cartões, campos, botões e navegação. Tema claro original preservado.
- `www/index.html`: seletor de idioma e botão Claro/Escuro no canto superior direito.
- `www/app.css`: barra superior responsiva ao espaço dos novos controles.
- `www/app.js`: formatação de números pelo idioma escolhido.
- Conteúdo arbitrário do jogo/servidor e frases novas do upstream podem continuar em inglês; verificar visualmente e complementar o catálogo conforme necessário.
- Nenhuma alteração em banco, personagens, jogo, APIs ou lógica do servidor.

**Validação ainda pendente:** parar apenas a sessão de TESTE atual, atualizar `dev/ro3-stabilization` localmente, executar `scripts/INICIAR_RO3_TESTE_WEB.ps1` conforme instruções acima, recompilar e acessar `http://127.0.0.1:5391`. Testar menus públicos e nove áreas GM, tradução, campos dinâmicos, alternância claro/escuro, preferências após F5 e layout móvel. Não substituir a instalação principal.

**Evidência já obtida:** arquivos presentes no GitHub, dependências conectadas e sintaxe dos JavaScript alterados verificada. Build .NET e validação visual ainda não realizados.

### Ajuste de cabeçalho responsivo — 31/10/2026

- Relato visual do usuário: seletores de idioma e tema sobrepunham os links do menu, escondendo Mapas/Admin na barra superior.
- Causa identificada no CSS: o cabeçalho estava limitado a 1200 px de conteúdo útil, porém mantinha oito links, as preferências e a conta na mesma linha, sem espaço suficiente.
- Correção publicada em `src/Ro3Emu.Panel/www/preferences.css`: cabeçalho com largura disponível em desktop; entre 1151 e 1599 px as preferências e a conta passam à primeira linha e **todos os links do menu ficam visíveis na segunda**; em telas até 1150 px mantém-se o menu móvel recolhível.
- O ajuste foi checado com teste geométrico de layout em navegador Chromium num protótipo de cabeçalho nas larguras 1151, 1302, 1536, 1600 e 1920 px, sem sobreposição. **Ainda requer atualização local do script e confirmação no painel real**, pois o teste visual não ocorreu na instância do Windows do usuário.
- O painel rodando no Windows só terá a correção após nova execução da compilação de TESTE; não basta atualizar a página do build antigo. Preservar a instalação principal.

### Correção definitiva: preferências no rodapé — 31/10/2026

- Pedido do usuário: restaurar exatamente a geometria e o posicionamento originais do menu superior e transferir Idioma e Tema para o rodapé, sem encobrir logotipo ou aviso.
- `src/Ro3Emu.Panel/www/index.html`: o bloco `display-controls` foi movido do header para o footer, depois de `foot-text`; o logotipo e o aviso existentes permanecem inalterados.
- `src/Ro3Emu.Panel/www/app.css`: breakpoints originais do menu restaurados (860/861 px).
- `src/Ro3Emu.Panel/www/preferences.css`: retiradas as regras que alteravam o cabeçalho; o rodapé usa três colunas em telas largas e empilha os elementos abaixo de 1001 px.
- `src/Ro3Emu.Panel/www/preferences.js` não foi modificado; controles mantêm os IDs originais e as preferências salvas.
- Verificação estática após publicação: oito links da navegação mantidos, controles exclusivamente no rodapé, breakpoints originais restaurados e nenhuma regra extra de geometria do header em `preferences.css`.
- **Pendente:** atualizar e executar a compilação na instalação de TESTE do Windows e conferir o resultado visual. A instalação principal não foi modificada.

## Integracao upstream PR 358 (03/11/2026)

Base oficial: 945ba9475ac5e97ebce3a07c3eb1f3e1adf9890e. Integracao preparada em branch auxiliar, preservando a documentacao, o script de teste e a traducao PT-BR/English (599 entradas). O painel usa o tema nativo do upstream; o seletor de idioma e o botao de tema ficam no rodape. O sistema de tema personalizado anterior foi retirado.

Nao houve compilacao .NET ou teste no Windows nesta operacao remota. Validar combate basico, Rajada de Flechas, cooldown grafico, auto-battle, login, 2FA, banco de teste e novos menus antes de usar a versao principal. Manter intocados cliente e dados principais.

## Integração upstream #642 — 28/11/2026

Esta revisão incorpora o código oficial `d3dd975413458e0758946e2dc9b0a3c960a9c2bc` preservando a camada de idioma (PT-BR/English), botão do tema oficial no rodapé, script isolado e os registros históricos. `src/Ro3Emu.Panel/www/app.js` e `index.html` não receberam alterações novas no upstream desde #358; os arquivos de páginas e recursos oficiais continuam os da base #642.

**Novo requisito:** SDK **.NET 11.0.100** para compilar o código, mantendo binário `net10.0`. A release v1.0.37 exige uma migração para schema SQLite 5. O script de TESTE faz cópia pre-migração do conjunto DB/WAL/SHM com os processos parados; não substitui nem migra o banco principal. Executar `powershell -NoProfile -ExecutionPolicy Bypass -File "D:\PROJETOS\RO3\RO3Emu-Codigo\scripts\INICIAR_RO3_TESTE_WEB.ps1" -Branch integration/upstream-642-20261128` para validar a integração isolada (sem executar com pastas principais).

**Estado da validação:** merge feito no GitHub; build, CI do fork, inicialização real, tradução/UI, migração e combate na instalação de teste ainda não foram confirmados. Não declarar pronto para produção antes desses resultados.

## Painel e testes — estado atual 08/12/2026

A integração até #958 está na branch `integration/upstream-732-20261129`. O usuário relatou sucesso geral após a compilação/inicialização, mas não apresentou verificação individual das páginas, idioma, tema, login GM ou ícones. Preservar personalização PT-BR e preferências no rodapé. O comando atual usa SDK .NET 11 e verifica o ancestral 6bb72e23. O novo modo `-SomenteValidar` compila o painel como dependência do servidor e executa as suítes automatizadas de servidor e setup com fixtures; não inicia o painel real nem substitui sua validação manual. Instruções anteriores de branch e SDK são históricas.
