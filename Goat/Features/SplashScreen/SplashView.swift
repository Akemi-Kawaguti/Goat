//
//  SplashView.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 08/12/26.
//

import SwiftUI
import AVFoundation

/// Exibe a animação de abertura do Goat de acordo com a aparência do sistema.
struct SplashView: View {
    @Environment(\.colorScheme) private var colorScheme
    /// Ação que libera a tela principal quando a animação termina ou o vídeo está ausente.
    var onFinish: () -> Void

    /// Nome do vídeo para a aparência atual. A troca de aparência reinicia a reprodução.
    private var videoName: String {
        colorScheme == .dark ? "goat_dark_mode" : "goat_light_mode"
    }

    var body: some View {
        ZStack {
            Color("SplashScreen").ignoresSafeArea()

            SplashVideoPlayer(videoName: videoName, onFinish: onFinish)
                .id(videoName)
                .aspectRatio(4096.0 / 1028.0, contentMode: .fit)
                .frame(maxWidth: 700)
                .padding(.horizontal, 24)
        }
    }
}

/// Integra o reprodutor de vídeo da abertura ao SwiftUI por meio de uma ``PlayerUIView``.
struct SplashVideoPlayer: UIViewRepresentable {
    /// Nome do recurso MP4 no pacote principal, sem a extensão.
    let videoName: String
    /// Ação executada ao fim da reprodução ou quando o recurso está ausente.
    let onFinish: () -> Void

    /// Cria o observador que encaminha o fim da reprodução ao aplicativo.
    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    /// Inicia a reprodução sem áudio e ajusta o vídeo à área disponível, preservando a proporção.
    ///
    /// Se o pacote não contiver o arquivo, agenda ``onFinish`` na fila principal para prosseguir para a tela principal.
    ///
    /// - Parameter context: Contexto do SwiftUI que fornece o coordenador da reprodução.
    /// - Returns: Superfície que exibe o vídeo sem controles de reprodução.
    func makeUIView(context: Context) -> PlayerUIView {
        let view = PlayerUIView()

        guard let url = Bundle.main.url(forResource: videoName, withExtension: "mp4") else {
            DispatchQueue.main.async { onFinish() }
            return view
        }

        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect

        context.coordinator.observe(item)
        player.play()
        return view
    }

    /// Mantém a reprodução atual. Quando o nome do vídeo muda, ``SplashView`` recria o reprodutor.
    func updateUIView(_ uiView: PlayerUIView, context: Context) {}

    /// Acompanha o item em reprodução e remove a observação ao ser liberado.
    final class Coordinator {
        /// Ação que encerra a abertura ao receber a notificação do item observado.
        let onFinish: () -> Void
        /// Identificador usado para remover a observação ao liberar o coordenador.
        private var observer: NSObjectProtocol?

        /// Associa ao coordenador a ação de saída da abertura.
        ///
        /// - Parameter onFinish: Ação executada na fila principal ao fim do vídeo.
        init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }

        /// Observa o fim da reprodução apenas do item associado a esta abertura.
        ///
        /// - Parameter item: Item que o reprodutor está exibindo.
        func observe(_ item: AVPlayerItem) {
            observer = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self] _ in self?.onFinish() }
        }

        deinit {
            if let observer { NotificationCenter.default.removeObserver(observer) }
        }
    }
}

/// Superfície de vídeo que usa `AVPlayerLayer` para exibir a abertura sem controles.
final class PlayerUIView: UIView {
    /// Define uma camada de vídeo como camada principal da visualização.
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    /// Acesso à camada que recebe o reprodutor e o modo de ajuste da imagem.
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}
