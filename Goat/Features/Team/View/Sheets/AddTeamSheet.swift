//
//  AddTeamSheet.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 03/12/26.
//


import SwiftUI
import SwiftData
import PhotosUI

/// Formulário modal (`sheet`) responsivo para criação de um novo ``Team``.
///
/// Permite escolher uma imagem na fototeca via `PhotosPicker` e informar o nome da equipe,
/// delegando o carregamento assíncrono da foto, a validação e o salvamento no SwiftData
/// para ``AddTeamViewModel``.
struct AddTeamSheet: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var viewModel = AddTeamViewModel()
    @State private var selectedPhoto: PhotosPickerItem?

    /// Callback acionado após salvar o novo time com sucesso, recebendo a mensagem de confirmação.
    var onAdd: ((String) -> Void)? = nil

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
                                            .font(isIPadLayout ? AppFonts.title1 : AppFonts.title2)
                                            .foregroundStyle(.primary)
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
                            .font(isIPadLayout ? AppFonts.callout : AppFonts.callout)
                            .fontWeight(.medium)

                            Text("Escolha uma imagem para representar o time.")
                                .font(isIPadLayout ? AppFonts.subheadline : AppFonts.caption)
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
            .navigationTitle("Adicionar time")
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
                        let teamName = viewModel.teamName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if viewModel.save(context: modelContext) {
                            onAdd?("O time \(teamName) foi adicionado")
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

// Estilo dos campos
private extension View {

    /// Aplica ao campo de nome o fundo arredondado e as margens internas do formulário.
    func inputBox() -> some View {
        self
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.separator))
            .clipShape(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
    }
}


#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)

    let container = try! ModelContainer(
        for: Team.self,
        configurations: config
    )

    return AddTeamSheet()
        .modelContainer(container)
}
