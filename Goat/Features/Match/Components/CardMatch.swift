//
//  CardMatch.swift
//  Goat
//
//  Created by Andre on 30/11/26.
//

import SwiftData
import SwiftUI

/// Cartão visual que resume as informações principais de uma partida (``Matches``).
///
/// Apresenta a data formatada, o confronto entre o time principal e o adversário,
/// o nome do campeonato e etiquetas de categoria e divisão com efeito translúcido.
struct CardMatch: View {
    /// Partida cujos dados serão exibidos no cartão.
    var match: Matches
    /// Nome resolvido pela lista atual de equipes da tela de partidas.
    let teamName: String

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    /// Usa as fontes e margens da grade de duas colunas quando a largura é regular.
    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        VStack(alignment: .leading, spacing: isIpadLayout ? 14 : 10) {
            Text("\(returnDate(in: match))")
                .foregroundStyle(.action)
                .font(isIpadLayout ? AppFonts.caption : AppFonts.subheadline)

            Text("\(teamName) × \(match.opponentTeam)")
                .font(isIpadLayout ? AppFonts.title1 : AppFonts.title2)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text("Campeonato: \(match.championship)")
                .font(isIpadLayout ? AppFonts.footnote : AppFonts.subheadline)
                .foregroundStyle(Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            HStack(spacing: 8) {
                Text("\(match.division.category.rawValue)")
                    .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 10)
                    .glassEffect()

                Text("\(match.division.name.rawValue)")
                    .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.vertical, 5)
                    .padding(.horizontal, 12)
                    .glassEffect()
            }
            .padding(.top, 2)
        }
        .padding(isIpadLayout ? 20 : 16)
        .frame(maxWidth: .infinity, minHeight: isIpadLayout ? 185 : 150, alignment: .topLeading)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

/// Formata a data de uma partida no padrão `"dd/MM/yyyy"`.
///
/// - Parameter match: Instância de ``Matches`` cuja data será formatada.
/// - Returns: String representando a data no formato dia/mês/ano.
func returnDate(in match: Matches) -> String{
    let dateFormatter = DateFormatter()
       dateFormatter.dateFormat = "dd/MM/yyyy"
       let date = dateFormatter.string(from: match.date)
    return date
}


#Preview {
    CardMatch(match: PreviewData.matches[0], teamName: PreviewData.team.teamName)
        .padding()
        .modelContainer(previewContainer)
}


