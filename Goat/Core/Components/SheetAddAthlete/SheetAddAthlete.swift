//
//  ButtonAddAthlete.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 03/12/26.
//

import SwiftUI
import SwiftData
import PhotosUI


/// Formulário para cadastrar ou editar um atleta do time em uma apresentação modal.
///
/// `SheetAddAthlete` permite selecionar uma foto da galeria (`PhotosPicker`), preencher nome,
/// data de nascimento, número da camisa, posição (``Positions``) e divisão (``Division``) vinculada
/// ao ``Team`` recebido. A validação dos campos e a persistência no `ModelContext` são gerenciadas
/// por ``SheetAddAthleteViewModel``.
///
/// ### Exemplo de uso
/// ```swift
/// .sheet(isPresented: $showingAddAthlete) {
///     SheetAddAthlete(team: selectedTeam)
/// }
/// ```
///
/// ## Topics
///
/// ### Configuração
/// - ``team``
/// - ``preselectedDivision``
/// - ``athleteEditing``
/// - ``onAdd``
struct SheetAddAthlete: View {
    
    /// Enum que define qual dado será utilizado em um determinado campo obrigatório
    private enum RequiredFieldType {
        case athleteName
        case shirtNumber
        case position
        case notRequired
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    /// Time ao qual o novo atleta será vinculado e de onde as divisões disponíveis são listadas.
    let team: Team
    /// Divisão que fixa os seletores de categoria e divisão quando o formulário é aberto pelo elenco.
    var preselectedDivision: Division? = nil
    /// Atleta existente em edição. Quando `nil`, o formulário opera em modo de criação.
    var athleteEditing: Athlete? = nil
    /// Callback acionado após adicionar um novo atleta com sucesso, recebendo a mensagem de confirmação.
    var onAdd: ((String) -> Void)? = nil
    
    /// ViewModel responsável pelo estado, validação e salvamento do formulário.
    @State private var viewModel = SheetAddAthleteViewModel()
    /// Item selecionado no `PhotosPicker` antes de ser convertido para `Data`.
    @State private var selectedPhoto: PhotosPickerItem?
    

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    HStack(spacing: 12) {
                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {
                            Group {
                                if let athletePhoto = viewModel.athletePhoto,
                                   let image = UIImage(data: athletePhoto) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                } else {
                                    Image(systemName: "camera.fill")
                                        .font(.title2)
                                        .foregroundStyle(.gray)
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                        .background(Color.secondary.opacity(0.15))
                                }
                            }
                            .frame(width: 90, height: 90)
                            .clipShape(Circle())
                            
                        }

                        Text(viewModel.athletePhoto == nil ? "Selecionar foto do atleta" : "Alterar foto do atleta")
                            .font(AppFonts.callout)
                            
                    }

                    field("Nome do atleta", type: .athleteName) {
                        TextField("Nome do atleta", text: $viewModel.athleteName)
                            .inputBox()
                    }

                    HStack(spacing: 20) {

                        field("Data de nascimento") {
                            DatePicker(
                                "Data de nascimento",
                                selection: $viewModel.birthDate,
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .environment(\.locale, Locale(identifier: "pt-BR"))
                        }
                    }

                    field("Número da camisa", type: .shirtNumber) {
                        TextField("0", text: $viewModel.shirtNumber)
                            .keyboardType(.asciiCapableNumberPad)
                            .autocorrectionDisabled()
                            .onChange(of: viewModel.shirtNumber) { _, newValue in
                                viewModel.sanitizeShirtNumber(newValue)
                            }
                            .inputBox(isInvalid: viewModel.shirtNumberError != nil)

                        if let shirtNumberError = viewModel.shirtNumberError {
                            Text(shirtNumberError)
                                .font(AppFonts.caption)
                                .foregroundStyle(.red)
                        }
                    }

                    field("Posição", type: .position) {
                        CustomPicker(
                            title: "Selecione uma posição",
                            options: Positions.allCases,
                            selection: $viewModel.athletePosition
                        )
                    }
                    
                    field("Categoria") {
                        let isCategoryLocked = preselectedDivision != nil

                        CustomPicker(
                            title: "Selecione uma categoria",
                            options: CategoryName.allCases,
                            selection: $viewModel.athleteCategory
                        )
                        .disabled(isCategoryLocked)
                        .opacity(isCategoryLocked ? 0.6 : 1.0)
                    }
                    
                    field("Divisão") {
                        // filtra as divisões de acordo com a categoria selecionada
                        let filteredDivision = team.teamDivision.filter { division in
                            guard let selectedCategory = viewModel.athleteCategory else {
                                return false
                            }
                            return division.category == selectedCategory
                        }

                        let isDivisionDisabled = preselectedDivision != nil || viewModel.athleteCategory == nil || filteredDivision.isEmpty

                        CustomPickerOptional(
                            title: (viewModel.athleteCategory != nil && filteredDivision.isEmpty)
                                ? "Nenhuma divisão nesta categoria"
                                : "Selecione uma divisão",
                            options: filteredDivision,
                            selection: $viewModel.athleteDivision,
                            label: { $0.name.rawValue }
                        )
                        .disabled(isDivisionDisabled)
                        .opacity(isDivisionDisabled ? 0.6 : 1.0)
                    }
                }
                .padding(24)
                .frame(maxWidth: 850, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .background(Color.background)
            .navigationTitle(athleteEditing == nil ? "Adicionar atleta" : "Editar atleta")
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
                        let athleteName = viewModel.athleteName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if viewModel.save(context: modelContext, team: team, editing: athleteEditing) {
                            if athleteEditing == nil {
                                onAdd?("O atleta \(athleteName) foi adicionado")
                            }
                            dismiss()
                        }
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .tint(.action)
                    .disabled(!viewModel.canSave)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .presentationBackground(Color.background)
        .task(id: selectedPhoto) {
            guard let selectedPhoto else { return }
            await viewModel.loadPhoto(from: selectedPhoto)
        }
        .onChange(of: viewModel.athleteCategory) { oldValue, newValue in
            if preselectedDivision == nil,
               oldValue != newValue,
               viewModel.athleteDivision?.category != newValue {
                viewModel.athleteDivision = nil
            }
        }
        .onAppear {
            if let athleteEditing {
                viewModel.configure(with: athleteEditing, in: team)
            } else if let preselectedDivision {
                viewModel.athleteCategory = preselectedDivision.category
                viewModel.athleteDivision = preselectedDivision
            }
        }
            }

    /// Constrói um campo de formulário padronizado com título superior em estilo de legenda.
    ///
    /// - Parameters:
    ///   - title: Rótulo descritivo exibido acima do componente de entrada.
    ///   - requiredFieldType: Tipo do campo obrigatório, se não obrigatório, recebe `.notRequired` por padrão
    ///   - content: Conteúdo visual do campo de entrada construído via `@ViewBuilder`.
    /// - Returns: Uma visualização vertical alinhada à esquerda contendo o rótulo e o campo.
    private func field<Content: View>(
        _ title: String,
        type requiredFieldType: RequiredFieldType = .notRequired,
        @ViewBuilder content: () -> Content
    ) -> some View {
        
        let requiredLabelCondition = {
            switch requiredFieldType {
            case .athleteName:
                viewModel.athleteName.trimmingCharacters(in: .whitespacesAndNewlines) == ""
            case .shirtNumber:
                viewModel.shirtNumber.trimmingCharacters(in: .whitespacesAndNewlines) == ""
            case .position:
                viewModel.athletePosition == nil
            case .notRequired:
                false
            }
        }
        
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(title)
                    .font(AppFonts.subheadlineMedium)
                    .foregroundStyle(.secondary)
                
                if requiredLabelCondition() {
                    RequiredFieldWarning()
                }
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension View {
    /// Aplica o estilo visual padrão de caixa de entrada do formulário.
    ///
    /// - Parameter isInvalid: Exibe uma borda vermelha quando o campo contém um valor inválido.
    /// - Returns: O campo com fundo arredondado e indicação visual de erro.
    func inputBox(isInvalid: Bool = false) -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.separator)
            .clipShape(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isInvalid ? Color.red : Color.clear, lineWidth: 1)
            )
    }
}

#Preview {
    SheetAddAthlete(team: PreviewData.team)
        .modelContainer(previewContainer)
}
