//
//  GridScreenUnitTest.swift
//  GoatTests
//
//  Created by Andre on 08/12/26.
//

import SwiftUI
import Testing
@testable import Goat

@MainActor
struct GridScreenUnitTest {

    @Test func testGridScreenColumnCountAndSpacing() {
        // 1. Layout regular (iPad): deve utilizar iPadColumns e o espaçamento informado
        let regularColumns = GridScreen.gridScreen(
            iPadColumns: 4,
            iPhoneColumns: 2,
            spacing: 32,
            horizontalSizeClass: .regular
        )
        #expect(regularColumns.count == 4)
        #expect(regularColumns.allSatisfy { $0.spacing == 32 })

        // 2. Layout compacto (iPhone): deve utilizar iPhoneColumns e o espaçamento padrão (24)
        let compactColumns = GridScreen.gridScreen(
            iPadColumns: 4,
            iPhoneColumns: 2,
            horizontalSizeClass: .compact
        )
        #expect(compactColumns.count == 2)
        #expect(compactColumns.allSatisfy { $0.spacing == 24 })

        // 3. Classe de tamanho horizontal indefinida (nil): deve assumir o fallback de iPhoneColumns
        let nilColumns = GridScreen.gridScreen(
            iPadColumns: 3,
            iPhoneColumns: 1,
            spacing: 16,
            horizontalSizeClass: nil
        )
        #expect(nilColumns.count == 1)
        #expect(nilColumns.first?.spacing == 16)
    }
}
