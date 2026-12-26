//
//  TableAthlete.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 02/12/26.
//

import SwiftUI
import SwiftData

/// Tabela rolável que exibe as médias estatísticas por partida dos atletas de um time.
///
/// Utiliza ``TableAthleteViewModel`` para calcular médias de pontos, rebotes, assistências,
/// tocos, roubos de bola e erros a partir dos registros de ``AthleteMatches``, aplicando
/// os filtros e a ordenação configurados em ``AthleteViewModel``.
struct TableAthlete: View {

    /// Time cujos atletas serão listados na tabela.
    let team: Team

    /// Divisão opcional usada para restringir os atletas exibidos.
    /// Quando `nil`, lista todas as divisões do time.
    let selectedDivision: Division?
    
    /// Categoria opcional usada para restringir os atletas exibidos.
    /// Quando `nil`, lista todas as categorias.
    let selectedCategory: CategoryName?

    /// Métrica estatística principal utilizada na ordenação das linhas.
    let sortMetrics: AthleteViewModel.SortMetrics

    /// Direção numérica (crescente ou decrescente) aplicada à métrica selecionada.
    let sortOrder: AthleteViewModel.SortOrder

    /// Critério de ordenação alfabética utilizado em caso de empate numérico.
    let sortNameAthlete: AthleteViewModel.SortNameAthlete

    /// Serviço responsável pelas operações relacionadas aos atletas.
    let athleteServices = AthleteServices()

    /// Registros estatísticos das partidas dos atletas.
    @Query private var athleteMatches: [AthleteMatches]

    /// Contexto de persistência do SwiftData.
    @Environment(\.modelContext) private var context

    /// Classe de tamanho horizontal utilizada para adaptar o layout.
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    /// Atleta selecionado para edição.
    @State private var athleteToEdit: Athlete?

    /// ViewModel responsável pelo processamento das estatísticas da tabela.
    private let viewModel = TableAthleteViewModel()

    /// Identifica se a interface está sendo apresentada em um espaço compacto.
    private var isCompact: Bool {
        horizontalSizeClass == .compact
    }

    /// Colunas estatísticas apresentadas na tabela.
    private let statColumns: [(title: String, skill: Skills)] = [
        ("PTS", .points),
        ("REB", .rebounds),
        ("AST", .assists),
        ("BLOQ", .block),
        ("STL", .steal),
        ("TO", .turnovers)
    ]

    /// Constantes utilizadas no dimensionamento da tabela.
    private enum Layout {
        static let divisionWidth: CGFloat = 120
        static let categoryWidth: CGFloat = 110
        static let statWidth: CGFloat = 65
        static let horizontalPadding: CGFloat = 16
        static let maximumHeight: CGFloat = 500
    }
    
    // Dados

    /// Calcula as médias estatísticas dos atletas pertencentes ao time selecionado.
    private var statistics: [UUID: [Skills: Double]] {
        let teamAthletesIDs = Set(team.athletes.map(\.athleteid))

        let matches = athleteMatches.filter {
            teamAthletesIDs.contains($0.athlete.athleteid)
        }

        return viewModel.calculateStatistics(athleteMatches: matches)
    }

    /// Atletas filtrados pela divisão e, em seguida, pela categoria selecionadas.
    private var filteredAthletes: [Athlete] {
        let byDivision = viewModel.filteredAthletes(
            athletes: team.athletes,
            division: selectedDivision
        )

        guard let selectedCategory else { return byDivision }
        return byDivision.filter { $0.division.category == selectedCategory }
    }

    /// Atletas organizados conforme os critérios de ordenação selecionados.
    private var sortedAthletes: [Athlete] {
        viewModel.sortedAthletes(
            filteredAthletes,
            statistics: statistics,
            metric: sortMetrics.skill,
            order: sortOrder,
            nameOrder: sortNameAthlete
        )
    }

    /// Altura calculada para a tabela de acordo com a quantidade de atletas.
    private var tableHeight: CGFloat {
        viewModel.tableHeight(
            athleteCount: sortedAthletes.count,
            maximumHeight: Layout.maximumHeight
        )
    }

    /// Altura calculada para a tabela compacta (iPhone) considerando cada bloco de atleta.
    private var compactTableHeight: CGFloat {
        guard !sortedAthletes.isEmpty else { return 0 }
        let compactRowHeight: CGFloat = 158
        return min(CGFloat(sortedAthletes.count) * compactRowHeight, Layout.maximumHeight)
    }

    // Body

    var body: some View {
        Group {
            if sortedAthletes.isEmpty {
                emptyState
            } else if isCompact {
                compactLayout
            } else {
                regularLayout
            }
        }
        .sheet(item: $athleteToEdit) { athlete in
            SheetAddAthlete(
                team: team,
                athleteEditing: athlete
            )
        }
    }

    // Estado vazio

    /// Apresenta uma mensagem quando não existem atletas para exibir.
    private var emptyState: some View {
        ContentUnavailableView(
            "Nenhum atleta encontrado",
            systemImage: "person.3.fill",
            description: Text(
                "Nenhum atleta encontrado com os filtros selecionados."
            )
        )
        .frame(maxWidth: .infinity)
        .padding()
        .background(.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    // Layout iPad

    /// Layout tradicional da tabela para dispositivos com espaço horizontal regular.
    ///
    /// Apresenta o nome, a divisão, a categoria e todas as estatísticas em colunas independentes.
    private var regularLayout: some View {
        VStack(spacing: 0) {

            headerRow

            List {
                ForEach(sortedAthletes) { athlete in
                    row(for: athlete, statistics: statistics)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.surface)
                        .listRowSeparator(.hidden)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            athleteActions(for: athlete)
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .frame(height: tableHeight)
        .background(.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    // Layout iPhone

    /// Layout compacto para iPhone.
    ///
    /// Organiza cada atleta dentro de um cartão único arredondado com cabeçalho destacado
    /// (nome, camisa, posição, divisão e categoria) e faixa inferior com as seis métricas estatísticas.
    private var compactLayout: some View {
        List {
            ForEach(sortedAthletes) { athlete in
                compactRow(
                    for: athlete,
                    isLast: athlete.athleteid == sortedAthletes.last?.athleteid
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.surface)
                .listRowSeparator(.hidden)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    athleteActions(for: athlete)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .frame(height: compactTableHeight)
        .background(.surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    // Cabeçalho

    /// Cabeçalho da tabela tradicional.
    private var headerRow: some View {
        HStack(spacing: 0) {

            Text("Nome ↓")
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("DIVISÃO")
                .frame(width: Layout.divisionWidth, alignment: .leading)
            
            Text("CATEGORIA")
                .frame(width: Layout.categoryWidth, alignment: .leading)

            ForEach(statColumns, id: \.title) { column in
                Text(column.title)
                    .frame(width: Layout.statWidth, alignment: .leading)
            }
        }
        .font(AppFonts.caption)
        .foregroundStyle(.textTertiary)
        .padding(.horizontal, Layout.horizontalPadding)
        .padding(.vertical, 16)
        .background(Color.separator)
    }

    // Linha iPad

    /// Constrói uma linha da tabela tradicional com os dados de um atleta.
    ///
    /// - Parameters:
    ///   - athlete: Atleta cujas informações serão apresentadas.
    ///   - statistics: Dicionário contendo as médias estatísticas dos atletas.
    /// - Returns: Uma linha horizontal com informações pessoais e estatísticas.
    private func row(
        for athlete: Athlete,
        statistics: [UUID: [Skills: Double]]
    ) -> some View {

        HStack(spacing: 0) {

            athleteInformation(athlete)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(athlete.division.name.rawValue)
                .font(AppFonts.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.textTertiary)
                .frame(width: Layout.divisionWidth, alignment: .leading)

            // célula da categoria (faltava; sem ela as colunas desalinhavam)
            Text(athlete.division.category.rawValue)
                .font(AppFonts.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.textTertiary)
                .frame(width: Layout.categoryWidth, alignment: .leading)

            ForEach(statColumns, id: \.title) { column in
                Text(
                    viewModel.formattedValue(
                        for: athlete,
                        skill: column.skill,
                        in: statistics
                    )
                )
                .font(AppFonts.body)
                .fontWeight(.semibold)
                .foregroundStyle(.textPrimary)
                .frame(width: Layout.statWidth, alignment: .leading)
            }
        }
        .padding(.horizontal, Layout.horizontalPadding)
        .padding(.vertical, 20)
    }

    // Linha iPhone

    /// Constrói uma linha compacta para apresentação no iPhone.
    ///
    /// Organiza as informações do atleta na faixa superior destacada e as seis
    /// métricas estatísticas na faixa inferior.
    ///
    /// - Parameters:
    ///   - athlete: Atleta cujas informações serão apresentadas.
    ///   - isLast: Indica se o item é o último da lista para omitir o divisor final.
    /// - Returns: Uma visualização vertical contendo cabeçalho destacado e estatísticas.
    private func compactRow(for athlete: Athlete, isLast: Bool) -> some View {

        VStack(spacing: 0) {

            // Informações do atleta

            VStack(alignment: .leading, spacing: 6) {

                Text(athlete.athleteName)
                    .font(AppFonts.headline)
                    .foregroundStyle(.textPrimary)
                    .fontWeight(.bold)
                    .lineLimit(1)

                // categoria adicionada ao final do subtítulo
                Text("#\(athlete.shirtNumber) - \(athlete.athletePosition.rawValue)  ·  \(athlete.division.name.rawValue)  ·  \(athlete.division.category.rawValue)")
                    .font(AppFonts.subheadline)
                    .foregroundStyle(.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.separator)

            // Estatísticas

            HStack(spacing: 4) {

                ForEach(statColumns, id: \.title) { column in

                    VStack(spacing: 10) {

                        Text(column.title)
                            .font(AppFonts.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.textTertiary)
                            .lineLimit(1)

                        Text(
                            viewModel.formattedValue(
                                for: athlete,
                                skill: column.skill,
                                in: statistics
                            )
                        )
                        .font(AppFonts.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
            .background(Color.surface)

            // MARK: Divisor

            if !isLast {
                Divider()
                    .overlay(Color.separator)
            }
        }
    }

    // Informações do atleta

    /// Apresenta as informações básicas de identificação do atleta.
    ///
    /// - Parameter athlete: Atleta cujas informações serão apresentadas.
    /// - Returns: Nome, número da camisa e posição do atleta.
    private func athleteInformation(_ athlete: Athlete) -> some View {

        VStack(alignment: .leading, spacing: 4) {

            Text(athlete.athleteName)
                .font(AppFonts.subheadline)
                .foregroundStyle(.textPrimary)
                .lineLimit(1)

            Text("#\(athlete.shirtNumber) · \(athlete.athletePosition.rawValue)")
                .font(AppFonts.caption)
                .foregroundStyle(.textTertiary)
                .lineLimit(1)
        }
    }

    // Ações

    /// Disponibiliza as ações de edição e exclusão do atleta.
    ///
    /// - Parameter athlete: Atleta sobre o qual as ações serão executadas.
    @ViewBuilder
    private func athleteActions(for athlete: Athlete) -> some View {

        Button(role: .destructive) {
            withAnimation {
                athleteServices.deleteAthlete(
                    of: athlete,
                    context: context
                )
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



#Preview {
    TableAthlete(
        team: PreviewData.team,
        selectedDivision: nil,
        selectedCategory: nil,
        sortMetrics: .points,
        sortOrder: .descending,
        sortNameAthlete: .az
    )
    .padding()
    .background(Color(.background))
    .modelContainer(previewContainer)
}
