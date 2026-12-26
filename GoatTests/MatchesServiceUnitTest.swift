//
//  MatchesServiceUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct MatchesServiceUnitTest {
    let matchesService = MatchesService()

    /// Cria um container em memória isolado para cada teste.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testDeletingTeamPreservesMatchAndStatistics() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "A", teamDivision: [division])
        let match = Matches(team: team, opponentTeam: "B", championship: "Copa",
                            date: .now, division: division, status: .closed)
        let athlete = Athlete(athleteName: "Ana", birthDate: .now, shirtNumber: 7,
                              athletePosition: .pointGuard, division: division, team: team)
        let record = AthleteMatches(athlete: athlete, matches: match, skills: [.points: 12])
        context.insert(record)
        try context.save()
        #expect(match.teamDisplayName(in: [team]) == "A")
        #expect(match.teamDisplayName(in: []) == "Time excluído")
        context.delete(team)
        try context.save()

        let fresh = ModelContext(container)
        let saved = try #require(fresh.fetch(FetchDescriptor<Matches>()).first)
        #expect(saved.team == nil)
        #expect(saved.teamDisplayName(in: []) == "Time excluído")
        #expect(saved.opponentTeam == "B")
        let stats = try #require(fresh.fetch(FetchDescriptor<AthleteMatches>()).first)
        #expect(stats.matches.id == saved.id)
        #expect(stats.skills[.points] == 12)
        #expect(stats.athlete.team == nil)
    }

    @Test func testCreateMatch() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        let matchDate = Date(timeIntervalSince1970: 1_796_700_000)

        context.insert(division)
        context.insert(team)

        // 2. Act
        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: matchDate,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        // 3. Assert
        let matches = try context.fetch(FetchDescriptor<Matches>())
        let matchCriada = matches.contains {
            $0.team?.id == team.id &&
            $0.opponentTeam == "Raptors" &&
            $0.championship == "Copa Estadual" &&
            $0.date == matchDate &&
            $0.division.id == division.id &&
            $0.status == .future
        }

        #expect(matches.count == 1)
        #expect(matchCriada)
    }

    @Test func testChangeMatchStatus() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act & 3. Assert: altera de .future para .closed e depois reverte para .future
        matchesService.changeMatchStatus(to: match, status: .closed)
        #expect(match.status == .closed)

        matchesService.changeMatchStatus(to: match, status: .future)
        #expect(match.status == .future)
    }

    @Test func testUpdateOpponentName() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act
        matchesService.updateOpponentName(in: match, to: "Falcões")

        // 3. Assert
        #expect(match.opponentTeam == "Falcões")
    }

    @Test func testUpdateChampionshipName() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act
        matchesService.updateChampionshipName(in: match, to: "Liga Nacional")

        // 3. Assert
        #expect(match.championship == "Liga Nacional")
    }

    @Test func testUpdateTeam() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let initialTeam = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        let newTeam = Team(teamName: "USPA Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(initialTeam)
        context.insert(newTeam)

        matchesService.createMatch(
            team: initialTeam,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act
        matchesService.updateTeam(in: match, to: newTeam)

        // 3. Assert
        #expect(match.team?.id == newTeam.id)
        #expect(match.team?.teamName == "USPA Basquete")
    }

    @Test func testUpdateDate() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        let startDate = Date(timeIntervalSince1970: 1_796_700_000)
        let newDate = Date(timeIntervalSince1970: 1_797_304_800)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: startDate,
            division: division,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act
        matchesService.updateDate(in: match, to: newDate)

        // 3. Assert
        #expect(match.date == newDate)
    }

    @Test func testUpdateDivision() throws {
        // 1. Arrange
        let container = try makeContainer()
        let context = container.mainContext

        let divisionSub15 = Division(name: .sub15, category: .male)
        let divisionSub18 = Division(name: .sub18, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [divisionSub15, divisionSub18])
        context.insert(divisionSub15)
        context.insert(divisionSub18)
        context.insert(team)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: divisionSub15,
            status: .future,
            in: context
        )
        try context.save()

        let match = try #require(try context.fetch(FetchDescriptor<Matches>()).first)

        // 2. Act
        matchesService.updateDivision(in: match, to: divisionSub18)

        // 3. Assert
        #expect(match.division.id == divisionSub18.id)
        #expect(match.division.name == .sub18)
    }

    @Test func testDeleteMatchRemovesRelatedRecords() throws {
        // 1. Arrange: cria duas partidas e registros de AthleteMatches para ambas
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        let athlete = Athlete(
            athleteName: "Zeca Brito",
            birthDate: .now,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            team: team
        )
        context.insert(division)
        context.insert(team)
        context.insert(athlete)

        matchesService.createMatch(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future,
            in: context
        )
        matchesService.createMatch(
            team: team,
            opponentTeam: "Falcões",
            championship: "Liga Nacional",
            date: .now,
            division: division,
            status: .closed,
            in: context
        )
        try context.save()

        let allMatches = try context.fetch(FetchDescriptor<Matches>())
        let raptorsGame = try #require(allMatches.first { $0.opponentTeam == "Raptors" })
        let falconsMatch = try #require(allMatches.first { $0.opponentTeam == "Falcões" })

        let raptorsStats = AthleteMatches(athlete: athlete, matches: raptorsGame)
        let falconsStats = AthleteMatches(athlete: athlete, matches: falconsMatch)
        context.insert(raptorsStats)
        context.insert(falconsStats)
        try context.save()

        // Guarda os IDs antes da exclusão no SwiftData
        let raptorsMatchID = raptorsGame.id
        let falconsMatchID = falconsMatch.id

        // 2. Act: remove apenas a partida contra os Raptors
        matchesService.deleteMatch(raptorsGame, in: context)
        try context.save()

        // 3. Assert: a partida deletada e seu AthleteMatches devem sumir; a outra partida e suas estatísticas permanecem
        let remainingMatches = try context.fetch(FetchDescriptor<Matches>())
        let remainingStats = try context.fetch(FetchDescriptor<AthleteMatches>())

        #expect(remainingMatches.count == 1)
        #expect(!remainingMatches.contains { $0.id == raptorsMatchID })
        #expect(remainingMatches.contains { $0.id == falconsMatchID })

        #expect(remainingStats.count == 1)
        #expect(!remainingStats.contains { $0.matches.id == raptorsMatchID })
        #expect(remainingStats.contains { $0.matches.id == falconsMatchID })
    }
}
