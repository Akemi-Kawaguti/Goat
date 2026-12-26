# ``Goat``

Aplicativo de gestão esportiva para equipes de basquete, acompanhamento estatístico de partidas, controle de divisões e prancheta tática interativa.

## Overview

Na abertura, ``MyApp`` configura o TipKit, cria o contêiner do SwiftData e exibe ``SplashView``. Quando a apresentação termina, ``ContentView`` abre as quatro abas de ``MainTabView``.

Em **Times**, cada ``Team`` reúne divisões e atletas. Em **Partidas**, ``CreateMatch`` usa o time e a categoria escolhidos para limitar as opções de divisão. Durante o jogo, ``SelectedMatchView`` procura um registro de ``AthleteMatches`` para o atleta e a partida selecionados. Se o registro ainda não existe, a tela cria um com as estatísticas vazias.

Em **Atletas**, ``TableAthleteViewModel/calculateStatistics(athleteMatches:)`` calcula a média de cada fundamento por atleta. O divisor inclui todos os registros recebidos para aquele atleta, mesmo quando um fundamento está ausente em algum deles.

A aba **Quadro** e o atalho na tela da partida abrem ``DrawingCanvasView``. Os traços ficam no PencilKit e as peças de posição ficam em ``CanvasViewModel``. Remover uma peça da quadra não exclui o cadastro do atleta.

## Topics

### Inicialização e navegação

- ``MyApp``
- ``ContentView``
- ``MainTabView``
- ``SplashView``
- ``SplashVideoPlayer``
- ``PlayerUIView``

### Modelos de Dados (SwiftData)

- ``Team``
- ``Division``
- ``Athlete``
- ``Matches``
- ``AthleteMatches``

### Enumerações de Domínio

- ``Positions``
- ``Skills``
- ``DivisionsName``
- ``CategoryName``
- ``Status``

### Serviços de Persistência

- ``TeamService``
- ``DivisionServices``
- ``AthleteServices``
- ``MatchesService``

### Tipografia e componentes reutilizáveis

- ``AppFonts``
- ``ComponentButton``
- ``CustomPicker``
- ``CustomPickerOptional``
- ``FilterButtonLabel``
- ``AppToastModifier``
- ``SwiftUICore/View/appToast(message:)``
- ``SwiftUICore/View/appAlert(_:isPresented:presenting:actions:message:)``
- ``BannerTeam``
- ``GridScreen``
- ``SheetAddAthlete``
- ``SheetAddAthleteViewModel``

### Times e Divisões

- ``TeamsScreen``
- ``TeamsViewModel``
- ``TeamCard``
- ``AddTeamSheet``
- ``AddTeamViewModel``
- ``EditTeamSheet``
- ``EditTeamViewModel``
- ``DivisionView``
- ``DivisionViewModel``
- ``SubCard``
- ``SheetDivision``
- ``SheetDivisionViewModel``
- ``SelectedDivisionScreen``
- ``SelectedDivisionViewModel``
- ``AthleteCard``

### Partidas e Coleta de Estatísticas

- ``Match``
- ``SearchBarView``
- ``CardMatch``
- ``returnDate(in:)``
- ``CardMatchNotExist``
- ``CreateMatch``
- ``SelectedMatchView``
- ``AthletePicker``
- ``SkillSelector``

### Atletas e Desempenho

- ``AthleteView``
- ``AthleteViewModel``
- ``SelectTeamButton``
- ``TableAthlete``
- ``TableAthleteViewModel``

### Quadro Tático (Canvas)

- ``DrawingCanvasView``
- ``CanvasView``
- ``CanvasToolbar``
- ``CanvasViewModel``
- ``CourtToken``
- ``PositionToken``
- ``BarAddToken``
- ``AnimatedTrashIcon``

### Dicas do TipKit

- ``TeamsOrderTip``
- ``TeamsButtonTip``
- ``MatchOrderFilterTip``
- ``MatchButtonTip``
- ``MatchPickerStatusTip``
- ``CourtTip``
- ``AthletesOrderFilterTip``
- ``AthletesButtonTip``
- ``CanvasCourtTip``
- ``CanvasCourtRemoveTip``

### Pré-visualizações e testes

- <doc:PreviewsETestes>
- ``PreviewData``
- ``previewContainer``
