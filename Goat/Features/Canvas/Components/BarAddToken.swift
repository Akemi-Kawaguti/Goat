//
//  BarAddToken.swift
//  Goat
//
//  Created by Andre on 03/12/26.
//

import SwiftUI


/// Barra horizontal de botões para adicionar peças táticas de cada posição (``Positions``) à quadra.
///
/// Lista todas as posições do basquete com suas respectivas siglas de duas letras e aciona
/// ``onAddToken`` quando o usuário seleciona uma posição.
struct BarAddToken: View {
    /// ViewModel auxiliar usado para gerar as abreviações exibidas nos botões circulares.
    let canvasViewModel = CanvasViewModel()
    /// Closure chamada com a ``Positions`` escolhida ao tocar em um item da barra.
    let onAddToken: (Positions) -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    /// Diâmetro dos botões de posição, em pontos, conforme a largura disponível.
    private var circleSize: CGFloat {
        isIpadLayout ? 68 : 44
    }

    var body: some View {
        HStack(spacing: isIpadLayout ? 20 : 8) {
            ForEach(Positions.allCases, id: \.self) { position in
                Button {
                    onAddToken(position)
                } label: {
                    VStack(spacing: 4) {
                        Text("\(canvasViewModel.definePositionAbreviation(to: position.rawValue).uppercased())")
                            .font(isIpadLayout ? AppFonts.largeTitle : AppFonts.headline)
                            .foregroundStyle(Color.white)
                            .frame(width: circleSize, height: circleSize)
                            .background(Color.black)
                            .clipShape(Circle())

                        Text(position.rawValue.uppercased())
                            .font(AppFonts.caption)
                            .foregroundStyle(Color.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .frame(maxWidth: isIpadLayout ? nil : .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, isIpadLayout ? 12 : 6)
        .padding(.horizontal, isIpadLayout ? 16 : 4)
    }
}

