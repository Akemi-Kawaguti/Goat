//
//  GridScreen.swift
//  Goat
//
//  Created by Rebeca Emanuela Calmon de Andrade Alves on 02/12/26.
//


import SwiftUI

/// Utilitário para configuração de grades (`LazyVGrid`) responsivas no aplicativo.
struct GridScreen {

    /// Gera um array de colunas flexíveis adaptado à classe de tamanho horizontal da tela.
    ///
    /// Utilize este método em conjunto com `@Environment(\.horizontalSizeClass)` para alternar
    /// automaticamente a quantidade de colunas de um `LazyVGrid` entre layouts compactos e regulares.
    ///
    /// ### Exemplo de uso
    /// ```swift
    /// @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    ///
    /// private var columns: [GridItem] {
    ///     GridScreen.gridScreen(
    ///         iPadColumns: 4,
    ///         iPhoneColumns: 2,
    ///         spacing: 24,
    ///         horizontalSizeClass: horizontalSizeClass
    ///     )
    /// }
    ///
    /// var body: some View {
    ///     LazyVGrid(columns: columns, spacing: 24) {
    ///         // Conteúdo da grade
    ///     }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - iPadColumns: Quantidade de colunas utilizadas quando `horizontalSizeClass` é `.regular` (ex.: iPad em tela cheia).
    ///   - iPhoneColumns: Quantidade de colunas utilizadas quando `horizontalSizeClass` é `.compact` ou `nil` (ex.: iPhone em retrato).
    ///   - spacing: Espaçamento horizontal, em pontos, entre cada coluna. O valor padrão é `24`.
    ///   - horizontalSizeClass: Classe de tamanho horizontal atual obtida do ambiente SwiftUI.
    /// - Returns: Um array de `GridItem` com tamanho `.flexible()` pronto para uso em `LazyVGrid`.
    static func gridScreen(
        iPadColumns: Int,
        iPhoneColumns: Int,
        spacing: CGFloat = 24,
        horizontalSizeClass: UserInterfaceSizeClass?
    ) -> [GridItem] {
        let count = (horizontalSizeClass == .regular) ? iPadColumns : iPhoneColumns
        return Array(repeating: GridItem(.flexible(), spacing: spacing), count: count)
    }
}
