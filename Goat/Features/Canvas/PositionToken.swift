//
//  PositionToken.swift
//  Goat
//
//  Created by Andre on 03/12/26.
//

import SwiftUI

/// Peça tática circular arrastável que representa a posição de um atleta sobre a quadra.
///
/// Suporta movimentação livre por `DragGesture`, detecção de proximidade com a lixeira
/// para feedback visual de hover e animação de encolhimento/rotação ao ser descartada.
struct PositionToken: View {
    /// ViewModel auxiliar utilizado para derivar a sigla de duas letras da posição.
    let canvasViewModel = CanvasViewModel()
    /// Nome textual da posição do atleta (por exemplo, `"Armador"`).
    var position: String
    /// Coordenada atual do centro do token dentro do contêiner da quadra.
    @State var tokenLocation: CGPoint = CGPoint(x: 150, y: 150)
    /// Dimensões do contêiner da quadra usadas para manter o token dentro dos limites visíveis.
    var boundsSize: CGSize = .zero
    /// Indica se o token está sendo removido por uma limpeza global do quadro.
    var isDeleting: Bool = false
    /// Coordenada de destino da boca da lixeira para detecção de colisão e animação de descarte.
    var trashLocation: CGPoint = .zero
    /// Callback disparado quando o token entra ou sai do raio de proximidade da lixeira.
    var onHoverTrashChanged: (Bool) -> Void = { _ in }
    /// Callback executado ao concluir a animação de descarte do token na lixeira.
    var onDelete: () -> Void = {}

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    /// Registra a entrada na área de descarte para avisar a lixeira apenas nas mudanças de estado.
    @State private var isHoveringTrash = false
    /// Mantém a peça em animação até a conclusão do descarte individual.
    @State private var isDeletingSelf = false

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    /// Diâmetro da peça usado para manter a circunferência dentro da quadra após o arraste.
    private var tokenSize: CGFloat {
        isIpadLayout ? 64 : 46
    }

    /// Distância máxima, em pontos, entre o local do gesto e a abertura da lixeira para aceitar o descarte.
    private let trashProximityRadius: CGFloat = 80

    /// Bloqueia novos gestos durante o descarte individual ou a limpeza coletiva.
    private var isBeingDeleted: Bool {
        isDeleting || isDeletingSelf
    }

    /// Verifica se o gesto está na área de descarte da peça.
    ///
    /// - Parameter point: Posição do gesto no mesmo espaço de coordenadas de ``trashLocation``.
    private func isNearTrash(_ point: CGPoint) -> Bool {
        hypot(point.x - trashLocation.x, point.y - trashLocation.y) <= trashProximityRadius
    }

    var body: some View {
        Text("\(canvasViewModel.definePositionAbreviation(to: position).uppercased())")
            .font(isIpadLayout ? AppFonts.largeTitle : AppFonts.headline)
            .foregroundStyle(Color.white)
            .frame(width: tokenSize, height: tokenSize)
            .background(Color.black)
            .clipShape(Circle())
            .scaleEffect(isBeingDeleted ? 0.1 : (isHoveringTrash ? 0.8 : 1.0))
            .rotationEffect(.degrees(isBeingDeleted ? 180 : 0))
            .opacity(isBeingDeleted ? 0.15 : 1.0)
            .position(isBeingDeleted ? trashLocation : tokenLocation)
            .allowsHitTesting(!isBeingDeleted)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        tokenLocation = value.location

                        let nearTrash = isNearTrash(value.location)
                        if nearTrash != isHoveringTrash {
                            withAnimation(.spring(response: 0.22, dampingFraction: 0.65)) {
                                isHoveringTrash = nearTrash
                            }
                            onHoverTrashChanged(nearTrash)
                        }
                    }
                    .onEnded { value in
                        if isNearTrash(value.location) {
                            isHoveringTrash = false
                            withAnimation(.easeIn(duration: 0.22), completionCriteria: .logicallyComplete) {
                                isDeletingSelf = true
                            } completion: {
                                onDelete()
                            }
                            return
                        }

                        if isHoveringTrash {
                            isHoveringTrash = false
                            onHoverTrashChanged(false)
                        }

                        if boundsSize.width > tokenSize, boundsSize.height > tokenSize {
                            let radius = tokenSize / 2
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                                tokenLocation = CGPoint(
                                    x: min(max(tokenLocation.x, radius), boundsSize.width - radius),
                                    y: min(max(tokenLocation.y, radius), boundsSize.height - radius)
                                )
                            }
                        }
                    }
            )
    }
}
