import SwiftData
import SwiftUI
import TipKit
/// Tela principal de listagem, busca, filtragem e gerenciamento de partidas (``Matches``).
///
/// Permite alternar entre partidas futuras e encerradas (``Status``), pesquisar por adversário,
/// campeonato ou time via ``SearchBarView``, ordenar resultados por ``Partida/MatchSortOrder``, criar ou editar
/// jogos em ``CriarPartida`` e navegar para os detalhes estatísticos em ``SelectedMatchView``.
struct Partida: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    /// Estado das partidas que o seletor segmentado mantém visíveis.
    @State private var selection: Status = .future

    /// Aplica mudanças de status e remove a partida confirmada no alerta.
    private var matchesService = MatchesService()
    
    /// Suspende as dicas enquanto um formulário ou alerta ocupa a tela.
    private var isPresentingOverlay: Bool {
        sheetOpen || sheetEdit != nil || showAlert
    }
    
    /// Lista de partidas carregadas do SwiftData ordenadas por data.
    @Query(sort: \Matches.date) var matches: [Matches]

    /// Critérios de ordenação disponíveis para a listagem de partidas.
    enum MatchSortOrder: String, CaseIterable {
        /// Ordena da data mais recente para a mais antiga.
        case newest = "Mais recentes"
        /// Ordena da data mais antiga para a mais recente.
        case oldest = "Mais antigas"
        /// Ordena pelo nome do adversário em ordem alfabética crescente (`A–Z`).
        case opponentAZ = "Adversário (A–Z)"
        /// Ordena pelo nome do adversário em ordem alfabética decrescente (`Z–A`).
        case opponentZA = "Adversário (Z–A)"
    }
    
    /// Ordem das dicas de filtros, criação e seleção de status.
    @State private var tips = TipGroup(.ordered) {
        PartidasOrderFilterTip()
        PartidasButtonTip()
        PartidasPickerStatusTip()
    }
    
    

    /// Trecho procurado no nome do time, no adversário ou no campeonato.
    @State private var searchText = ""
    /// Times disponíveis no filtro, em ordem alfabética.
    @Query(sort: \Team.teamName) private var teams: [Team]
    /// Critério aplicado após a busca e os filtros.
    @State private var sortOrder: MatchSortOrder = .newest
    /// Restringe a lista a um time. O valor `nil` inclui todos os times.
    @State private var selectedTeamFilter: PersistentIdentifier? = nil
    /// Controla a apresentação do formulário de criação.
    @State private var sheetOpen = false
    /// Partida que o alerta identifica pelo adversário antes da exclusão.
    @State private var matchToDelete: Matches? = nil
    /// Apresenta o formulário de edição com os dados da partida selecionada.
    @State private var sheetEdit: Matches? = nil
    /// Indica se a confirmação de exclusão está aberta.
    @State private var showAlert = false
    /// Confirmação recebida do formulário ao adicionar uma partida.
    @State private var toastMessage: String?

    /// Texto usado na busca e no cartão de resultados, sem espaços nas extremidades.
    private var searchQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Partidas que atendem simultaneamente ao status, ao time e à busca, na ordem escolhida.
    ///
    /// A busca ignora maiúsculas e minúsculas. A ordenação por adversário usa a comparação local de nomes.
    private var partidasFilter: [Matches] {
        let query = searchQuery
        let filtradas = matches.filter { partida in
            let matchesStatus = partida.status == selection
            let matchesTeam = selectedTeamFilter == nil || partida.team?.persistentModelID == selectedTeamFilter
            let matchesSearch = query.isEmpty
                || partida.opponentTeam.localizedCaseInsensitiveContains(query)
                || partida.championship.localizedCaseInsensitiveContains(query)
                || partida.teamDisplayName(in: teams).localizedCaseInsensitiveContains(query)
            return matchesStatus && matchesTeam && matchesSearch
        }

        switch sortOrder {
        case .newest:
            return filtradas.sorted { $0.date > $1.date }
        case .oldest:
            return filtradas.sorted { $0.date < $1.date }
        case .opponentAZ:
            return filtradas.sorted { $0.opponentTeam.localizedStandardCompare($1.opponentTeam) == .orderedAscending }
        case .opponentZA:
            return filtradas.sorted { $0.opponentTeam.localizedStandardCompare($1.opponentTeam) == .orderedDescending }
        }
    }

    /// Classe de largura que define a quantidade de colunas na grade.
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    /// Grade de duas colunas para a largura regular.
    private let columns = [
        GridItem(.flexible(), spacing: 24),
        GridItem(.flexible(), spacing: 24)
    ]
    /// Grade de uma coluna para a largura compacta.
    private let columnsIphone = [
        GridItem(.flexible(), spacing: 16)
    ]

    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.background
                    .ignoresSafeArea()
                VStack(alignment: .center, spacing: 12) {
                    HStack(spacing: 12) {
                        Text("Partidas")
                            .font(isIpadLayout ? FontesApp.largeTitle : FontesApp.title1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer()
                        Menu {
                            Section("Ordenar por") {
                                Picker("Ordenação", selection: $sortOrder) {
                                    ForEach(MatchSortOrder.allCases, id: \.self) { order in
                                        Text(order.rawValue).tag(order)
                                    }
                                }
                            }
                            Section("Filtrar") {
                                Menu("Time") {
                                    Picker("Time", selection: $selectedTeamFilter) {
                                        Text("Todos os times").tag(PersistentIdentifier?.none)
                                        ForEach(teams) { team in
                                            Text(team.teamName).tag(PersistentIdentifier?.some(team.persistentModelID))
                                        }
                                    }
                                }
                            }
                        }  label: {
                            FilterButtonLabel(systemImage: "line.3.horizontal.decrease")
                        }
                        .accessibilityLabel("Ordenar e filtrar partidas")
                        .popoverTip(
                            isPresentingOverlay ? nil : tips.currentTip as? PartidasOrderFilterTip,
                            arrowEdge: .top
                        )
                        .onChange(of: selection) {
                            (tips.currentTip as? PartidasPickerStatusTip)?.invalidate(reason: .actionPerformed)
                        }
                        .onChange(of: selectedTeamFilter) {
                            (tips.currentTip as? PartidasOrderFilterTip)?.invalidate(reason: .actionPerformed)
                        }
                        ComponentButton(textButton: "Adicionar partida", action: {
                            (tips.currentTip as? PartidasButtonTip)?.invalidate(reason: .actionPerformed)
                            sheetOpen.toggle()
                        }, iconeButton: "plus")
                        .frame(width: isIpadLayout ? 200 : 165)
                        .popoverTip(
                            isPresentingOverlay ? nil : tips.currentTip as? PartidasButtonTip,
                            arrowEdge: .top
                        )
                    }
                    .padding(.top, isIpadLayout ? 16 : 8)
                    SearchBarView(text: $searchText, prompt: "Buscar Partidas")
                    if !isIpadLayout{
                        Picker("Status das Partidas", selection: $selection) {
                            ForEach(Status.allCases, id: \.self) { status in
                                Text(status.rawValue).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 370)
                        .popoverTip(
                            isPresentingOverlay ? nil : tips.currentTip as? PartidasPickerStatusTip,
                            arrowEdge: .bottom
                        )
                        .onChange(of: selection) {
                            (tips.currentTip as? PartidasPickerStatusTip)?.invalidate(reason: .actionPerformed)
                        }
                        .padding(.bottom, isIpadLayout ? 16 : 8)
                    }
                    let results = partidasFilter
                    if results.isEmpty {
                        Spacer()
                        if !searchQuery.isEmpty {
                            ScrollView {
                                CardMatchNotExist(
                                    cardTitle: "Nenhuma partida encontrada",
                                    cardDescription: "Não encontramos partidas para “\(searchQuery)” com os filtros atuais. Tente outro nome de time, adversário ou campeonato.",
                                    cardButtonName: "Limpar busca",
                                    cardIcon: "magnifyingglass",
                                    buttonIcon: "xmark",
                                    action: { searchText = "" }
                                )
                            }
                            .scrollIndicators(.hidden)
                        } else if selection == .future {
                            CardMatchNotExist(
                                cardTitle: "Nenhuma partida futura",
                                cardDescription: "As partidas agendadas aparecerão aqui. Crie uma partida para começar.",
                                cardButtonName: "Adicionar Partida",
                                action: {
                                    sheetOpen = true
                                }
                            )
                        } else {
                            CardMatchNotExist(
                                cardTitle: "Nenhuma partida encerrada",
                                cardDescription: "As partidas finalizadas aparecerão aqui.",
                                cardButtonName: "Adicionar Partida",
                                action: {
                                    sheetOpen = true
                                }
                            )
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: isIpadLayout ? columns : columnsIphone, spacing: 16) {
                                ForEach(results) { partida in
                                    NavigationLink(destination: SelectedMatchView(match: partida)) {
                                        CardMatch(match: partida, teamName: partida.teamDisplayName(in: teams))
                                            .contextMenu {
                                                Button(role: .confirm) {
                                                    if partida.status == .future {
                                                        matchesService.changeMatchStatus(to: partida, status: .closed)
                                                    } else {
                                                        matchesService.changeMatchStatus(to: partida, status: .future)
                                                    }
                                                } label: {
                                                    Label(
                                                        partida.status == .future ? "Encerrar Partida" : "Voltar partida",
                                                        systemImage: partida.status == .future ? "checkmark.seal" : "arrow.uturn.left"
                                                    )
                                                }
                                                Button(role: .confirm) {
                                                    sheetEdit = partida
                                                } label: {
                                                    HStack {
                                                        Image(systemName: "pencil")
                                                        Text("Editar partida")
                                                    }
                                                }
                                                Button(role: .destructive) {
                                                    matchToDelete = partida
                                                    showAlert.toggle()
                                                } label: {
                                                    Label {
                                                        Text("Excluir")
                                                    } icon: {
                                                        Image(systemName: "trash.fill")
                                                            .symbolRenderingMode(.palette)
                                                            .foregroundStyle(.red)
                                                    }
                                                }
                                                .tint(.red)
                                            }
                                    }
                                }
                            }
                            .padding(.vertical, 12)
                        }
                    }
                    if isIpadLayout{
                        Picker("Status das Partidas", selection: $selection) {
                            ForEach(Status.allCases, id: \.self) { status in
                                Text(status.rawValue).tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 370)
                        .popoverTip(
                            isPresentingOverlay ? nil : tips.currentTip as? PartidasPickerStatusTip,
                            arrowEdge: .bottom
                        )
                        .onChange(of: selection) {
                            (tips.currentTip as? PartidasPickerStatusTip)?.invalidate(reason: .actionPerformed)
                        }
                        .padding(.bottom, isIpadLayout ? 16 : 8)
                    }
                }
                .ignoresSafeArea(.keyboard, edges: !searchQuery.isEmpty ? [.all] : [])
                .scrollDismissesKeyboard(.interactively)
                .padding(.horizontal, isIpadLayout ? 32 : 16)
            }
            .onChange(of: teams.map(\.persistentModelID), initial: true) { _, ids in
                if let selectedTeamFilter, !ids.contains(selectedTeamFilter) {
                    self.selectedTeamFilter = nil
                }
            }
            .sheet(isPresented: $sheetOpen) {
                CriarPartida { message in
                    toastMessage = message
                }
            }
            .sheet(item: $sheetEdit) { partida in
                CriarPartida(match: partida)
            }
            .appAlert(
                "Excluir partida?",
                isPresented: $showAlert,
                presenting: matchToDelete
            ) { partida in
                Button("Voltar", role: .cancel) {}
                Button("Excluir", role: .destructive) {
                    matchesService.deleteMatch(partida, in: context)
                }
            } message: { partida in
                Text("Tem certeza que deseja excluir a partida contra \(partida.opponentTeam)? Essa ação não poderá ser desfeita")
            }
            .appToast(message: $toastMessage)
        }
    }
}

/// Barra de busca em formato de cápsula translúcida com botão rápido para limpar o texto digitado.
struct SearchBarView: View {
    /// Texto atualmente digitado pelo usuário na pesquisa.
    @Binding var text: String
    /// Texto de espaço reservado (*placeholder*) exibido quando o campo está vazio.
    var prompt: String = "Pesquise seus chamados aqui"

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField(LocalizedStringKey(prompt), text: $text)
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .glassEffect(.regular, in: .capsule)
    }
}

#Preview {
    Partida()
        .modelContainer(previewContainer)
}
