//
//  CanvasViewModelUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import CoreGraphics
import Foundation
import Testing
@testable import Goat

@MainActor
struct CanvasViewModelUnitTest {

    @Test func testDefinePositionAbreviation() {
        let viewModel = CanvasViewModel()

        // Posições simples (sem hífen): duas primeiras letras
        #expect(viewModel.definePositionAbreviation(to: Positions.pointGuard.rawValue) == "Ar")
        #expect(viewModel.definePositionAbreviation(to: Positions.center.rawValue) == "Pi")
        #expect(viewModel.definePositionAbreviation(to: Positions.smallForward.rawValue) == "Al")

        // Posições compostas (com hífen): primeira letra + letra logo após o hífen
        #expect(viewModel.definePositionAbreviation(to: Positions.shootingGuard.rawValue) == "Aa")
        #expect(viewModel.definePositionAbreviation(to: Positions.powerForward.rawValue) == "AP")
    }

    @Test func testTrashMouthLocation() {
        let viewModel = CanvasViewModel()

        // Estado inicial (.zero - .zero com deslocamento padrão -2 e -6)
        #expect(viewModel.trashMouthLocation == CGPoint(x: -2, y: -6))

        // Coordenada relativa entre o centro da lixeira e a origem do contêiner
        viewModel.tokensContainerOrigin = CGPoint(x: 50, y: 100)
        viewModel.trashButtonCenter = CGPoint(x: 350, y: 500)

        #expect(viewModel.trashMouthLocation == CGPoint(x: 298, y: 394))
    }

    @Test func testAddToken() {
        let viewModel = CanvasViewModel()

        viewModel.addToken(.pointGuard)
        viewModel.addToken(.center)

        #expect(viewModel.tokens.count == 2)
        #expect(viewModel.tokens[0].position == .pointGuard)
        #expect(viewModel.tokens[1].position == .center)
        #expect(viewModel.tokens[0].id != viewModel.tokens[1].id)

        // Enquanto uma exclusão em massa está ativa, novas adições devem ser ignoradas
        viewModel.isDeleting = true
        viewModel.addToken(.smallForward)

        #expect(viewModel.tokens.count == 2)
    }

    @Test func testDeleteToken() throws {
        let viewModel = CanvasViewModel()

        viewModel.addToken(.pointGuard)
        viewModel.addToken(.center)

        let tokenToRemove = try #require(viewModel.tokens.first)
        let remainingToken = try #require(viewModel.tokens.last)

        viewModel.setTrashOpen(true)
        viewModel.deleteToken(tokenToRemove)

        #expect(viewModel.tokens.count == 1)
        #expect(!viewModel.tokens.contains { $0.id == tokenToRemove.id })
        #expect(viewModel.tokens.contains { $0.id == remainingToken.id })
        #expect(!viewModel.isTrashOpen)
    }

    @Test func testSetTrashOpen() {
        let viewModel = CanvasViewModel()

        viewModel.setTrashOpen(true)
        #expect(viewModel.isTrashOpen)

        viewModel.setTrashOpen(false)
        #expect(!viewModel.isTrashOpen)

        // Não deve abrir a lixeira caso isDeleting esteja ativo
        viewModel.isDeleting = true
        viewModel.setTrashOpen(true)
        #expect(!viewModel.isTrashOpen)
    }

    @Test func testClearTokens() async throws {
        let viewModel = CanvasViewModel()

        // 1. Lista vazia: não deve entrar em modo de exclusão
        viewModel.clearTokens()
        if viewModel.isTrashOpen {
            try await Task.sleep(for: .milliseconds(550))
        }
        #expect(viewModel.tokens.isEmpty)
        #expect(!viewModel.isDeleting)

        // 2. Bloqueio por guard quando isTrashOpen já está true
        viewModel.addToken(.pointGuard)
        viewModel.addToken(.powerForward)
        viewModel.isTrashOpen = true
        viewModel.clearTokens()
        #expect(viewModel.tokens.count == 2)

        // 3. Limpeza completa em estado normal
        viewModel.isTrashOpen = false
        viewModel.clearTokens()

        if viewModel.isDeleting {
            try await Task.sleep(for: .milliseconds(600))
        }

        #expect(viewModel.tokens.isEmpty)
        #expect(!viewModel.isDeleting)
        #expect(!viewModel.isTrashOpen)
    }
}
