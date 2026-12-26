//
//  SelectedMatchView.swift
//  Goat
//
//  Created by Andre on 04/12/26.
//

import SwiftUI
import SwiftData
import TipKit

/// Tela de acompanhamento detalhado e marcação de estatísticas por atleta em uma partida selecionada.
///
/// Combina o seletor de jogadores da divisão (``AthletePicker``) com o painel de incremento/decremento
/// de fundamentos (``SkillSelector``), sincronizando automaticamente os registros de ``AthleteMatches``
/// no SwiftData e permitindo encerrar ou reabrir a partida pela barra superior.
struct SelectedMatchView: View {
    /// Partida atualmente aberta para visualização ou coleta de estatísticas.
    var match: Matches
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    /// Serviço que encerra ou reabre a partida após a confirmação.
    var matchService = MatchesService()
    @Query private var teams: [Team]
    /// Registros consultados pelo par de identificadores do atleta e da partida.
    @Query private var athleteMatches: [AthleteMatches]
    /// Controla a confirmação de encerramento da partida.
    @State private var showAlert = false
    /// Controla a confirmação de retorno da partida à lista de futuras.
    @State private var showAlertBack = false

    /// Atleta em foco. Ao abrir a tela sem seleção, assume o primeiro da divisão, se houver.
    @State private var selectedAthlete: Athlete?
    /// Estatísticas que alimentam o painel de fundamentos do atleta em foco.
    @State private var selectedAthleteMatch: AthleteMatches?
    /// Classe de largura que determina a disposição do seletor de atletas e do painel de fundamentos.
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    /// Indica se o seletor e o painel podem aparecer lado a lado.
    private var isIpadLayout: Bool{
        horizontalSizeClass == .regular
    }
    
    /// Dica associada ao acesso à prancheta tática na barra superior.
    private var createCourtTip: CourtTip = .init()

    var body: some View {
        ZStack {
            Color.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: isIpadLayout ? 16 : 12) {
                VStack(alignment: .leading, spacing: isIpadLayout ? 14 : 10) {
                    Text("\(returnDate(in: match))")
                        .foregroundStyle(.action)
                        .font(isIpadLayout ? AppFonts.title3 : AppFonts.subheadline)
                    
                    Text("\(match.teamDisplayName(in: teams)) × \(match.opponentTeam)")
                        .font(isIpadLayout ? AppFonts.largeTitle : AppFonts.title2)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    
                    Text("Campeonato: \(match.championship)")
                        .font(isIpadLayout ? AppFonts.callout : AppFonts.subheadline)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    HStack(spacing: 8) {
                        Text(match.division.category.rawValue)
                            .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                            .foregroundStyle(Color.textPrimary)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 10)
                            .glassEffect()
                        
                        Text(match.division.name.rawValue)
                            .font(isIpadLayout ? AppFonts.subheadline : AppFonts.caption)
                            .foregroundStyle(Color.textPrimary)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 12)
                            .glassEffect()
                    }
                    
                    Divider()
                    
                    if (match.division.athlete ?? []).isEmpty {
                        
                        Spacer()
                        
                        Text("Não há atletas nessa divisão")
                            .font(isIpadLayout ? AppFonts.title1 : AppFonts.title3)
                            .foregroundStyle(.textSecondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                        
                        Spacer()
                        
                    } else if isIpadLayout {
                        HStack(alignment: .top, spacing: 32) {
                            AthletePicker(match: match, selectedAthlete: $selectedAthlete)
                            
                            if let selectedAthleteMatch {
                                ScrollView(showsIndicators: false) {
                                    SkillSelector(skillAthlete: selectedAthleteMatch)
                                        .padding(.bottom, 16)
                                }
                            } else {
                                Spacer()
                            }
                        }

                    } else {
                        VStack(spacing: 12) {
                            if let selectedAthleteMatch {
                                ScrollView(showsIndicators: false) {
                                    SkillSelector(skillAthlete: selectedAthleteMatch)
                                        .padding(.bottom, 8)
                                }
                            } else {
                                Spacer()
                            }
                            AthletePicker(match: match, selectedAthlete: $selectedAthlete)
                                .padding(.bottom, 8)
                        }
//                        .padding(.horizontal, 16)
                    }
                }
                .padding(.horizontal, isIpadLayout ? 16 : 16)
                .padding(.top, isIpadLayout ? 16 : 8)
            }
            
            .toolbar {
                if match.status == .future {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        NavigationLink(destination: DrawingCanvasView()) {
                            Image(systemName: "sportscourt")
                                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                        }
                        .frame(width: 44,height: 44)
                        .glassEffect()
                        .popoverTip(createCourtTip)
                        Button {
                            showAlert = true
                        } label: {
                            Text("Encerrar Partida")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, isIpadLayout ? 14 : 10)
                                .padding(.vertical, isIpadLayout ? 12 : 8)
                                .background(Color.action)
                                .clipShape(RoundedRectangle(cornerRadius: 32))
                        }
                        .buttonStyle(.plain)
                    }
                    .sharedBackgroundVisibility(.hidden)
                } else {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        NavigationLink(destination: DrawingCanvasView()) {
                            Image(systemName: "sportscourt")
                                .foregroundStyle(colorScheme == .dark ? Color.white : Color.black)
                        }
                        .frame(width: 44,height: 44)
                        .glassEffect()
                        .popoverTip(createCourtTip)
                        Button {
                            showAlertBack = true
                        } label: {
                            Text("Voltar Partida")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, isIpadLayout ? 14 : 10)
                                .padding(.vertical, isIpadLayout ? 12 : 8)
                                .background(Color.action)
                                .clipShape(RoundedRectangle(cornerRadius: 32))
                        }
                        .buttonStyle(.plain)
                    }
                    .sharedBackgroundVisibility(.hidden)
                }
            }
            .appAlert(
                "Encerrar Partida?",
                isPresented: $showAlert,
                presenting: match
            ) { match in
                Button("Voltar", role: .cancel) {}
                Button("Encerrar", role: .destructive) {
                    matchService.changeMatchStatus(to: match, status: .closed)
                    dismiss()
                }
            } message: { _ in
                Text("Tem certeza que deseja encerrar a partida?")
            }
            .appAlert(
                "Voltar Partida?",
                isPresented: $showAlertBack,
                presenting: match
            ) { match in
                Button("Não", role: .cancel) {}
                Button("Sim", role: .confirm) {
                    matchService.changeMatchStatus(to: match, status: .future)
                    dismiss()
                }
            } message: { _ in
                Text("Tem certeza que deseja voltar a partida?")
            }
            .onAppear {
                if selectedAthlete == nil {
                    selectedAthlete = match.division.athlete?.first
                }
                syncAthleteMatch(for: selectedAthlete)
            }
            .onChange(of: selectedAthlete) { _, newAthlete in
                syncAthleteMatch(for: newAthlete)
            }
        }
    }
    
    /// Seleciona as estatísticas do atleta na partida atual.
    ///
    /// Se ainda não houver registro para o par, insere um ``AthleteMatches`` com os
    /// fundamentos vazios no contexto do SwiftData.
    ///
    /// - Parameter athlete: Atleta escolhido ou `nil` para ocultar o painel de fundamentos.
    private func syncAthleteMatch(for athlete: Athlete?) {
        guard let athlete else {
            selectedAthleteMatch = nil
            return
        }

        if let existing = athleteMatches.first(where: {
            $0.athlete.athleteid == athlete.athleteid && $0.matches.id == match.id
        }) {
            selectedAthleteMatch = existing
        } else {
            let newRecord = AthleteMatches(
                athlete: athlete,
                matches: match,
                skills: [:]
            )
            context.insert(newRecord)
            selectedAthleteMatch = newRecord
        }
    }
}

