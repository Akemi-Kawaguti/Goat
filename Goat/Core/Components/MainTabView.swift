//
//  components.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 27/11/26.
//

import SwiftData
import SwiftUI

/// Navegação principal de Times, Partidas, Atletas e Quadro.
///
/// No iPhone e em janelas compactas do iPad, cada aba exibe ícone e título.
/// No iPad com largura regular, a barra superior exibe apenas os títulos.
/// A mesma hierarquia de abas mantém a seleção ao redimensionar a janela.
struct MainTabView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        TabView {
            Tab {
                TeamsScreen()
                    .tint(.accentColor)
            } label: {
                tabLabel("Times", systemImage: "basketball.fill")
            }

            Tab {
                Match()
                    .tint(.accentColor)
            } label: {
                tabLabel("Partidas", systemImage: "trophy.fill")
            }

            Tab {
                AthleteView()
                    .tint(.accentColor)
            } label: {
                tabLabel("Atletas", systemImage: "person.2.fill")
            }

            Tab {
                DrawingCanvasView()
                    .tint(.accentColor)
            } label: {
                tabLabel("Quadro", systemImage: "sportscourt.fill")
            }
        }
        .tint(.action)
    }

    @ViewBuilder
    private func tabLabel(_ title: LocalizedStringKey, systemImage: String) -> some View {
        if UIDevice.current.userInterfaceIdiom == .pad && horizontalSizeClass == .regular {
            Text(title)
        } else {
            Label(title, systemImage: systemImage)
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(previewContainer)
}
