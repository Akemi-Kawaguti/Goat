//
//  SheetDivisionViewModel.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//

import SwiftUI
import SwiftData
import Observation

/// ViewModel observável responsável pela validação e criação de uma nova ``Division`` vinculada a um ``Team`` em ``SheetDivision``.
///
/// ### Exemplo de uso
/// ```swift
/// @State private var viewModel = SheetDivisionViewModel()
/// viewModel.division = .sub18
/// viewModel.category = .male
/// let salvou = viewModel.save(context: modelContext, team: meuTime)
/// ```
///
/// ## Topics
///
/// ### Seleção de faixa etária e categoria
/// - ``division``
/// - ``category``
/// - ``availableDivisions(for:)``
/// - ``availableCategories(for:)``
///
/// ### Validação e persistência
/// - ``canSave``
/// - ``canSave(for:)``
/// - ``divisionAlreadyExists(_:category:in:)``
/// - ``save(context:team:)``
@Observable
final class SheetDivisionViewModel {
    
    /// Faixa etária selecionada para a nova divisão.
    var division: DivisionsName?
    /// Categoria selecionada para a nova divisão.
    var category: CategoryName?
    
    /// Indica se os dois campos estão preenchidos.
    ///
    /// Use ``canSave(for:)`` para verificar também se a combinação é inédita no time.
    var canSave: Bool {
        division != nil && category != nil
    }
    
    /// Verifica se a combinação de faixa etária e categoria já pertence ao time.
    ///
    /// - Parameters:
    ///   - division: Faixa etária a consultar.
    ///   - category: Categoria da divisão.
    ///   - team: Time em que se procura a combinação.
    func divisionAlreadyExists(_ division: DivisionsName, category: CategoryName, in team: Team) -> Bool {
        team.teamDivision.contains { existing in
            existing.name == division && existing.category == category
        }
    }
    
    /// Lista as faixas etárias disponíveis na categoria selecionada.
    ///
    /// - Parameter team: Time que receberá a divisão.
    /// - Returns: Faixas livres na categoria atual ou, se nenhuma foi escolhida,
    ///   faixas com pelo menos uma categoria disponível.
    func availableDivisions(for team: Team) -> [DivisionsName] {
        DivisionsName.allCases.filter { divisionName in
            if let category {
                return !divisionAlreadyExists(divisionName, category: category, in: team)
            }
            return CategoryName.allCases.contains { cat in
                !divisionAlreadyExists(divisionName, category: cat, in: team)
            }
        }
    }
    
    /// Lista as categorias disponíveis para a faixa etária selecionada.
    ///
    /// - Parameter team: Time que receberá a divisão.
    /// - Returns: Categorias livres na faixa atual ou, se nenhuma foi escolhida,
    ///   categorias com pelo menos uma faixa etária disponível.
    func availableCategories(for team: Team) -> [CategoryName] {
        CategoryName.allCases.filter { categoryName in
            if let division {
                return !divisionAlreadyExists(division, category: categoryName, in: team)
            }
            return DivisionsName.allCases.contains { div in
                !divisionAlreadyExists(div, category: categoryName, in: team)
            }
        }
    }
    
    /// Verifica se o formulário pode criar uma divisão sem duplicar uma existente.
    ///
    /// - Parameter team: Time em que a divisão será criada.
    /// - Returns: `true` se os dois campos estão preenchidos e a combinação está disponível.
    func canSave(for team: Team) -> Bool {
        guard let division, let category else { return false }
        return !divisionAlreadyExists(division, category: category, in: team)
    }
    
    /// Cria uma nova instância de ``Division``, anexa à lista de divisões do ``Team`` e salva no SwiftData.
    ///
    /// - Parameters:
    ///   - context: Contexto do SwiftData onde a divisão será persistida.
    ///   - team: Time que receberá a nova divisão.
    /// - Returns: `true` se a divisão foi criada e salva sem erros; caso contrário, `false`.
    func save(context: ModelContext, team: Team) -> Bool {
        guard let division,
              let category,
              !divisionAlreadyExists(division, category: category, in: team) else {
            return false
        }
        
        let newDivision = Division(
            name: division,
            category: category
        )
        
        team.teamDivision.append(newDivision)
        
        context.insert(newDivision)
        
        do {
            try context.save()
            return true
        } catch {
            print("Erro ao salvar divisão: \(error)")
            return false
        }
    }
}
