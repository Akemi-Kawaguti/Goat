//
//  ButtonComponent.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 29/11/26.
//

import SwiftUI

/// Um botão padronizado para ações principais e seletores do aplicativo.
///
/// `ComponentButton` ocupa toda a largura disponível do contêiner com altura mínima
/// de 44 pontos, garantindo uma boa área de toque. Ele suporta localização automática
/// via `LocalizedStringKey`, ícone opcional do SF Symbols e variações visuais definidas
/// por ``ButtonColor``.
///
/// ### Exemplos de uso
///
/// Botão de ação primária com configuração padrão (``ButtonColor/action``):
/// ```swift
/// ComponentButton(textButton: "Criar Partida") {
///     criarPartida()
/// }
/// ```
///
/// Botão no estilo seletor com ícone:
/// ```swift
/// ComponentButton(
///     textButton: "Adicionar",
///     action: { print("Item adicionado") },
///     iconeButton: "plus",
///     buttonColor: .selector
/// )
/// ```
///
/// ## Topics
///
/// ### Configuração
/// - ``textButton``
/// - ``iconeButton``
/// - ``buttonColor``
/// - ``action``
///
/// ### Estilos
/// - ``ButtonColor``
struct ComponentButton: View {
    
    /// Estilos visuais disponíveis para o ``ComponentButton``.
    enum ButtonColor {
        /// Estilo de destaque para ações primárias da tela (fundo `Color.action` e conteúdo branco).
        case action
        /// Estilo secundário para ações de seleção ou adição complementar (fundo `Color.selection` e conteúdo `Color.action`).
        case selector

        /// Cor de fundo do botão.
        var color: Color {
            switch self {
            case .action: Color.action
            case .selector: Color.selection
            }
        }

        /// Cor aplicada ao texto e ao ícone do botão.
        var contentColor: Color {
            switch self {
            case .action: Color.white
            case .selector: Color.action
            }
        }
    }

    /// Título exibido dentro do botão (suporta chaves de localização). O padrão é `"Continuar"`.
    var textButton: String = "Continuar"
    
    /// Closure executada quando o usuário toca no botão.
    let action: () -> Void
    
    /// Nome de um SF Symbol exibido à esquerda do texto (ex.: `"plus"`). Quando `nil`, nenhum ícone é exibido.
    var iconeButton: String? = nil
    
    /// Estilo de cor aplicado ao fundo e ao conteúdo do botão. O padrão é ``ButtonColor/action``.
    var buttonColor: ButtonColor = .action

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let iconeButton {
                    Image(systemName: iconeButton)
                }
                Text(LocalizedStringKey(textButton))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .font(AppFonts.headline)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
            .foregroundStyle(buttonColor.contentColor)
            .background(buttonColor.color)
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ComponentButton(action: {})

        ComponentButton(
            textButton: "Adicionar",
            action: {},
            iconeButton: "plus",
            buttonColor: .selector
        )
    }
    .padding()
}
