//
//  SelectedDivisionViewModel.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 07/12/26.
//

import Foundation
import SwiftData

/// ViewModel observável responsável pela filtragem e ordenação dos atletas exibidos em ``SelectedDivisionScreen``.
///
/// ### Exemplo de uso
/// ```swift
/// @State private var viewModel = SelectedDivisionViewModel()
/// viewModel.selectedOrder = .smallerShirt
/// let elenco = viewModel.filteredAndSortedAthletes(de: athletes, para: division)
/// ```
///
/// ## Topics
///
/// ### Ordenação e Filtragem
/// - ``selectedOrder``
/// - ``SortingType``
/// - ``filteredAndSortedAthletes(de:para:)``
@Observable
final class SelectedDivisionViewModel {
    
    /// Critério de ordenação ativo para o elenco da divisão. O padrão é ``SortingType/alphabeticalAZ``.
    var selectedOrder: SortingType = .alphabeticalAZ
    
    /// Critérios de ordenação disponíveis para a lista de atletas da divisão.
    enum SortingType {
        /// Ordena do maior para o menor número de camisa.
        case largestShirt
        /// Ordena do menor para o maior número de camisa.
        case smallerShirt
        /// Ordena pelo nome do atleta em ordem alfabética crescente (`A` até `Z`).
        case alphabeticalAZ
        /// Ordena pelo nome do atleta em ordem alfabética decrescente (`Z` até `A`).
        case alphabeticalZA
    }
    
    /// Filtra a coleção global de atletas pela divisão informada e aplica a ordenação definida em ``selectedOrder``.
    ///
    /// - Parameters:
    ///   - todosAtletas: Lista de todos os atletas consultados no SwiftData.
    ///   - divisaoAtual: Divisão (``Division``) utilizada como critério de filtro.
    /// - Returns: Array de ``Athlete`` pertencentes à divisão e ordenados conforme o critério selecionado.
    func filteredAndSortedAthletes(of allAthletes: [Athlete], to actualDivision: Division) -> [Athlete] {
        //filtrando os atletas
        let filtered = allAthletes.filter { (athlete: Athlete) -> Bool in
            athlete.division.id == actualDivision.id
        }

        //ordenar os atletas
        switch selectedOrder {
        case .smallerShirt:
            return filtered.sorted { $0.shirtNumber < $1.shirtNumber }
        case .largestShirt:
            return filtered.sorted { $0.shirtNumber > $1.shirtNumber }
        case .alphabeticalAZ:
            return filtered.sorted { $0.athleteName < $1.athleteName }
        case .alphabeticalZA:
            return filtered.sorted { $0.athleteName > $1.athleteName }
        }
    }
}
