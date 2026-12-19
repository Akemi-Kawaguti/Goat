//
//  AddTeamViewModel.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 03/12/26.
//



import SwiftUI
import SwiftData
import PhotosUI
import Observation

/// ViewModel observável responsável pelo estado, carregamento de imagem e persistência do cadastro de times em ``AddTeamSheet``.
///
/// ### Exemplo de uso
/// ```swift
/// @State private var viewModel = AddTeamViewModel()
/// viewModel.teamName = "Kapiva Basquete"
/// let salvou = viewModel.save(context: modelContext)
/// ```
///
/// ## Topics
///
/// ### Estado e Validação
/// - ``teamName``
/// - ``teamPhoto``
/// - ``canSave``
///
/// ### Operações
/// - ``loadPhoto(from:)``
/// - ``save(context:)``
@Observable
@MainActor
final class AddTeamViewModel {

    /// Nome digitado pelo usuário para o novo time.
    var teamName = ""
    /// Dados binários opcionais da foto selecionada para o escudo do time.
    var teamPhoto: Data?

    /// Indica se o nome do time possui caracteres válidos (desconsiderando espaços e quebras de linha).
    var canSave: Bool {
        !teamName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Carrega de forma assíncrona os dados da imagem selecionada no `PhotosPicker` e atualiza ``teamPhoto``.
    ///
    /// - Parameter item: Item selecionado pelo usuário na galeria de fotos.
    func loadPhoto(from item: PhotosPickerItem) async {
        teamPhoto = nil

        do {
            teamPhoto = try await item.loadTransferable(type: Data.self)
        } catch {
            print("Erro ao carregar foto do time: \(error)")
        }
    }

    /// Valida o formulário, cria uma nova instância de ``Team`` e salva no contexto do SwiftData.
    ///
    /// Caso ocorra erro ao persistir no banco, desfaz a inserção removendo a instância do contexto.
    ///
    /// - Parameter context: Contexto do SwiftData onde o time será inserido e salvo.
    /// - Returns: `true` se o time foi validado e salvo com sucesso; caso contrário, `false`.
    func save(context: ModelContext) -> Bool {

        guard canSave else {
            return false
        }

        let team = Team(
            teamPhoto: teamPhoto,
            teamName: teamName.trimmingCharacters(in: .whitespacesAndNewlines),
            teamDivision: []
        )

        context.insert(team)

        do {
            try context.save()
            return true
        } catch {
            context.delete(team)
            print("Erro ao salvar time: \(error)")
            return false
        }
    }
}

