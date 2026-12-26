//
//  SelectedDivionScreen.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 07/12/26.
//

import SwiftUI
import SwiftData

/// Tela de detalhes de uma divisão específica de um time, listando os atletas vinculados.
///
/// Exibe o cabeçalho ``BannerTeam`` com nome e categoria da ``Division``, menu de ordenação
/// por número de camisa ou ordem alfabética (gerenciado por ``SelectedDivisionViewModel``)
/// e a lista de cartões ``AthleteCard``. O cadastro abre ``SheetAddAthlete`` com a divisão
/// já selecionada. Deslizar um cartão revela as ações de edição e exclusão.
struct SelectedDivisionScreen: View {
    
    /// Time ao qual a divisão selecionada pertence.
    let team: Team
    /// Divisão cujos atletas serão filtrados e exibidos na tela.
    let division: Division
    
    /// Atletas consultados no SwiftData antes de restringir a lista à divisão.
    @Query private var athletes: [Athlete]
    
    /// Aplica o filtro de divisão e a ordenação escolhida no menu.
    @State private var viewModel = SelectedDivisionViewModel()
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var isIPadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    /// Elenco da divisão, ordenado por nome ou número de camisa.
    private var displayedAthletes: [Athlete] {
        viewModel.filteredAndSortedAthletes(of: athletes, to: division)
    }
    
    @State private var ShowAddAthleteSheet = false
    
    private var athleteServices = AthleteServices()
    
    @Environment(\.modelContext) private var context
    
    @State private var athleteToEdit: Athlete?
    @State private var toastMessage: String?
    var body: some View {
        ZStack {
            Color(.background)
                .ignoresSafeArea()
            
            //container principal
            VStack {
                
                VStack {
                    
                    BannerTeam(team: team)
                    
                    HStack(alignment: .center) {
                        Text(division.name.rawValue)
                            .font(isIPadLayout ? AppFonts.callout : AppFonts.subheadline)
                            .foregroundStyle(.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        
                        Text("•")
                            .font(AppFonts.title2)
                            .foregroundStyle(.secondary)
                        
                        Text(division.category.rawValue)
                            .font(isIPadLayout ? AppFonts.callout : AppFonts.subheadline)
                            .foregroundStyle(.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
                
                HStack(spacing: 12) {
                    Text("Atletas")
                        .font(isIPadLayout ? AppFonts.title2 : AppFonts.title3)
                        .foregroundStyle(.textPrimary)

                    Spacer()

                    if !displayedAthletes.isEmpty {
                        // Menu de Ordenação adaptado para Atletas
                        Menu {
                            Menu("Número da camisa") {
                                Button(action: { viewModel.selectedOrder = .smallerShirt }) {
                                    Label("Menor número", systemImage: viewModel.selectedOrder == .smallerShirt ? "checkmark" : "")
                                }
                                Button(action: { viewModel.selectedOrder = .largestShirt }) {
                                    Label("Maior número", systemImage: viewModel.selectedOrder == .largestShirt ? "checkmark" : "")
                                }
                            }

                            Menu("Ordem alfabética") {
                                Button(action: { viewModel.selectedOrder = .alphabeticalAZ }) {
                                    Label("De A a Z", systemImage: viewModel.selectedOrder == .alphabeticalAZ ? "checkmark" : "")
                                }
                                Button(action: { viewModel.selectedOrder = .alphabeticalZA }) {
                                    Label("De Z a A", systemImage: viewModel.selectedOrder == .alphabeticalZA ? "checkmark" : "")
                                }
                            }
                        } label: {
                            FilterButtonLabel(systemImage: "arrow.up.arrow.down")
                        }
                        .accessibilityLabel("Ordenar atletas")

                        ComponentButton(textButton: "Adicionar atleta") {
                            ShowAddAthleteSheet = true
                        }
                        .frame(
                            width: isIPadLayout ? 200 : 150,
                            height: isIPadLayout ? 42 : 36
                        )
                    }
                }
                .padding(.horizontal, isIPadLayout ? 32 : 16)
                
                if displayedAthletes.isEmpty {
                    Spacer()
                    
                    CardMatchNotExist(
                        cardTitle: "Nenhum atleta cadastrado",
                        cardDescription: "Clique no botão abaixo para adicionar um atleta a essa divisão",
                        cardButtonName: "Adicionar atleta",
                        action: {
                            ShowAddAthleteSheet = true
                        }
                    )
                    
                    Spacer()
                    
                } else {
                    List {
                        ForEach(displayedAthletes) { athlete in
                            VStack(alignment: .leading, spacing: 10) {
                                AthleteCard(athlete: athlete)
                                Divider()
                            }
                            .listRowInsets(EdgeInsets(top: 0, leading: isIPadLayout ? 32 : 16, bottom: 0, trailing: isIPadLayout ? 32 : 16))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        athleteServices.deleteAthlete(of: athlete, context: context)
                                    }
                                } label: {
                                    Label("Excluir", systemImage: "trash")
                                }

                                Button {
                                    athleteToEdit = athlete
                                } label: {
                                    Label("Editar", systemImage: "pencil")
                                }
                                .tint(.orange)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .sheet(item: $athleteToEdit) { athlete in
                SheetAddAthlete(
                    team: team,
                    athleteEditing: athlete
                )
            }
            .sheet(isPresented: $ShowAddAthleteSheet) {
                SheetAddAthlete(
                    team: team,
                    preselectedDivision: division
                ) { message in
                    toastMessage = message
                }
            }
        }
        .appToast(message: $toastMessage)
    }
}

#Preview {
    NavigationStack {
        SelectedDivisionScreen(
            team: PreviewData.team,
            division: PreviewData.team.teamDivision.first ?? Division(name: .sub12, category: .male)
        )
    }
    .modelContainer(previewContainer)
}
