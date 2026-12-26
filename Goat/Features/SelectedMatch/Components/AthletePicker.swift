//
//  AthletePicker.swift
//  Goat
//
//  Created by Andre on 04/12/26.
//

import SwiftData
import SwiftUI
import UIKit

/// Seletor rolável de avatares dos atletas participantes da divisão de uma partida (``Matches``).
///
/// Em largura regular, exibe uma lista vertical. Em largura compacta, usa rolagem horizontal.
/// A borda e o selo da camisa destacam o atleta indicado por ``selectedAthlete``.
struct AthletePicker: View{
    /// Partida de cuja divisão os atletas serão listados.
    var match: Matches
    /// Vínculo reativo com o atleta atualmente selecionado para edição/consulta de estatísticas.
    @Binding var selectedAthlete: Athlete?
    /// Classe de largura usada para escolher o eixo de rolagem dos avatares.
    @Environment(\.horizontalSizeClass) var horizontalSizeClass

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    /// Diâmetro do avatar usado para dimensionar os itens e a cápsula.
    private var avatarSize: CGFloat {
        isIpadLayout ? 84 : 64
    }

    /// Diâmetro do selo com o número da camisa.
    private var badgeSize: CGFloat {
        isIpadLayout ? 34 : 26
    }

    /// Espaço entre avatares consecutivos no eixo de rolagem.
    private var itemSpacing: CGFloat {
        isIpadLayout ? 20 : 16
    }

    /// Margem interna entre a lista de avatares e o contorno da cápsula.
    private var capsulePadding: CGFloat {
        isIpadLayout ? 12 : 10
    }

    /// Dimensão transversal da cápsula, incluindo as margens dos dois lados do avatar.
    private var capsuleBreadth: CGFloat {
        avatarSize + capsulePadding * 2
    }

    /// Comprimento necessário para acomodar os avatares, intervalos e margens.
    ///
    /// Limita o tamanho da cápsula no eixo de rolagem. Sem atletas, usa a dimensão transversal.
    private var contentExtent: CGFloat {
        let count = athletes.count
        guard count > 0 else { return capsuleBreadth }
        return CGFloat(count) * avatarSize
            + CGFloat(count - 1) * itemSpacing
            + capsulePadding * 2
    }

    /// Elenco da divisão da partida, vazio quando a divisão ainda não tem atletas.
    private var athletes: [Athlete] {
        match.division.athlete ?? []
    }

    var body: some View {
        Group {
            if isIpadLayout {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: itemSpacing) {
                        ForEach(athletes) { athlete in
                            athleteButton(for: athlete)
                        }
                    }
                    .padding(capsulePadding)
                }
                .frame(width: capsuleBreadth)
                .frame(maxHeight: contentExtent)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: itemSpacing) {
                        ForEach(athletes) { athlete in
                            athleteButton(for: athlete)
                        }
                    }
                    .padding(capsulePadding)
                }
                .frame(height: capsuleBreadth)
                .frame(maxWidth: contentExtent)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color.surface, in: Capsule())
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.06), radius: 16, x: 0, y: 4)
    }

    /// Cria o botão que seleciona o atleta e destaca sua foto e o número da camisa.
    ///
    /// - Parameter athlete: Integrante do elenco representado pelo botão.
    private func athleteButton(for athlete: Athlete) -> some View {
        let isSelected = selectedAthlete?.athleteid == athlete.athleteid

        return Button {
            selectedAthlete = athlete
        } label: {
            avatarImage(for: athlete)
                .frame(width: avatarSize, height: avatarSize)
                .clipShape(Circle())
                .overlay {
                    Circle()
                        .strokeBorder(
                            isSelected ? Color.action : .clear,
                            lineWidth: 3.5
                        )
                }
                .overlay(alignment: .bottomTrailing) {
                    Text("#\(athlete.shirtNumber)")
                        .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(isSelected ? Color.action : Color.textSecondary)
                        .frame(width: badgeSize, height: badgeSize)
                        .background(
                            isSelected ? Color.selection : Color.surfaceSecondary,
                            in: Circle()
                        )
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                }
        }
        .buttonStyle(.plain)
    }

    /// Exibe a foto do atleta ou uma silhueta quando a imagem está ausente ou ilegível.
    ///
    /// - Parameter athlete: Atleta cuja foto será decodificada.
    @ViewBuilder
    private func avatarImage(for athlete: Athlete) -> some View {
        if let photo = athlete.athletePhoto,
           let uiImage = UIImage(data: photo) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                Color.surfaceSecondary
                Image(systemName: "person.fill")
                    .font(isIpadLayout ? .title2 : .body)
                    .foregroundStyle(Color.textSecondary)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.background.ignoresSafeArea()
        AthletePicker(
            match: PreviewData.matches[0],
            selectedAthlete: .constant(PreviewData.athletes.first)
        )
        .frame(height: 380)
    }
    .modelContainer(previewContainer)
}
