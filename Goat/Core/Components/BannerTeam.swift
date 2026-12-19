//
//  BannerTeam.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 02/12/26.
//

import SwiftData
import SwiftUI

/// Cabeçalho visual que exibe a foto (ou escudo padrão) e o nome de um time.
///
/// `BannerTeam` apresenta a imagem armazenada em `team.teamPhoto` em formato circular
/// de `100x100` pontos. Caso o time ainda não possua foto cadastrada, exibe um placeholder
/// circular com o símbolo `"shield.fill"`. Logo abaixo, renderiza o nome do time utilizando
/// a fonte ``AppFonts/title1``.
///
/// ### Exemplo de uso
/// ```swift
/// VStack(spacing: 16) {
///     BannerTeam(team: selectedTeam)
/// }
/// ```
///
/// ## Topics
///
/// ### Configuração
/// - ``team``
struct BannerTeam: View {
    /// Instância do ``Team`` cujos nome e foto serão exibidos no cabeçalho.
    let team: Team
    
    var body: some View {
        VStack(spacing: 8) {
            Group {
                if let photoData = team.teamPhoto, let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color.secondary.opacity(0.2)
                        Image(systemName: "shield.fill")
                            .font(AppFonts.title1)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(width: 100, height: 100)
            .clipped()
            .clipShape(Circle())
            .contentShape(Circle())

            Text(team.teamName)
                .font(AppFonts.title1)
        }
    }
}

#Preview {
    BannerTeam(team: PreviewData.team)
        .modelContainer(previewContainer)
}
