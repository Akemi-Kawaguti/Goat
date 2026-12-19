//
//  CardMatchUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct CardMatchUnitTest {

    /// Cria um container em memória isolado para instanciar os modelos SwiftData nos testes.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testReturnDateFormatting() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        let calendar = Calendar.current
        let data1 = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 8, hour: 14, minute: 30)))
        let data2 = try #require(calendar.date(from: DateComponents(year: 2027, month: 3, day: 5, hour: 9, minute: 0)))

        let match1 = Matches(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: data1,
            division: division,
            status: .future
        )
        let match2 = Matches(
            team: team,
            opponentTeam: "Falcões",
            championship: "Liga Nacional",
            date: data2,
            division: division,
            status: .future
        )
        context.insert(match1)
        context.insert(match2)
        try context.save()

        #expect(returnDate(in: match1) == "08/12/2026")
        #expect(returnDate(in: match2) == "05/03/2027")
    }
}
