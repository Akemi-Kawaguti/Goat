//
//  DivisionView.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//

import SwiftUI
import SwiftData


/// Tela de visualização das divisões vinculadas a um ``Team`` selecionado.
///
/// A grade mostra apenas as divisões da categoria selecionada em ``DivisionViewModel``.
/// Cada cartão abre o elenco em ``SelectedDivisionScreen`` e oferece a opção de exclusão
/// no menu de contexto. O cadastro em ``SheetDivision`` também está disponível com a grade vazia.
struct DivisionView : View {
    /// Time cujas divisões estão sendo visualizadas.
    let team: Team
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.modelContext) private var context
    @State private var sheetOpen = false
    @State private var viewModel = DivisionViewModel()
    @State private var divisionToDelete: Division? = nil
    @State private var openAlert = false
    @State private var toastMessage: String?
    
    private var isIpadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 16),
            count: isIpadLayout ? 4 : 2
        )
    }
    
    /// Divisões do time que correspondem à categoria ativa no seletor.
    private var filteredDivisions: [Division] {
        team.teamDivision.filter {
            $0.category.rawValue == viewModel.selectedStatus.rawValue
        }
    }
    
    private var divisionServices = DivisionServices()
    
    var body: some View {
        ZStack {
            Color(.background)
                .ignoresSafeArea()
            
            VStack(spacing: 10) {
                BannerTeam(team: team)
                    .frame(maxWidth: .infinity)
                    .padding(.top, isIpadLayout ? 32 : 20)
                if !isIpadLayout{
                    statusPicker
                        .padding(.bottom, isIpadLayout ? 16 : 12)
                }
                if !filteredDivisions.isEmpty {
                        HStack {
                            
                            Text("Divisões")
                                        .font(isIpadLayout ? AppFonts.title2 : AppFonts.title3)
                                        .foregroundStyle(.textPrimary)
                            
                            Spacer()
                            ComponentButton(
                                textButton: "Adicionar divisão",
                                action: {
                                    sheetOpen = true
                                },
                                iconeButton: "plus",
                                buttonColor: .action
                            )
                            .frame(
                                width: isIpadLayout ? 240 : 170,
                                height: isIpadLayout ? 42 : 36
                            )
                        }
                        .padding(.horizontal, isIpadLayout ? 32 : 16)
                        .padding(.top, 20)
                        .padding(.bottom, 16)
                    }

                    if filteredDivisions.isEmpty {
                        Spacer()

                        CardMatchNotExist(
                            cardTitle: "Nenhuma divisão criada nessa categoria",
                            cardDescription: "Clique no botão abaixo para adicionar uma nova divisão a esse time.",
                            cardButtonName: "Adicionar divisão",
                            action: {
                                sheetOpen = true
                            }
                        )

                        Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filteredDivisions) { division in
                                NavigationLink(value: division) {
                                    SubCard(division: division, nameDivision: division.name.rawValue)
                                        .contextMenu{
                                            Button(role: .destructive) {
                                                divisionToDelete = division
                                                openAlert.toggle()
                                               
                                            } label: {
                                                Label("Excluir", systemImage: "trash.fill")
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                                .frame(height: isIpadLayout ? 152 : 125)
                            }
                        }
                        .padding(.horizontal, isIpadLayout ? 32 : 16)
                        .padding(.bottom, 20)
                    }
                    .navigationDestination(for: Division.self) { division in
                        SelectedDivisionScreen(team: team, division: division)
                    }
                }
                
                Spacer(minLength: 16)
                
                if isIpadLayout{
                    statusPicker
                        .padding(.bottom, isIpadLayout ? 16 : 12)
                }
            }
        }
        .appAlert(
            "Excluir Divisão?",
            isPresented: $openAlert,
            presenting: divisionToDelete
        ) { division in
            Button("Voltar", role: .cancel) {}
            Button("Excluir", role: .destructive) {
                withAnimation {
                    divisionServices.deleteDivision(division, from: team, in: context)
                }
                divisionToDelete = nil
            }
        } message: { partida in
            Text("Tem certeza que deseja excluir a divisão \(divisionToDelete?.name.rawValue)? Essa ação não poderá ser desfeita")
        }
        .sheet(isPresented: $sheetOpen) {
            SheetDivision(team: team) { message in
                toastMessage = message
            }
        }
        .appToast(message: $toastMessage)
    }
    
    
    /// Alterna a categoria exibida sem modificar as divisões cadastradas.
    private var statusPicker: some View {
        Picker("Categoria", selection: $viewModel.selectedStatus) {
            ForEach(CategoryName.allCases, id: \.self) { category in
                Text(
                    category == .male ? "Masculino" : "Feminino"
                )
                .tag(category)
            }
        }
        .pickerStyle(.segmented)
        .frame(maxWidth: isIpadLayout ? 320 : 280)
        .padding(.horizontal, 16)
    }
}

#Preview {
    NavigationStack {
        DivisionView(team: PreviewData.team)
    }
    .modelContainer(previewContainer)
}

