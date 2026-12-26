//
//  CardMatchNotExist.swift
//  Goat
//
//  Created by Andre on 02/12/26.
//

import SwiftUI
/// Cartão exibido quando nenhuma partida corresponde aos filtros atuais.
///
/// Permite adicionar uma partida ou limpar uma busca sem resultados.
struct CardMatchNotExist: View {
    /// Título principal exibido no estado vazio.
    var cardTitle: String = ""
    /// Texto explicativo exibido abaixo do título.
    var cardDescription: String = ""
    /// Rótulo do botão de ação primária do cartão.
    var cardButtonName: String = ""
    /// Símbolo que identifica o motivo da lista vazia.
    var cardIcon: String = "basketball.fill"
    /// Símbolo da ação oferecida pelo cartão.
    var buttonIcon: String = "plus"
    /// Ação executada ao tocar no botão do cartão.
    var action: () -> Void
    /// Classe de tamanho usada para ajustar a largura do cartão e do botão.
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        VStack(spacing: isIpadLayout ? 20 : 16) {
            Image(systemName: cardIcon)
                .font(isIpadLayout ? AppFonts.largeTitle : AppFonts.title1)
                .foregroundStyle(Color.primary)

            Text(cardTitle)
                .font(isIpadLayout ? AppFonts.title1 : AppFonts.title2)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)

            Text(cardDescription)
                .font(AppFonts.subheadline)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)

            ComponentButton(textButton: cardButtonName, action: action, iconeButton: buttonIcon)
                .frame(maxWidth: isIpadLayout ? 280 : .infinity)
        }
        .padding(isIpadLayout ? 32 : 20)
        .frame(maxWidth: isIpadLayout ? 560 : .infinity)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .padding(.horizontal, isIpadLayout ? 32 : 16)
    }
}

#Preview {
    CardMatchNotExist(cardTitle: "Nenhuma partida Ativa", cardDescription: "As partidas em andamento aparecerão aqui. Crie uma partida para começar", cardButtonName: "Adicionar Partida", action:{
        print("Adicionou")
    })
}
