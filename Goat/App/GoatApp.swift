//
//  GoatApp.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 03/12/26.
//

import SwiftUI
import SwiftData
import TipKit

/// Inicializa o TipKit e disponibiliza o contêiner do SwiftData para toda a janela.
///
/// A janela apresenta ``SplashView`` antes de abrir ``ContentView``. O mesmo
/// contêiner reúne times, divisões, atletas, partidas e estatísticas individuais
/// para que as quatro abas compartilhem os registros.
@main
struct MyApp: App {
    /// Mantém o vídeo de abertura na tela até a conclusão de ``SplashView``.
    @State private var showSplash = true

    /// Configura a exibição imediata das dicas elegíveis e preserva o histórico entre sessões.
    ///
    /// Se o TipKit não puder ser configurado, o aplicativo continua a inicialização.
    init() {
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView {
                        withAnimation(.easeOut(duration: 0.4)) {
                            showSplash = false
                        }
                    }
                    .transition(.opacity)
                } else {
                    ContentView()
                        .tipImageStyle(.primary)
                        .transition(.opacity)
                        .dismissKeyboardOnTap()
                }
            }
        }
        .modelContainer(for: [
            Athlete.self,
            AthleteMatches.self,
            Division.self,
            Matches.self,
            Team.self
        ])
    }
}
