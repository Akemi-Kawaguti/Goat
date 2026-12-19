//
//  AthleteUnitTests.swift
//  Goat
//
//  Created by Andre on 27/11/26.
//

import Foundation
import SwiftData
import SwiftUI
import Testing
@testable import Goat

@MainActor
struct AthleteUnitTests {
    // Teste de inserção de atleta ao banco
    @Test func insertAthlete() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
        let context = container.mainContext
        let division = Division(name: .sub15, category: .male)
        let birthDate = Calendar.current.date(byAdding: .year, value: -15, to: .now) ?? .now
        let mock = Athlete(
            athleteName: "Deco",
            birthDate: birthDate,
            shirtNumber: 11,
            athletePosition: .pointGuard,
            division: division
        )
        context.insert(mock)
        try context.save()

        let savedAthletes = try context.fetch(FetchDescriptor<Athlete>())
        #expect(savedAthletes.count == 1)
        #expect(savedAthletes.first?.athleteName == "Deco")
        #expect(savedAthletes.first?.shirtNumber == 11)
    }

    // Teste de deleção de atleta do banco de dados
    @Test func deleteAthlete() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
        let context = container.mainContext
        let division = Division(name: .sub15, category: .male)
        let mock = Athlete(
            athleteName: "Deco",
            birthDate: .now,
            shirtNumber: 11,
            athletePosition: .pointGuard,
            division: division
        )
        context.insert(mock)
        try context.save()
        context.delete(mock)
        try context.save()

        let savedAthletes = try context.fetch(FetchDescriptor<Athlete>())
        #expect(savedAthletes.count == 0)
    }
}
