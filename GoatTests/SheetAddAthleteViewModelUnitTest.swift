//
//  SheetAddAthleteViewModelUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import Foundation
import SwiftData
import Testing
@testable import Goat

@MainActor
struct SheetAddAthleteViewModelUnitTest {

    /// Cria um container em memória isolado para cada teste.
    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Athlete.self, Division.self, Team.self, Matches.self, AthleteMatches.self,
            configurations: config
        )
    }

    @Test func testCanSaveRequiredFieldsAndName() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let viewModel = SheetAddAthleteViewModel()

        // 1. Estado inicial deve ser inválido
        #expect(!viewModel.canSave)

        // Preenche posição, divisão, camisa e data válida
        viewModel.athletePosition = .pointGuard
        viewModel.athleteCategory = division.category
        viewModel.athleteDivision = division
        viewModel.shirtNumber = "10"
        viewModel.birthDate = Date().addingTimeInterval(-60)

        // 2. Nome vazio ou apenas com espaços em branco deve invalidar canSave
        viewModel.athleteName = ""
        #expect(!viewModel.canSave)

        viewModel.athleteName = "    "
        #expect(!viewModel.canSave)

        // 3. Com nome válido e todos os campos obrigatórios preenchidos
        viewModel.athleteName = "Zeca Brito"
        #expect(viewModel.canSave)

        // Mesmo com a divisão preenchida, a categoria é obrigatória.
        viewModel.athleteCategory = nil
        #expect(!viewModel.canSave)
        viewModel.athleteCategory = division.category

        // 4. Sem posição selecionada deve invalidar canSave
        viewModel.athletePosition = nil
        #expect(!viewModel.canSave)

        // 5. Sem divisão selecionada deve invalidar canSave
        viewModel.athletePosition = .pointGuard
        viewModel.athleteDivision = nil
        #expect(!viewModel.canSave)
    }

    @Test func testCanSaveShirtNumberValidation() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let viewModel = SheetAddAthleteViewModel()
        viewModel.athleteName = "Zeca Brito"
        viewModel.athletePosition = .shootingGuard
        viewModel.athleteCategory = division.category
        viewModel.athleteDivision = division
        viewModel.birthDate = Date().addingTimeInterval(-60)

        // Textos não numéricos ou vazios
        for invalid in ["", "abc", "10a", "12.5"] {
            viewModel.shirtNumber = invalid
            #expect(!viewModel.canSave)
        }

        // Fora do intervalo permitido (0...99)
        for outsideTheInterval in ["-1", "-12", "100", "250"] {
            viewModel.shirtNumber = outsideTheInterval
            #expect(!viewModel.canSave)
        }

        // Limites e valor intermediário válidos (0...99)
        for valid in ["0", "23", "99"] {
            viewModel.shirtNumber = valid
            #expect(viewModel.canSave)
        }
    }

    @Test func testCanSaveFutureBirthDate() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        context.insert(division)

        let viewModel = SheetAddAthleteViewModel()
        viewModel.athleteName = "Zeca Brito"
        viewModel.shirtNumber = "23"
        viewModel.athletePosition = .shootingGuard
        viewModel.athleteCategory = division.category
        viewModel.athleteDivision = division

        // Data no futuro (+1 dia) não deve permitir salvar
        viewModel.birthDate = Date().addingTimeInterval(86_400)
        #expect(!viewModel.canSave)

        // Data no passado (-12 anos) deve permitir salvar
        viewModel.birthDate = Calendar.current.date(byAdding: .year, value: -12, to: .now) ?? Date().addingTimeInterval(-86_400)
        #expect(viewModel.canSave)
    }

    @Test func testSaveAthlete() throws {
        let container = try makeContainer()
        let context = container.mainContext

        let division = Division(name: .sub15, category: .male)
        let team = Team(teamName: "Kapiva Basquete", teamDivision: [division])
        context.insert(division)
        context.insert(team)

        let viewModel = SheetAddAthleteViewModel()

        // 1. Tentativa de salvar com formulário inválido não deve persistir registros
        let savedInvalid = viewModel.save(context: context, team: team)
        #expect(!savedInvalid)
        #expect(try context.fetch(FetchDescriptor<Athlete>()).isEmpty)

        // 2. Preenche formulário válido (com espaços extras nas bordas do nome e foto simulada)
        let birthDate = Date(timeIntervalSince1970: 1_400_000_000)
        let photoBytes = Data([0x89, 0x50, 0x4E, 0x47])

        viewModel.athleteName = "   Zeca Brito   "
        viewModel.birthDate = birthDate
        viewModel.shirtNumber = "23"
        viewModel.athletePosition = .shootingGuard
        viewModel.athleteCategory = division.category
        viewModel.athleteDivision = division
        viewModel.athletePhoto = photoBytes

        let savedValid = viewModel.save(context: context, team: team)
        try context.save()

        #expect(savedValid)

        let athletes = try context.fetch(FetchDescriptor<Athlete>())
        #expect(athletes.count == 1)

        let savedAthlete = try #require(athletes.first)
        #expect(savedAthlete.athleteName == "Zeca Brito")
        #expect(savedAthlete.birthDate == birthDate)
        #expect(savedAthlete.shirtNumber == 23)
        #expect(savedAthlete.athletePosition == .shootingGuard)
        #expect(savedAthlete.division.id == division.id)
        #expect(savedAthlete.team?.id == team.id)
        #expect(savedAthlete.athletePhoto == photoBytes)
    }
}
