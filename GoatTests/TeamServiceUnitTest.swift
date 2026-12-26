//
//  TeamServiceUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct TeamServiceUnitTest {
    let teamService = TeamService()

    /// Cria um container em memória isolado para cada teste.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testUpdateTeamName() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let team = Team(teamName: "Kapiva", teamDivision: [])
        context.insert(team)
        try context.save()

        teamService.updateTeamName(in: team, new: "Kapiva Basquete")

        #expect(team.teamName == "Kapiva Basquete")
    }

    @Test func testUpdatePhoto() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let team = Team(teamPhoto: nil, teamName: "Kapiva Basquete", teamDivision: [])
        context.insert(team)
        try context.save()

        #expect(team.teamPhoto == nil)

        // 1. Define foto pela primeira vez
        let firstPhoto = Data([0x89, 0x50, 0x4E, 0x47])
        teamService.updatePhoto(in: team, new: firstPhoto)
        #expect(team.teamPhoto == firstPhoto)

        // 2. Substitui uma foto já existente
        let secondPhoto = Data([0xFF, 0xD8, 0xFF, 0xE0])
        teamService.updatePhoto(in: team, new: secondPhoto)
        #expect(team.teamPhoto == secondPhoto)
    }
}
