//
//  Tips.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 27/11/26.
//
import TipKit

/// Indica o atalho de ``SelectedMatchView`` para a prancheta tática em ``DrawingCanvasView``.
struct CourtTip: Tip{
    var title: Text = Text("Quadra tática")
    var message: Text? = Text("Toque no botão para ter acesso a quadra")
    var image: Image? = Image(systemName: "sportscourt.circle")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Indica o botão de ``TeamsScreen`` que abre ``AddTeamSheet`` para cadastrar um time.
struct TeamsButtonTip: Tip{
    var title: Text = Text("Adicionar Time")
    var message: Text? = Text("Toque no botão para adicionar um time")
    var image: Image? = Image(systemName: "person.3.fill")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Apresenta o menu de ordenação de ``TeamsScreen`` antes da dica de cadastro.
struct TeamsOrderTip: Tip{
    var title: Text = Text("Ordenar Times")
    var message: Text? = Text("Toque no botão para ordenar times")
    var image: Image? = Image(systemName: "arrow.up.arrow.down")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Apresenta o menu de ``Partida`` que ordena os jogos e filtra a lista por time.
struct PartidasOrderFilterTip: Tip{
    var title: Text = Text("Ordenar e filtrar partidas")
    var message: Text? = Text("Toque no botão para ordenar e filtrar os times")
    var image: Image? = Image(systemName: "line.3.horizontal.decrease")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Indica o botão de ``Partida`` que abre ``CriarPartida`` para agendar um jogo.
struct PartidasButtonTip: Tip{
    var title: Text = Text("Adicionar Partida")
    var message: Text? = Text("Toque no botão para adicionar partida")
    var image: Image? = Image(systemName: "flag.2.crossed.fill")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Explica como alternar entre jogos futuros e encerrados no seletor de ``Partida``.
struct PartidasPickerStatusTip:Tip{
    var title: Text = Text("Filtrar Status")
    var message: Text? = Text("Aqui você vê as partidas que irão acontecer e as que já aconteceram")
    var image: Image? = Image(systemName: "flag.pattern.checkered")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Apresenta os controles de ordenação e filtragem da tabela de ``AthleteView``.
struct AtletasOrderFilterTip: Tip{
    var title: Text = Text("Ordenar e filtrar atletas")
    var message: Text? = Text("Toque no botão para ordenar e filtrar os atletas")
    var image: Image? = Image(systemName: "line.3.horizontal.decrease")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Indica o botão de ``AthleteView`` que abre o formulário ``SheetAddAthlete``.
struct AtletasButtonTip: Tip{
    var title: Text = Text("Adicionar atletas")
    var message: Text? = Text("Toque no botão para adicionar atletas")
    var image: Image? = Image(systemName: "person.fill")
    
    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Orienta a escolha de uma posição em ``BarAddToken`` mesmo com a quadra vazia.
///
/// Ao adicionar uma peça, ``DrawingCanvasView`` encerra esta dica e libera ``CanvasQuadraRemoverTip``.
struct CanvasQuadraTip: Tip {
    var title: Text = Text("Adicionar atletas à quadra")
    var message: Text? = Text("Toque em uma posição para adicionar um atleta à quadra.")
    var image: Image? = Image(systemName: "person.fill")

    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}

/// Explica como arrastar uma peça para a lixeira ou tocar no botão para remover todas.
///
/// A dica só aparece quando há peças na quadra e ``CanvasQuadraTip`` já terminou.
struct CanvasQuadraRemoverTip: Tip {
    var title: Text = Text("Remover atletas")
    var message: Text? = Text("Arraste um atleta até a lixeira para removê-lo ou toque nela para remover todos.")
    var image: Image? = Image(systemName: "trash.fill")

    var options: [any TipOption] {
        Tip.MaxDisplayCount(1)
    }
}
