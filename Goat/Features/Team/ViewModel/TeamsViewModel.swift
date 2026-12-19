//
//  TeamsViewModel.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 03/12/26.
//

import Foundation
import SwiftData

/// ViewModel observável responsável pelo estado e lógica de ordenação da listagem de times em `TeamsScreen`.
///
/// Mantém o critério ativo em ``selectedOrder`` e ordena coleções de ``Team`` por data de criação
/// ou ordem alfabética do nome da equipe.
///
/// ### Exemplo de uso
/// ```swift
/// @State private var viewModel = TeamsViewModel()
///
/// viewModel.selectedOrder = .alphabeticalAZ
/// let timesOrdenados = viewModel.sort(teams)
/// ```
///
/// ## Topics
///
/// ### Ordenação
/// - ``selectedOrder``
/// - ``SortingType``
/// - ``sort(_:)``
@Observable
final class TeamsViewModel {
    
    /// Critério de ordenação atualmente selecionado pelo usuário. O padrão é ``SortingType/mostRecent``.
    var selectedOrder: SortingType = .mostRecent
    
    /// Opções de classificação disponíveis para a lista de times.
    enum SortingType {
        /// Ordena da equipe criada mais recentemente para a mais antiga.
        case mostRecent
        /// Ordena da equipe criada há mais tempo para a mais recente.
        case oldest
        /// Ordena pelo nome do time em ordem alfabética crescente (`A` até `Z`).
        case alphabeticalAZ
        /// Ordena pelo nome do time em ordem alfabética decrescente (`Z` até `A`).
        case alphabeticalZA
    }
    

    /// Retorna uma nova lista de times ordenada de acordo com ``selectedOrder``.
    ///
    /// - Parameter teams: Array original de ``Team`` obtido da consulta do SwiftData.
    /// - Returns: Novo array de ``Team`` classificado pelo critério ativo.
    func sort(_ teams: [Team]) -> [Team] {
        switch selectedOrder {
        case .mostRecent:
            return teams.sorted { $0.criationDate > $1.criationDate }
        case .oldest:
            return teams.sorted { $0.criationDate < $1.criationDate }
        case .alphabeticalAZ:
            return teams.sorted { $0.teamName < $1.teamName }
        case .alphabeticalZA:
            return teams.sorted { $0.teamName > $1.teamName }
        }
    }
}
