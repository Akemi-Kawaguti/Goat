//
//  CardTime.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 27/11/26.
//

import SwiftUI
import SwiftData

/// Cartão visual responsivo que representa um ``Team`` na grade principal de ``TeamsScreen``.
///
/// Exibe a foto circular da equipe (ou o ícone `"shield.fill"` como fallback), o nome do time
/// e o subtítulo orientativo para navegação até suas divisões.
struct TeamCard: View {
    /// Equipe cujos dados visuais são apresentados no cartão.
    let team: Team
    
    //p responsividade - regular é ipad e compact é iphone
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var isIPadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
            VStack(alignment: .leading, spacing: isIPadLayout ? 12 : 8) {
                
                //conversão do tipo Data? da model para image nesse componente
                
                Group {
                    if let teamPhoto = team.teamPhoto, let uiImage = UIImage(data: teamPhoto) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        // Fallback se n tiver foto
                        ZStack {
                            Color.surfaceSecondary
                            Image(systemName: "shield.fill")
                                .font(isIPadLayout ? .title2 : .body)
                                .foregroundStyle(Color.textSecondary)
                        }
                    }
                }
                .frame(width: isIPadLayout ? 68 : 52, height: isIPadLayout ? 68 : 52)
                .clipped()
                .clipShape(Circle())
                .contentShape(Circle())
                
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(team.teamName)
                        .font(isIPadLayout ? AppFonts.title2 : AppFonts.title3)
                        .foregroundStyle(.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    
                    Text("Ver divisões.")
                        .font(AppFonts.subheadline)
                        .foregroundStyle(.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(isIPadLayout ? 24 : 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .aspectRatio(1.55, contentMode: .fit)
            .background(Color("surface"))
            .clipShape(RoundedRectangle(cornerRadius: isIPadLayout ? 22 : 22, style: .continuous))
        }
    }


#Preview {
    TeamCard(team: PreviewData.team)
        .modelContainer(previewContainer)
}
