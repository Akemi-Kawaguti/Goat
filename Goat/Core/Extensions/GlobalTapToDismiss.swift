//
//  GlobalTapToDismiss.swift
//  Goat
//
//  Created by João Cláudio dos Santos Souza on 16/12/26.
//
//  Credits to Júlio Sampaio
//

import SwiftUI
import UIKit

/// Instala na janela um reconhecedor de toques para dispensar o teclado.
///
/// O modificador `dismissKeyboardOnTap()` adiciona esta estrutura ao fundo
/// da interface SwiftUI. A view do UIKit dá acesso à janela, onde o
/// ``Coordinator`` filtra os toques e solicita o encerramento da edição.
///
/// - Important: O gesto pode reconhecer toques em toda a janela, inclusive
///   fora dos limites da view que recebe o modificador.
struct GlobalTapToDismiss: UIViewRepresentable {
    
    /// Cria a view de apoio e agenda a instalação do gesto na fila principal.
    ///
    /// Se a view ainda estiver sem janela quando o bloco executar, a ação será ignorada.
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        
        DispatchQueue.main.async {
            if let window = view.window {
                let tapRecognizer = UITapGestureRecognizer(
                    target: context.coordinator,
                    action: #selector(Coordinator.handleTap)
                )

                tapRecognizer.cancelsTouchesInView = false
                tapRecognizer.delegate = context.coordinator
                window.addGestureRecognizer(tapRecognizer)
            }
        }
        return view
    }
    
    /// Recebe as atualizações do SwiftUI sem alterar a configuração do gesto.
    func updateUIView(_ uiView: UIView, context: Context) {}
    
    /// Cria o coordenador que filtra os toques e responde ao gesto.
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    /// Decide quais toques o reconhecedor recebe e trata os gestos reconhecidos.
    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        
        /// Solicita que o primeiro respondente abra mão do foco de edição.
        ///
        /// O destinatário `nil` permite que o UIKit encaminhe a ação pela cadeia
        /// de respondentes, começando pelo componente que está com o foco.
        @objc func handleTap() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        
        /// Ignora toques recebidos diretamente por campos e áreas de texto.
        ///
        /// - Returns: `false` se a view for uma instância de `UITextField` ou
        /// `UITextView`, e `true` nos demais casos.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            let isTextField = touch.view is UITextField || touch.view is UITextView
            return !isTextField
        }
    }
}

extension View {
    
    /// Habilita o fechamento automático do teclado ao tocar
    /// fora dos campos de edição de texto.
    ///
    /// O reconhecedor de gestos é registrado na janela que contém
    /// a interface, permitindo que as telas que compartilham essa
    /// janela utilizem o mesmo comportamento.
    ///
    /// ## Exemplo de uso
    ///
    /// ```swift
    /// @main
    /// struct GoatApp: App {
    ///     var body: some Scene {
    ///         WindowGroup {
    ///             ContentView()
    ///                 .dismissKeyboardOnTap()
    ///         }
    ///     }
    /// }
    /// ```
    ///
    /// - Important: Aplique este modificador uma única vez
    ///   na view raiz de cada janela do aplicativo.
    ///
    /// - Warning: A aplicação repetida do modificador pode
    ///   registrar múltiplos reconhecedores na mesma janela.
    func dismissKeyboardOnTap() -> some View {
        self.background(GlobalTapToDismiss())
    }
}

