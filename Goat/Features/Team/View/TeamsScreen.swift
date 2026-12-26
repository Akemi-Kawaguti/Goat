//
//  TeamsScreen.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 27/11/26.
//

import SwiftUI
import SwiftData
import TipKit

/// Tela principal de exibição e gerenciamento dos times cadastrados.
///
/// Apresenta uma grade responsiva configurada por ``GridScreen`` com cartões ``TeamCard``,
/// menu de ordenação gerenciado por ``TeamsViewModel``, estado vazio informativo quando não há
/// equipes, navegação para ``DivisionView`` e abertura do modal ``AddTeamSheet``.
/// O menu de cada cartão permite abrir ``EditTeamSheet`` ou solicitar a exclusão do time.
struct TeamsScreen: View {
    
    //responsividade
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var isIPadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    /// Apresenta a dica de ordenação antes da dica de cadastro de times.
    @State private var tips = TipGroup(.ordered) {
        TeamsOrderTip()
        TeamsButtonTip()
    }
    
    /// Times do SwiftData que alimentam a grade e o estado vazio.
    @Query private var teams: [Team]
    
    /// Critério de ordenação aplicado à consulta de times.
    @State private var viewModel = TeamsViewModel()
    
    // instância da tip de ordenação
    private let orderTip = TeamsOrderTip()
    
    // instância da tip de button
    private let buttonTip = TeamsButtonTip()
        
    
    /// Grade de quatro colunas na largura regular e duas na compacta.
    private var columns: [GridItem] {
        GridScreen.gridScreen(
            iPadColumns: 4,
            iPhoneColumns: 2,
            spacing: isIPadLayout ? 24 : 12,
            horizontalSizeClass: horizontalSizeClass
        )
    }
    
    @State private var showAddTeamSheet = false
    
    @Environment(\.modelContext) private var modelContext
    @State private var teamToDelete: Team?
    @State private var showDeleteAlert = false
    @State private var teamToEdit: Team?
    @State private var toastMessage: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.background)
                    .ignoresSafeArea()
                
                VStack{
                    HStack{
                        Text("Times")
                            .font(isIPadLayout ? AppFonts.largeTitle : AppFonts.title1)
                            .foregroundStyle(.textPrimary)
                        
                        Spacer()
                        
                        // botao de ordenacao chamando a logica da ViewModel
                        Menu {
                            // Submenu de data de criacao
                            Menu("Data de criação") {
                                Button(action: { viewModel.selectedOrder = .mostRecent }) {
                                    Label("Mais recente", systemImage: viewModel.selectedOrder == .mostRecent ? "checkmark" : "")
                                }
                                Button(action: { viewModel.selectedOrder = .oldest }) {
                                    Label("Mais antiga", systemImage: viewModel.selectedOrder == .oldest ? "checkmark" : "")
                                }
                            }
                            
                            // submenu de ordem alfabetica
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
                        .accessibilityLabel("Ordenar times")
                        .popoverTip(tips.currentTip as? TeamsOrderTip)
                        .onChange(of: viewModel.selectedOrder) {
                            (tips.currentTip as? TeamsOrderTip)?.invalidate(reason: .actionPerformed)
                        }
                        
                        ComponentButton(
                            textButton: "Adicionar time",
                            action: {
                                (tips.currentTip as? TeamsButtonTip)?.invalidate(reason: .actionPerformed)
                                showAddTeamSheet = true
                            },
                            iconeButton: "plus"
                        )
                        .frame(
                            width: isIPadLayout ? 200 : 150,
                            height: isIPadLayout ? 42 : 36
                        )
                        .background(
                            Color.clear
                                .popoverTip(tips.currentTip as? TeamsButtonTip, arrowEdge: .top)
                        )
                    }
                    .padding(isIPadLayout ? 32 : 16)

                    
                    if teams.isEmpty {
                        ContentUnavailableView(
                            "Nenhum time cadastrado",
                            systemImage: "sportscourt",
                            description: Text("Adicione um time para começar.")
                        )
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: isIPadLayout ? 24 : 12) {
                                ForEach(viewModel.sort(teams)) { team in
                                    NavigationLink(value: team ){
                                        TeamCard(team: team)
                                            .contextMenu {
                                                Button {
                                                    teamToEdit = team
                                                } label: {
                                                    Label("Editar time", systemImage: "pencil")
                                                }
                                                
                                                Button(role: .destructive) {
                                                    teamToDelete = team
                                                    showDeleteAlert = true
                                                } label: {
                                                    Label("Excluir", systemImage: "trash.fill")
                                                }
                                            }
                                    }
                                }
                            }
                            .padding(horizontalSizeClass == .regular ? 24 : 16)
                        }
                        .navigationDestination(for: Team.self){
                            team in DivisionView(team: team)
                        }
                    }
                }
            }
            .sheet(isPresented: $showAddTeamSheet) {
                AddTeamSheet { message in
                    toastMessage = message
                }
            }
            .sheet(item: $teamToEdit) { team in
                EditTeamSheet(team: team)
            }
            .appAlert(
                "Excluir time",
                isPresented: $showDeleteAlert,
                presenting: teamToDelete
            ) { selectedTeam in
                Button("Cancelar", role: .cancel) {
                    teamToDelete = nil
                }
                Button("Excluir", role: .destructive) {
                    modelContext.delete(selectedTeam)
                    teamToDelete = nil
                }
            } message: { selectedTeam in
                Text("Tem certeza de que deseja excluir \"\(selectedTeam.teamName)\"? \nEssa ação não poderá ser desfeita.")
            }
            .appToast(message: $toastMessage)
        }
    }
}
    



#Preview {
    TeamsScreen()
        .modelContainer(previewContainer)
}


