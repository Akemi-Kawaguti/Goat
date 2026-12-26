//
//  Atleta.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 27/11/26.
//

import SwiftUI
import SwiftData
import TipKit

/// Tela principal de gerenciamento e análise estatística de atletas de um time.
///
/// Permite selecionar uma equipe via ``SelectTeamButton``, filtrar atletas por divisão,
/// alternar critérios de ordenação estatística/alfabética, consultar a tabela de médias
/// (``TableAthlete``) e cadastrar novos jogadores por meio de ``SheetAddAthlete``.
struct AthleteView: View {

    @Query private var teams: [Team]

    /// ViewModel responsável pelos filtros e critérios de ordenação ativos na tela.
    @State private var viewModel: AthleteViewModel
    
    /// Apresenta a dica de filtros antes da dica de cadastro de atletas.
    @State private var tips = TipGroup(.ordered) {
        AthletesOrderFilterTip()
        AthletesButtonTip()
    }
    
  

    /// Controla a exibição do modal de adição de atleta.
    @State private var isShowingAddSheet = false
    @State private var toastMessage: String?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    /// Identifica se a interface está sendo apresentada em um espaço compacto.
    private var isCompact: Bool {
        horizontalSizeClass == .compact
    }

    /// Cria a tela de atletas, opcionalmente iniciando com um time pré-selecionado.
    ///
    /// - Parameter initialTeam: Time inicial selecionado. O padrão é `nil`.
    init(initialTeam: Team? = nil) {
        _viewModel = State(initialValue: AthleteViewModel(selectedTeam: initialTeam))
    }

    /// Vincula o seletor ao time ativo e limpa o filtro de divisão a cada troca de equipe.
    private var selectedTeamBinding: Binding<Team?> {
        Binding(
            get: { viewModel.selectedTeam(in: teams) },
            set: { viewModel.selectTeam($0) }
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: isCompact ? 20 : 24) {

                if let selectedTeam = viewModel.selectedTeam(in: teams) {

                    // Banner

                    BannerTeam(team: selectedTeam)
                        .frame(maxWidth: .infinity)

                    // Controles

                    if isCompact {
                        compactControls(selectedTeam: selectedTeam)
                    } else {
                        regularControls(selectedTeam: selectedTeam)
                    }

                    //  Tabela

                    TableAthlete(
                        team: selectedTeam,
                        selectedDivision: viewModel.selectedDivision,
                        selectedCategory: viewModel.selectedCategory,
                        sortMetrics: viewModel.sortMetrics,
                        sortOrder: viewModel.sortOrder,
                        sortNameAthlete: viewModel.sortNameAthlete
                    )
                    .padding(.horizontal, isCompact ? 16 : 20)

                } else {
                    emptyCard
                        .containerRelativeFrame(.vertical) { height, _ in
                            height - 40
                        }
                }
            }
            .padding(.vertical, 20)
        }
        .background(Color.background)
        .onChange(of: teams.map(\.persistentModelID), initial: true) { _, ids in
            if let id = viewModel.selectedTeamID, !ids.contains(id) {
                isShowingAddSheet = false
                viewModel.selectTeam(nil)
            }
        }
        .sheet(isPresented: $isShowingAddSheet) {
            if let team = viewModel.selectedTeam(in: teams) {
                SheetAddAthlete(team: team) { message in
                    toastMessage = message
                }
            }
        }
        .appToast(message: $toastMessage)
    }

    // MARK: - iPad Controls

    /// Organiza os controles horizontalmente para dispositivos com espaço regular.
    private func regularControls(selectedTeam: Team) -> some View {

        HStack {

            SelectTeamButton(
                teams: teams,
                selectedTeam: selectedTeamBinding
            )
            .frame(maxWidth: 357)

            Spacer()

            filterSection(selectedTeam: selectedTeam)

            ComponentButton(
                textButton: "Adicionar atleta",
                action: {
                    isShowingAddSheet = true
                },
                iconeButton: "plus"
            )
            .frame(width: 200)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - iPhone Controls

    /// Organiza os controles verticalmente para dispositivos compactos.
    private func compactControls(selectedTeam: Team) -> some View {
        
        VStack(spacing: 12) {
            
            SelectTeamButton(
                teams: teams,
                selectedTeam: selectedTeamBinding
            )
            .frame(maxWidth: .infinity)
            
            HStack(spacing: 12) {
                
                filterSection(selectedTeam: selectedTeam)
                
                ComponentButton(
                    textButton: "Adicionar atleta",
                    action: {
                        //marca a tip como cumprida ao tocar no botão
                        (tips.currentTip as? AthletesButtonTip)?.invalidate(reason: .actionPerformed)
                        isShowingAddSheet = true
                    },
                    iconeButton: "plus"
                )
                .frame(maxWidth: .infinity)
                // balão da tip abaixo do botão (depois do .frame)
                .popoverTip(tips.currentTip as? AthletesButtonTip, arrowEdge: .bottom)
            }
        }
        .padding(.horizontal, 16)
        
    }

    // MARK: - Filters

    /// Menu responsável pelos critérios de ordenação e filtragem dos atletas.
    private func filterSection(selectedTeam: Team) -> some View {

        Menu {

            Section("Ordenar por") {

                Menu("Métrica") {
                    Picker("Métrica", selection: $viewModel.sortMetrics) {
                        ForEach(AthleteViewModel.SortMetrics.allCases) { metric in
                            Text(metric.rawValue).tag(metric)
                        }
                    }
                }

                Menu("Ordem alfabética") {
                    Picker("Ordem alfabética", selection: $viewModel.sortNameAthlete) {
                        ForEach(AthleteViewModel.SortNameAthlete.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                }

                Menu("Direção") {
                    Picker("Direção", selection: $viewModel.sortOrder) {
                        ForEach(AthleteViewModel.SortOrder.allCases) { order in
                            Text(order.rawValue).tag(order)
                        }
                    }
                }
            }

            Section("Filtrar por") {

                // Filtro por categoria (masculino/feminino)
                Menu(viewModel.selectedCategory?.rawValue ?? "Categoria") {
                    Picker("Categoria", selection: $viewModel.selectedCategory) {
                        Text("Todas as categorias")
                            .tag(CategoryName?.none)

                        ForEach(CategoryName.allCases, id: \.self) { category in
                            Text(category.rawValue)
                                .tag(CategoryName?.some(category))
                        }
                    }
                }

                // Filtro por divisão (só mostra as da categoria escolhida)
                Menu(viewModel.selectedDivision?.name.rawValue ?? "Divisão") {
                    Picker("Divisão", selection: $viewModel.selectedDivision) {
                        Text("Todas as divisões")
                            .tag(Division?.none)

                        ForEach(selectedTeam.teamDivision.filter {
                            viewModel.selectedCategory == nil || $0.category == viewModel.selectedCategory
                        }) { division in
                            Text(division.name.rawValue)
                                .tag(Division?.some(division))
                        }
                    }
                }
            }

        } label: {
            FilterButtonLabel(systemImage: "line.3.horizontal.decrease")
        }
        .accessibilityLabel("Ordenar e filtrar atletas")
        // balão da tip abaixo do botão de filtro
        .popoverTip(tips.currentTip as? AthletesOrderFilterTip, arrowEdge: .bottom)
        // qualquer mudança de ordenação ou filtro marca a tip como cumprida
        .onChange(of: viewModel.sortMetrics) {
            (tips.currentTip as? AthletesOrderFilterTip)?.invalidate(reason: .actionPerformed)
        }
        .onChange(of: viewModel.sortNameAthlete) {
            (tips.currentTip as? AthletesOrderFilterTip)?.invalidate(reason: .actionPerformed)
        }
        .onChange(of: viewModel.sortOrder) {
            (tips.currentTip as? AthletesOrderFilterTip)?.invalidate(reason: .actionPerformed)
        }
        .onChange(of: viewModel.selectedDivision) {
            (tips.currentTip as? AthletesOrderFilterTip)?.invalidate(reason: .actionPerformed)
        }
        .onChange(of: viewModel.selectedCategory) {
            (tips.currentTip as? AthletesOrderFilterTip)?.invalidate(reason: .actionPerformed)

            // Se a divisão escolhida não pertence à nova categoria, volta para "Todas"
            if let division = viewModel.selectedDivision,
               let category = viewModel.selectedCategory,
               division.category != category {
                viewModel.selectedDivision = nil
            }
        }
    }
    

    //  Empty State

    /// Apresenta uma mensagem quando nenhum time está selecionado.
    private var emptyCard: some View {
      
        VStack(spacing: 12) {
            
            Image(systemName: "basketball.fill")
                .font(.system(size: 28))

            Text("Nenhum time selecionado")
                .font(AppFonts.title1)

            Text("Selecione um time no campo abaixo para aparecer os dados dos atletas.")
                .font(AppFonts.callout)
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.center)

            SelectTeamButton(
                teams: teams,
                selectedTeam: selectedTeamBinding
            )
            .frame(maxWidth: .infinity)
           
        }
        .padding(horizontalSizeClass == .regular ? 32 : 20)
        .frame(maxWidth: horizontalSizeClass == .regular ? 560 : .infinity)
        .background(.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .padding(.horizontal, horizontalSizeClass == .regular ? 32 : 16)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    AthleteView(initialTeam: PreviewData.team)
        .modelContainer(previewContainer)
}
