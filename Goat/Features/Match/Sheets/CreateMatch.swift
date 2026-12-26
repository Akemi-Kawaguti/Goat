//
//  CreateMatch.swift
//  Goat
//
//  Created by Andre on 02/12/26.
//

import SwiftUI
import SwiftData

/// Formulário modal (`sheet`) utilizado tanto para criar uma nova partida quanto para editar uma existente.
///
/// Quando ``match`` é `nil`, o formulário Adicionar Partida insere um registro
/// com status ``Status/future`` via ``MatchesService``. Quando ``match`` recebe uma instância existente,
/// preenche os campos atuais e atualiza o confronto correspondente.
struct CreateMatch: View {
    /// Cria a partida ou aplica as alterações aos dados do confronto atual.
    private var matchService = MatchesService()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    /// Times em ordem alfabética. O primeiro é a opção inicial na criação.
    @Query(sort: \Team.teamName) private var teams: [Team]
    
    /// Partida em edição. Quando `nil`, o formulário cria uma nova partida.
    var match: Matches? = nil
    /// Recebe a mensagem de confirmação ao adicionar uma partida, antes de fechar o formulário.
    var onAdd: ((String) -> Void)? = nil
    /// Time cujas divisões ficam disponíveis para o confronto.
    @State private var selectedTeam: Team?
    /// Categoria que restringe as divisões disponíveis para o time.
    @State private var selectedCategory: CategoryName?
    /// Divisão que determina o elenco da partida. Mudar o time ou a categoria pode substituir a seleção.
    @State private var selectedDivision: Division?
    /// Nome do adversário usado no confronto e na confirmação de criação.
    @State private var opponent = ""
    /// Nome obrigatório do campeonato ao qual a partida pertence.
    @State private var championsShip = ""
    /// Data do confronto, inicialmente a data atual para novas partidas.
    @State private var selectedDate = Date.now

    /// Divisões do time selecionado filtradas pela categoria escolhida.
    private var filteredDivisions: [Division] {
        guard let selectedTeam, let selectedCategory else {
            return []
        }
        return selectedTeam.teamDivision.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Nome do time")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if selectedTeam == nil {
                                RequiredFieldWarning()
                            }
                        }
                        
                        CustomPickerOptional(
                            title: "Selecione o time",
                            options: teams,
                            selection: $selectedTeam,
                            label: { $0.teamName },
                            checkmarkColor: .action
                        )
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Categoria")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if selectedCategory == nil {
                                RequiredFieldWarning()
                            }
                        }

                        CustomPicker(
                            title: "Selecione uma categoria",
                            options: CategoryName.allCases,
                            selection: $selectedCategory
                        )
                        .disabled(selectedTeam == nil)
                        .opacity(selectedTeam == nil ? 0.6 : 1.0)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Divisão")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if selectedDivision == nil {
                                RequiredFieldWarning()
                            }
                        }

                        CustomPickerOptional(
                            title: (selectedCategory != nil && filteredDivisions.isEmpty)
                                ? "Nenhuma divisão nesta categoria"
                                : "Selecione uma divisão",
                            options: filteredDivisions,
                            selection: $selectedDivision,
                            label: { $0.name.rawValue },
                            checkmarkColor: .action
                        )
                        .disabled(selectedCategory == nil || filteredDivisions.isEmpty)
                        .opacity(selectedCategory == nil || filteredDivisions.isEmpty ? 0.6 : 1.0)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Nome do adversário")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if opponent.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
                                RequiredFieldWarning()
                            }
                        }

                        TextField("Digite aqui o nome adversário", text: $opponent)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.surfaceSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Nome do campeonato")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if championsShip.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
                                RequiredFieldWarning()
                            }
                        }

                        TextField("Digite aqui o nome campeonato", text: $championsShip)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .frame(height: 60)
                            .background(Color.surfaceSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Data da partida")
                            .font(AppFonts.subheadlineMedium)
                            .foregroundStyle(Color.textSecondary)
                        HStack {
                            DatePicker("Data", selection: $selectedDate, displayedComponents: .date)
                                .labelsHidden()
                                .environment(\.locale, Locale(identifier: "pt-BR"))
                            Spacer()
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle(match == nil ? "Adicionar Partida" : "Editar Partida")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let match {
                    selectedTeam = match.existingTeam(in: teams)
                    selectedCategory = match.division.category
                    selectedDivision = match.division
                    opponent = match.opponentTeam
                    championsShip = match.championship
                    selectedDate = match.date
                }
                if match == nil && selectedTeam == nil {
                    selectedTeam = teams.first
                }
                if selectedCategory == nil {
                    selectedCategory = selectedTeam?.teamDivision.first?.category
                }
                if selectedDivision == nil, let selectedTeam, let selectedCategory {
                    selectedDivision = selectedTeam.teamDivision.first { $0.category == selectedCategory }
                }
            }
            .onChange(of: selectedTeam) { _, newTeam in
                guard let newTeam else {
                    selectedCategory = nil
                    selectedDivision = nil
                    return
                }

                if let currentDivision = selectedDivision,
                   newTeam.teamDivision.contains(where: { $0.id == currentDivision.id }),
                   currentDivision.category == selectedCategory {
                    return
                }

                if let currentCategory = selectedCategory,
                   let matchingDivision = newTeam.teamDivision.first(where: { $0.category == currentCategory }) {
                    selectedDivision = matchingDivision
                } else {
                    let firstDivision = newTeam.teamDivision.first
                    selectedCategory = firstDivision?.category
                    selectedDivision = firstDivision
                }
            }
            .onChange(of: selectedCategory) { _, newCategory in
                guard let newCategory else {
                    selectedDivision = nil
                    return
                }

                if selectedDivision?.category != newCategory {
                    selectedDivision = selectedTeam?.teamDivision.first { $0.category == newCategory }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.primary)
                    }
                    .tint(.primary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("", systemImage: "checkmark") {
                        guard let selectedTeam, let selectedDivision else { return }
                        if let match {
                            matchService.updateChampionshipName(in: match, to: championsShip)
                            matchService.updateOpponentName(in: match, to: opponent)
                            matchService.updateTeam(in: match, to: selectedTeam)
                            matchService.updateDivision(in: match, to: selectedDivision)
                            matchService.updateDate(in: match, to: selectedDate)
                        } else {
                            matchService.createMatch(
                                team: selectedTeam,
                                opponentTeam: opponent,
                                championship: championsShip,
                                date: selectedDate,
                                division: selectedDivision,
                                status: .future,
                                in: context
                            )
                        }
                        try? context.save()
                        if match == nil {
                            let opponentName = opponent.trimmingCharacters(in: .whitespacesAndNewlines)
                            onAdd?("A partida contra \(opponentName) foi adicionada")
                        }
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .tint(.action)
                    .disabled(selectedTeam == nil || selectedCategory == nil || selectedDivision == nil || opponent.isEmpty || championsShip.isEmpty)
                }
            }
        }
        .presentationBackground(Color.background)
        .scrollDismissesKeyboard(.interactively)
    }
}

#Preview {
    CreateMatch()
        .modelContainer(previewContainer)
}
