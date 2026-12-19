//
//  AppToastModifier.swift
//  Goat
//
//  Created by Andre on 09/12/26.
//

import SwiftUI
import SimpleToast

/// Modificador reutilizável baseado em `SimpleToast` para exibir notificações de confirmação na interface.
struct AppToastModifier: ViewModifier {
    /// Texto da confirmação. Quando a notificação desaparece, o valor volta a `nil`.
    @Binding var message: String?

    /// Exibe o aviso no topo por três segundos e permite dispensá-lo com um toque.
    private let toastOptions = SimpleToastOptions(
        alignment: .top,
        hideAfter: 3,
        animation: .easeInOut,
        modifierType: .slide,
        dismissOnTap: true
    )

    /// Converte a presença de uma mensagem no vínculo de visibilidade usado pelo `SimpleToast`.
    private var isPresented: Binding<Bool> {
        Binding(
            get: { message != nil },
            set: { newValue in
                if !newValue {
                    message = nil
                }
            }
        )
    }

    /// Sobrepõe a confirmação ao conteúdo enquanto ``message`` tem valor.
    ///
    /// - Parameter content: Tela que recebe a notificação.
    /// - Returns: A tela com o aviso no topo, limitado a duas linhas de texto.
    func body(content: Content) -> some View {
        content
            .simpleToast(isPresented: isPresented, options: toastOptions) {
                if let message {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.white)
                            .font(.body)

                        Text(message)
                            .font(AppFonts.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.white)
                            .lineLimit(2)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.action)
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
            }
    }
}

extension View {
    /// Exibe um toast estilizado com `SimpleToast` sempre que `message` for diferente de `nil`.
    ///
    /// - Parameter message: Texto da confirmação, redefinido para `nil` após três segundos ou ao tocar no aviso.
    /// - Returns: A visualização com a confirmação sobreposta no topo.
    func appToast(message: Binding<String?>) -> some View {
        modifier(AppToastModifier(message: message))
    }
}
