//
//  EditTeamSheet.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 08/12/26.
//

import SwiftUI
import SwiftData
import PhotosUI

/// Formulário modal (`sheet`) responsivo para edição de um ``Team`` existente.
///
/// Mantém o mesmo layout da ``AddTeamSheet``, iniciando com a foto e o nome já cadastrados
/// na equipe selecionada.
struct EditTeamSheet: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    /// Time cujos dados o formulário permite editar.
    let team: Team

    @State private var viewModel: EditTeamViewModel
    @State private var selectedPhoto: PhotosPickerItem?

    /// Abre o formulário com os dados atuais do time.
    ///
    /// - Parameter team: Equipe que será atualizada ao confirmar a edição.
    init(team: Team) {
        self.team = team
        _viewModel = State(initialValue: EditTeamViewModel(team: team))
    }

    // Identifica o layout do iPad
    private var isIPadLayout: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: isIPadLayout ? 32 : 24) {

                    // Seleção da foto do time
                    HStack(spacing: 16) {

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {
                            Group {
                                if let data = viewModel.teamPhoto,
                                   let image = UIImage(data: data) {

                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()

                                } else {
                                    ZStack {
                                        Circle()
                                            .fill(Color.secondary.opacity(0.15))

                                        Image(systemName: "camera.fill")
                                            .font(isIPadLayout ? .title : .title2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(
                                width: isIPadLayout ? 110 : 90,
                                height: isIPadLayout ? 110 : 90
                            )
                            .clipShape(Circle())
                        }
                        .buttonStyle(.plain)

                        VStack(alignment: .leading, spacing: 6) {
                            Text(
                                viewModel.teamPhoto == nil
                                ? "Selecionar foto do time"
                                : "Alterar foto do time"
                            )
                            .font(isIPadLayout ? .title3 : .subheadline)
                            .fontWeight(.medium)

                            Text("Escolha uma imagem para representar o time.")
                                .font(isIPadLayout ? .subheadline : .caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Nome do time
                    field("Nome do time") {
                        TextField(
                            "Digite o nome do time",
                            text: $viewModel.teamName
                        )
                        .autocorrectionDisabled()
                        .inputBox()
                    }
                }
                .padding(isIPadLayout ? 32 : 24)
                .frame(maxWidth: 850, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .navigationTitle("Editar time")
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
                        if viewModel.save() {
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
        .presentationBackground(Color.background)
        .task(id: selectedPhoto) {
            guard let selectedPhoto else { return }
            await viewModel.loadPhoto(from: selectedPhoto)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// Organiza o título acima do controle de entrada, alinhado à esquerda.
    ///
    /// - Parameters:
    ///   - title: Rótulo do campo.
    ///   - content: Controle que recebe o valor informado.
    private func field<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(title)
                    .font(AppFonts.subheadlineMedium)
                    .foregroundStyle(.secondary)
                
                if viewModel.teamName.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
                    RequiredFieldWarning()
                }
            }

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}


private extension View {

    /// Aplica ao campo de nome o fundo arredondado e as margens internas do formulário.
    func inputBox() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .clipShape(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
    }
}
