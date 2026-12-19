//
//  DrawingCanvasView.swift
//  Goat
//
//  Created by Andre on 03/12/26.
//

import PencilKit
import SwiftUI
import TipKit

/// Tela da prancheta tática interativa que combina desenho livre com peças móveis de jogadores.
///
/// Renderiza a imagem da quadra adaptada ao esquema de cores claro/escuro, sobrepõe a área de
/// desenho do PencilKit (``CanvasView``), gerencia peças arrastáveis (``PositionToken``) e oferece
/// barra inferior para adição (``BarAddToken``) e exclusão animada (``AnimatedTrashIcon``).
struct DrawingCanvasView: View {
    /// ViewModel responsável pelos tokens posicionados na quadra e estados da lixeira.
    @State private var viewModel = CanvasViewModel()
    
    /// Apresenta a dica de adição antes da dica de remoção, que exige uma peça em quadra.
    @State private var tips = TipGroup(.ordered) {
        CanvasCourtTip()
        CanvasCourtRemoveTip()
    }
    
    /// Instância subjacente do `PKCanvasView` para captura dos traços.
    @State private var canvasView = PKCanvasView()
    /// No iPhone, a barra superior mantém as abas livres mesmo em paisagem.
    private var usesTopToolbar: Bool { UIDevice.current.userInterfaceIdiom == .phone }
    /// Dimensão atual da área da quadra para posicionar novos tokens de forma responsiva.
    @State private var courtSize: CGSize = .zero
    /// Esquema de cores atual do sistema para alternar entre quadra clara e escura.
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    /// Indica se a largura disponível permite ampliar os controles e espaçamentos da prancheta.
    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack(spacing: isIpadLayout ? 12 : 8) {
                if usesTopToolbar {
                    CanvasToolbar(canvas: canvasView)
                }

                ZStack {
                    Image(colorScheme == .light ? .court : .blackCourt)
                        .resizable()
                        .scaledToFit()
                        .overlay {
                            CanvasView(canvasView: $canvasView, showToolPicker: !usesTopToolbar)
                        }
                        .clipped()

                    ZStack {
                        ForEach(viewModel.tokens) { token in
                            PositionToken(
                                position: token.position.rawValue,
                                tokenLocation: CGPoint(
                                    x: max(courtSize.width / 2, 40),
                                    y: max(courtSize.height / 2, 40)
                                ),
                                boundsSize: courtSize,
                                isDeleting: viewModel.isDeleting,
                                trashLocation: viewModel.trashMouthLocation,
                                onHoverTrashChanged: viewModel.setTrashOpen,
                                onDelete: {
                                    (tips.currentTip as? CanvasCourtRemoveTip)?.invalidate(reason: .actionPerformed)
                                    viewModel.deleteToken(token)
                                }
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onGeometryChange(for: CGRect.self) { proxy in
                        proxy.frame(in: .named("canvasSpace"))
                    } action: { newFrame in
                        viewModel.tokensContainerOrigin = newFrame.origin
                        courtSize = newFrame.size
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .zIndex(1)

                HStack(spacing: isIpadLayout ? 16 : 8) {
                    if isIpadLayout {
                        Spacer()
                    }
                    BarAddToken { position in
                        viewModel.addToken(position)
                        (tips.currentTip as? CanvasCourtTip)?.invalidate(reason: .actionPerformed)
                    }
                    .popoverTip(tips.currentTip as? CanvasCourtTip, arrowEdge: .bottom)

                    if isIpadLayout {
                        Spacer()
                    }
                    
                    Button {
                        if !viewModel.tokens.isEmpty {
                            (tips.currentTip as? CanvasCourtRemoveTip)?.invalidate(reason: .actionPerformed)
                        }
                        viewModel.clearTokens()
                    } label: {
                        AnimatedTrashIcon(
                            isOpen: viewModel.isTrashOpen,
                            isBouncing: viewModel.isTrashBouncing
                        )
                        .frame(
                            width: isIpadLayout ? 68 : 48,
                            height: isIpadLayout ? 68 : 48
                        )
                    }
                    .glassEffect()
                    .popoverTip(
                        viewModel.tokens.isEmpty ? nil : tips.currentTip as? CanvasCourtRemoveTip,
                        arrowEdge: .bottom
                    )
                    .onGeometryChange(for: CGPoint.self) { proxy in
                        let frame = proxy.frame(in: .named("canvasSpace"))
                        return CGPoint(x: frame.midX, y: frame.midY)
                    } action: { newCenter in
                        viewModel.trashButtonCenter = newCenter
                    }
                }
                .padding(.horizontal, isIpadLayout ? 32 : 12)
                .padding(.bottom, isIpadLayout ? 24 : 12)
            }
        }
        .coordinateSpace(.named("canvasSpace"))
    }
}

#Preview {
    DrawingCanvasView()
}
