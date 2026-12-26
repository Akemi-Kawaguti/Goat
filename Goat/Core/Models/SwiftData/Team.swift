//
//  Team.swift
//  Goat
//
//  Created by Andre on 27/11/26.
//

import SwiftData
import Foundation

/// Modelo persistente do SwiftData que representa uma equipe cadastrada no aplicativo.
///
/// Reúne o nome e escudo/foto do time, a data de criação utilizada na ordenação,
/// suas divisões (``Division``) e a coleção de atletas vinculados (``Athlete``).
@Model
class Team {
    /// Identificador único do time.
    var id: UUID
    /// Dados binários opcionais do escudo ou foto da equipe.
    var teamPhoto: Data?
    /// Nome de exibição do time.
    var teamName: String
    /// Lista de divisões cadastradas para este time.
    var teamDivision: [Division]
    /// Data e hora em que o time foi criado no sistema.
    var criationDate: Date

    /// A exclusão do time preserva as partidas e suas estatísticas.
    @Relationship(deleteRule: .nullify, inverse: \Matches.team)
    var matches: [Matches] = []

    /// Lista de atletas diretamente vinculados ao time (com regra de exclusão `.nullify`).
    @Relationship(deleteRule: .nullify, inverse: \Athlete.team)
    var athletes: [Athlete] = []

    /// Cria uma nova instância de ``Team`` registrando automaticamente a data de criação atual.
    ///
    /// - Parameters:
    ///   - teamPhoto: Dados binários opcionais da imagem do time. O padrão é `nil`.
    ///   - teamName: Nome do time.
    ///   - teamDivision: Coleção inicial de divisões (``Division``) do time.
    init(
        teamPhoto: Data? = nil,
        teamName: String,
        teamDivision: [Division]
    ) {
        self.id = UUID()
        self.teamPhoto = teamPhoto
        self.teamName = teamName
        self.teamDivision = teamDivision
        self.criationDate = Date()
    }
}
