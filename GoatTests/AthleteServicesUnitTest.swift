//
//  AthleteServicesUnitTest.swift
//  Goat
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct AthleteServicesUnitTest {
    let athleteServices = AthleteServices()

    /// Cria um container em memória isolado para cada teste.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func createAthlete() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let birthDate = Date()

        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )

        // 3. Assert: busca no contexto e verifica com contains + #expect
        let athletes = try context.fetch(FetchDescriptor<Athlete>())

        let createdAthlete = athletes.contains {
            $0.athleteName == "Zeca Brito" &&
            $0.shirtNumber == 23 &&
            $0.athletePosition == .shootingGuard &&
            $0.division.id == division.id
        }

        #expect(athletes.count == 1)
        #expect(createdAthlete)
    }
    @Test func `updateAthleteShirtNumber`()  throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let birthDate = Date()

        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        
        let athletes = try context.fetch(FetchDescriptor<Athlete>())

        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })
        
        athleteServices.updateAthleteShirtNumber(of: zeca, newNumber: 21)
        
        #expect(zeca .shirtNumber == 21)
    }
    @Test func updateAthleteShirtNumberAlreadyTaken() throws {
        // 1. Arrange: dois atletas na mesma divisão com camisas diferentes (23 e 12)
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let birthDate = Date()

        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        athleteServices.createAthlete(
            athleteName: "Jaque Fonseca",
            birthDate: birthDate,
            shirtNumber: 12,
            athletePosition: .pointGuard,
            division: division,
            context: context
        )

        // Garante que o SwiftData sincronize o relacionamento inverso `division.athlete`
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })
        let jaque = try #require(athletes.first { $0.athleteName == "Jaque Fonseca" })

        // 2. Act: tenta atribuir ao Zeca o número 12 (já usado pela Jaque na mesma divisão)
        athleteServices.updateAthleteShirtNumber(of: zeca, newNumber: 12)

        // 3. Assert: a troca deve ser bloqueada, mantendo Zeca com 23 e Jaque com 12
        #expect(zeca.shirtNumber == 23)
        #expect(jaque.shirtNumber == 12)
    }
    
    @Test func updateAthleteShirtNumberAnotherDivision() throws {
        // 1. Arrange: dois atletas na mesma divisão com camisas diferentes (23 e 12)
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let division2 = Division(name: .sub12, category: .male)
        context.insert(division)
        context.insert(division2)

        let birthDate = Date()

        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        athleteServices.createAthlete(
            athleteName: "Jaque Fonseca",
            birthDate: birthDate,
            shirtNumber: 12,
            athletePosition: .pointGuard,
            division: division2,
            context: context
        )

        // Garante que o SwiftData sincronize o relacionamento inverso `division.athlete`
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })
        let jaque = try #require(athletes.first { $0.athleteName == "Jaque Fonseca" })

        // 2. Act: tenta atribuir ao Zeca o número 12
        athleteServices.updateAthleteShirtNumber(of: zeca, newNumber: 12)

        // 3. Assert: a troca acontece, ja que Zeca e Jaque são de divisões diferentes
        #expect(zeca.shirtNumber == 12)
        #expect(jaque.shirtNumber == 12)
    }
    
    @Test func updateAthleteShirtNumberUpTo99() throws {
        // 1. Arrange: dois atletas na mesma divisão com camisas diferentes (23 e 12)
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir ao Zeca o número 100
        athleteServices.updateAthleteShirtNumber(of: zeca, newNumber: 100)

        // 3. Assert: a troca não deve acontecer, ja que um número de camisa não pode ser atribuida acima de 99
        #expect(zeca.shirtNumber == 23)
    }
    @Test func updateAthleteShirtNumberUpToMinus0() throws {
        // 1. Arrange: Instanciação de atleta com camisa 23
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir ao Zeca o número -12
        athleteServices.updateAthleteShirtNumber(of: zeca, newNumber: -12)

        // 3. Assert: a troca não deve acontecer, ja que um número de camisa não pode ser atribuida abaixo de 0
        #expect(zeca.shirtNumber == 23)
    }
    @Test func updateAthletePosition() throws{
        // 1. Arrange: Instanciação de atleta com camisa 23
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir ao Zeca a posição de Central
        athleteServices.updatePosition(of: zeca, newPosition: .center)

        // 3. Assert: A troca de posição deve acontecer de .shootingGuard para .center
        #expect(zeca.athletePosition == .center)
    }
    @Test func updateAthletePositionWithSamePosition() throws{
        // 1. Arrange: dois atletas na mesma divisão com camisas diferentes
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir ao Zeca a posição de Central
        athleteServices.updatePosition(of: zeca, newPosition: .shootingGuard)

        // 3. Assert: A troca de posição deve manter como .shootingGuard
        #expect(zeca.athletePosition == .shootingGuard)
    }
    @Test func updateAthleteName() throws{
        // 1. Arrange: Instanciação de atleta com camisa 23
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir ao Zeca o nome Brito Zeca
        athleteServices.updateAthleteName(of: zeca, newName: "Brito Zeca")

        // 3. Assert: O nome deve ser trocado corretamente
        #expect(zeca.athleteName == "Brito Zeca")
    }
    @Test func updateAthleteDivision() throws{
        // 1. Arrange: Instanciação de atleta com camisa 23
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let division2 = Division(name: .sub12, category: .male)
        context.insert(division)
        context.insert(division2)
        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })

        // 2. Act: tenta atribuir a divisão de sub-15 para sub-12
        athleteServices.changeDivision(of: zeca, to: division2)

        // 3. Assert: A troca de posição deve virar sub-12
        #expect(zeca.division == division2)
    }
    @Test func testDeleteAthleteRemovesRelatedMatches() throws {
        // 1. Arrange: cria divisão, time, partida, dois atletas e estatísticas (AthleteMatches) para ambos
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        let match = Matches(
            team: team,
            opponentTeam: "Raptors",
            championship: "Copa Estadual",
            date: .now,
            division: division,
            status: .future
        )
        context.insert(division)
        context.insert(team)
        context.insert(match)

        let birthDate = Date()
        athleteServices.createAthlete(
            athleteName: "Zeca Brito",
            birthDate: birthDate,
            shirtNumber: 23,
            athletePosition: .shootingGuard,
            division: division,
            context: context
        )
        athleteServices.createAthlete(
            athleteName: "Jaque Fonseca",
            birthDate: birthDate,
            shirtNumber: 12,
            athletePosition: .pointGuard,
            division: division,
            context: context
        )
        try context.save()

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        let zeca = try #require(athletes.first { $0.athleteName == "Zeca Brito" })
        let jaque = try #require(athletes.first { $0.athleteName == "Jaque Fonseca" })

        // Vincula registros de AthleteMatches aos dois atletas
        let zecaStats = AthleteMatches(athlete: zeca, matches: match)
        let jaqueStats = AthleteMatches(athlete: jaque, matches: match)
        context.insert(zecaStats)
        context.insert(jaqueStats)
        try context.save()

        // Guarda os IDs antes de deletar do SwiftData
        let zecaID = zeca.athleteid
        let jaqueID = jaque.athleteid

        // 2. Act: exclui apenas o Zeca pelo service
        athleteServices.deleteAthlete(of: zeca, context: context)
        try context.save()

        // 3. Assert: busca novamente no contexto para validar a remoção e a limpeza
        let remainingAthletes = try context.fetch(FetchDescriptor<Athlete>())
        let remainingStats = try context.fetch(FetchDescriptor<AthleteMatches>())

        // Zeca e seu AthleteMatches não devem mais existir
        #expect(remainingAthletes.count == 1)
        #expect(!remainingAthletes.contains { $0.athleteid == zecaID })
        #expect(remainingStats.count == 1)
        #expect(!remainingStats.contains { $0.athlete.athleteid == zecaID })

        // Jaque e seu AthleteMatches devem permanecer intactos
        #expect(remainingAthletes.contains { $0.athleteid == jaqueID })
        #expect(remainingStats.contains { $0.athlete.athleteid == jaqueID })
    }
}
