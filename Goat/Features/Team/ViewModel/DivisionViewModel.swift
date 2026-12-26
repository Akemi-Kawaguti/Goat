//
//  DivisionViewModel.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//
import SwiftUI

/// Controla o filtro de categoria da grade de divisões de um time.
///
/// Em ``DivisionView``, alterar ``selectedStatus`` muda apenas as divisões exibidas.
/// Para reclassificar uma divisão, use ``female(_:)`` ou ``male(_:)``.
@Observable
final class DivisionViewModel {

    /// Categoria exibida na grade. A seleção inicial é a masculina.
    var selectedStatus: CategoryName = .male

    /// Serviço que aplica as mudanças de categoria às divisões.
    private let service: DivisionServices

    /// Prepara o filtro e as ações de mudança de categoria.
    ///
    /// - Parameter service: Serviço usado para atualizar a divisão selecionada.
    init(service: DivisionServices = DivisionServices()) {
        self.service = service
    }

    /// Mensagem para uma grade sem divisões na categoria selecionada.
    var emptyTitle: String {
        switch selectedStatus {
        case .male: "Nenhuma divisão masculina"
        case .female: "Nenhuma divisão feminina"
        }
    }

    /// Transfere a divisão para a categoria feminina, mantendo o filtro atual.
    ///
    /// - Parameter division: Divisão do time a reclassificar.
    func female(_ division: Division) {
        service.changeDivisionStatus(to: division, category: .female)
    }

    /// Transfere a divisão para a categoria masculina, mantendo o filtro atual.
    ///
    /// - Parameter division: Divisão do time a reclassificar.
    func male(_ division: Division) {
        service.changeDivisionStatus(to: division, category: .male)
    }
}
