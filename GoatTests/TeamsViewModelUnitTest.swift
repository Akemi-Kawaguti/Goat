//
//  TeamsViewModelUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct TeamsViewModelUnitTest {

    /// Cria um container em memória isolado para instanciar os modelos SwiftData nos testes.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testOrdenarPorDataCriacao() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = TeamsViewModel()

        // Critério padrão deve iniciar em .mostRecent
        #expect(viewModel.selectedOrder == .mostRecent)

        let oldTeam = Team(teamName: "Time Antigo", teamDivision: [])
        let mediumTeam = Team(teamName: "Time Médio", teamDivision: [])
        let recentTeam = Team(teamName: "Time Recente", teamDivision: [])

        oldTeam.criationDate = Date(timeIntervalSince1970: 1_796_700_000)
        mediumTeam.criationDate = Date(timeIntervalSince1970: 1_796_800_000)
        recentTeam.criationDate = Date(timeIntervalSince1970: 1_796_900_000)

        context.insert(oldTeam)
        context.insert(mediumTeam)
        context.insert(recentTeam)
        try context.save()

        let originalList = [mediumTeam, oldTeam, recentTeam]

        // 1. Mais recente primeiro (.mostRecent)
        viewModel.selectedOrder = .mostRecent
        let mostRecents = viewModel.sort(originalList)
        #expect(mostRecents.map(\.teamName) == ["Time Recente", "Time Médio", "Time Antigo"])

        // 2. Mais antiga primeiro (.oldest)
        viewModel.selectedOrder = .oldest
        let oldests = viewModel.sort(originalList)
        #expect(oldests.map(\.teamName) == ["Time Antigo", "Time Médio", "Time Recente"])
    }

    @Test func testOrdenarAlfabetica() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = TeamsViewModel()

        // Lista vazia deve retornar array vazio sem erros
        #expect(viewModel.sort([]).isEmpty)

        let teamZ = Team(teamName: "Zebras", teamDivision: [])
        let teamA = Team(teamName: "Alpha", teamDivision: [])
        let teamK = Team(teamName: "Kapiva", teamDivision: [])

        context.insert(teamZ)
        context.insert(teamA)
        context.insert(teamK)
        try context.save()

        let originalList = [teamZ, teamA, teamK]

        // 1. Ordem alfabética A -> Z (.alphabeticalAZ)
        viewModel.selectedOrder = .alphabeticalAZ
        let orderAZ = viewModel.sort(originalList)
        #expect(orderAZ.map(\.teamName) == ["Alpha", "Kapiva", "Zebras"])

        // 2. Ordem alfabética Z -> A (.alphabeticalZA)
        viewModel.selectedOrder = .alphabeticalZA
        let orderZA = viewModel.sort(originalList)
        #expect(orderZA.map(\.teamName) == ["Zebras", "Kapiva", "Alpha"])
    }
}
