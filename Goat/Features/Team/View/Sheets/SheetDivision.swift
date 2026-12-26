//
//  SheetDivision.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//

import SwiftUI
import SwiftData

/// Formulário modal (`sheet`) para adicionar uma nova ``Division`` a um ``Team`` existente.
///
/// Utiliza seletores ``CustomPicker`` para escolha da faixa etária (``DivisionsName``) e da
/// categoria (``CategoryName``), persistindo a divisão por meio de ``SheetDivisionViewModel``.
struct SheetDivision: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    /// Time ao qual a nova divisão será adicionada.
    let team: Team
    /// Callback acionado após salvar a nova divisão com sucesso, recebendo a mensagem de confirmação.
    var onAdd: ((String) -> Void)? = nil
    
    /// Seleções que determinam quais combinações de faixa etária e categoria ainda estão disponíveis.
    @State   var viewModel = SheetDivisionViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    let availableDivisions = viewModel.availableDivisions(for: team)
                    let availableCategories = viewModel.availableCategories(for: team)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text("Divisão")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if viewModel.division == nil {
                                RequiredFieldWarning()
                            }
                        }

                        CustomPicker(
                            title: "Selecione uma divisão",
                            options: availableDivisions,
                            selection: $viewModel.division
                        )
                        .disabled(availableDivisions.isEmpty)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top) {
                            Text("Categoria")
                                .font(AppFonts.subheadlineMedium)
                                .foregroundStyle(Color.textSecondary)
                            
                            if viewModel.category == nil {
                                RequiredFieldWarning()
                            }
                        }

                        CustomPicker(
                            title: "Selecione uma categoria",
                            options: availableCategories,
                            selection: $viewModel.category
                        )
                        .disabled(availableCategories.isEmpty)
                    }
                    
                    if availableDivisions.isEmpty && availableCategories.isEmpty {
                        Text("Todas as divisões e categorias já foram criadas para este time.")
                            .font(AppFonts.footnote)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .padding(24)
                .frame(maxWidth: 850, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .navigationTitle("Adicionar divisão")
            .navigationBarTitleDisplayMode(.inline)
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
                    Button {
                        let divisionName = viewModel.division?.rawValue ?? ""
                        let categoryName = viewModel.category?.rawValue ?? ""
                        if viewModel.save(context: modelContext, team: team) {
                            onAdd?("A divisão \(divisionName) (\(categoryName)) foi adicionada")
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .tint(.action)
                    .disabled(!viewModel.canSave(for: team))
                }
            }
        }
        .presentationBackground(Color.background)
        }
    }

#Preview {
SheetDivision(team: PreviewData.team)
}
