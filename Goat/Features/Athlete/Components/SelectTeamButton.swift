//
//  SelectTeamButton.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 02/12/26.
//

import SwiftUI


/// Botão em formato de menu suspenso para seleção de um ``Team`` ativo.
///
/// Exibe o escudo circular (ou ícone padrão `"shield.fill"`) e o nome do time selecionado,
/// ou o texto `"Selecione o time"` enquanto nenhum item estiver definido.
struct SelectTeamButton : View {
    /// Lista de times disponíveis para seleção no menu.
    let teams: [Team]
    /// Vínculo reativo com o time atualmente selecionado.
    @Binding var selectedTeam: Team?
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Menu {
            if teams.isEmpty {
                Text("Nenhum time cadastrado")
            } else {
                ForEach(teams) { team in
                    Button {
                        selectedTeam = team
                    } label: {
                        HStack {
                            Text(team.teamName)
                            if selectedTeam?.id == team.id {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.textPrimary)
                            }
                        }
                    }
                }
            }
        } label: {
            HStack {
                if let team = selectedTeam {
                    if let photoData = team.teamPhoto,
                       let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipped()
                            .clipShape(Circle())
                            .contentShape(Circle())
                    } else {
                        Image(systemName: "shield.fill")
                            .font(.title2)
                            .foregroundStyle(Color.textSecondary)
                    }
                    Text(team.teamName)
                        .font(AppFonts.body)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                } else {
                    Text("Selecione o time")
                        .font(AppFonts.body)
                        .foregroundStyle(.textTertiary)
                        .lineLimit(1)
                }
                Spacer()
                
                Image(systemName: "chevron.down")
                    .foregroundStyle(.textTertiary)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 59)
            .background(Color.surfaceSecondary)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .contentShape(RoundedRectangle(cornerRadius: 12))
    }
}

