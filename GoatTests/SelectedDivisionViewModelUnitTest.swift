//
//  SelectedDivisionViewModelUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct SelectedDivisionViewModelUnitTest {

    /// Cria um container em memória isolado para instanciar os modelos SwiftData nos testes.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testFiltragemPorDivisao() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = SelectedDivisionViewModel()

        let sub15 = Division(name: .sub15, category: .male)
        let sub18 = Division(name: .sub18, category: .male)
        let emptySub20 = Division(name: .sub20, category: .female)

        let athleteSub15A = Athlete(athleteName: "Zeca", birthDate: .now, shirtNumber: 23, athletePosition: .shootingGuard, division: sub15)
        let athleteSub15B = Athlete(athleteName: "Lucas", birthDate: .now, shirtNumber: 7, athletePosition: .smallForward, division: sub15)
        let athleteSub18 = Athlete(athleteName: "Pedro", birthDate: .now, shirtNumber: 15, athletePosition: .center, division: sub18)

        context.insert(sub15)
        context.insert(sub18)
        context.insert(emptySub20)
        context.insert(athleteSub15A)
        context.insert(athleteSub15B)
        context.insert(athleteSub18)
        try context.save()

        let all = [athleteSub15A, athleteSub15B, athleteSub18]

        // Deve retornar apenas os atletas vinculados à Sub-15
        let sub15Result = viewModel.filteredAndSortedAthletes(of: all, to: sub15)
        #expect(sub15Result.count == 2)
        #expect(sub15Result.allSatisfy { $0.division.id == sub15.id })

        // Divisão sem atletas ou entrada vazia deve retornar array vazio
        #expect(viewModel.filteredAndSortedAthletes(of: all, to: emptySub20).isEmpty)
        #expect(viewModel.filteredAndSortedAthletes(of: [], to: sub15).isEmpty)
    }

    @Test func testOrdenacaoPorNumeroCamisa() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = SelectedDivisionViewModel()

        let sub15 = Division(name: .sub15, category: .male)
        let sub18 = Division(name: .sub18, category: .male)

        let shirt23 = Athlete(athleteName: "Zeca", birthDate: .now, shirtNumber: 23, athletePosition: .shootingGuard, division: sub15)
        let shirt7 = Athlete(athleteName: "Lucas", birthDate: .now, shirtNumber: 7, athletePosition: .smallForward, division: sub15)
        let shirt15 = Athlete(athleteName: "Pedro", birthDate: .now, shirtNumber: 15, athletePosition: .center, division: sub15)
        let athleteFromAnotherDivision = Athlete(athleteName: "Outro", birthDate: .now, shirtNumber: 1, athletePosition: .pointGuard, division: sub18)

        context.insert(sub15)
        context.insert(sub18)
        for athlete in [shirt23, shirt7, shirt15, athleteFromAnotherDivision] {
            context.insert(athlete)
        }
        try context.save()

        let all = [shirt23, shirt7, shirt15, athleteFromAnotherDivision]

        // 1. Menor número de camisa para o maior (.smallerShirt)
        viewModel.selectedOrder = .smallerShirt
        let ascending = viewModel.filteredAndSortedAthletes(of: all, to: sub15)
        #expect(ascending.map(\.shirtNumber) == [7, 15, 23])

        // 2. Maior número de camisa para o menor (.largestShirt)
        viewModel.selectedOrder = .largestShirt
        let descending = viewModel.filteredAndSortedAthletes(of: all, to: sub15)
        #expect(descending.map(\.shirtNumber) == [23, 15, 7])
    }

    @Test func testOrdenacaoAlfabetica() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = SelectedDivisionViewModel()

        // O padrão inicial deve ser ordem alfabética crescente (.alphabeticalAZ)
        #expect(viewModel.selectedOrder == .alphabeticalAZ)

        let sub15 = Division(name: .sub15, category: .male)
        let zeca = Athlete(athleteName: "Zeca", birthDate: .now, shirtNumber: 23, athletePosition: .shootingGuard, division: sub15)
        let ana = Athlete(athleteName: "Ana", birthDate: .now, shirtNumber: 10, athletePosition: .pointGuard, division: sub15)
        let lucas = Athlete(athleteName: "Lucas", birthDate: .now, shirtNumber: 7, athletePosition: .smallForward, division: sub15)

        context.insert(sub15)
        context.insert(zeca)
        context.insert(ana)
        context.insert(lucas)
        try context.save()

        let all = [zeca, ana, lucas]

        // 1. Ordem alfabética A -> Z (.alphabeticalAZ)
        let orderAZ = viewModel.filteredAndSortedAthletes(of: all, to: sub15)
        #expect(orderAZ.map(\.athleteName) == ["Ana", "Lucas", "Zeca"])

        // 2. Ordem alfabética Z -> A (.alphabeticalZA)
        viewModel.selectedOrder = .alphabeticalZA
        let orderZA = viewModel.filteredAndSortedAthletes(of: all, to: sub15)
        #expect(orderZA.map(\.athleteName) == ["Zeca", "Lucas", "Ana"])
    }
}
