//
//  fonts.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 27/11/26.
//

import SwiftUI

/// Sistema tipográfico padronizado do aplicativo.
///
/// `AppFonts` centraliza os estilos de fonte customizados utilizados na interface,
/// combinando duas famílias tipográficas com suporte a *Dynamic Type* (`relativeTo:`):
/// - **Special Gothic Condensed One**: títulos de impacto e indicadores numéricos de métricas.
/// - **Special Gothic**: corpo de texto, rótulos, botões e células de tabelas estatísticas.
///
/// ### Exemplo de uso
/// ```swift
/// Text("Placar Final")
///     .font(AppFonts.title1)
/// ```
///
/// ## Topics
///
/// ### Títulos
/// - ``display``
/// - ``largeTitle``
/// - ``title1``
/// - ``title2``
/// - ``title3``
///
/// ### Texto
/// - ``headline``
/// - ``body``
/// - ``callout``
/// - ``subheadline``
/// - ``footnote``
/// - ``caption``
///
/// ### Métricas
/// - ``metricLarge``
/// - ``metricMedium``
/// - ``metricSmall``
///
/// ### Estatísticas e Tabelas
/// - ``statisticalLabel``
/// - ``tableHeader``
/// - ``tableValue``
enum AppFonts {

    // MARK: - Títulos (Special Gothic Condensed One)

    /// Estilo de destaque máximo (`64pt`, peso `.regular`, relativo a `.largeTitle`).
    static let display = Font.custom(
        "Special Gothic Condensed One",
        size: 64,
        relativeTo: .largeTitle
    )
        .weight(.regular)

    /// Título principal de tela em layouts amplos (`40pt`, peso `.regular`, relativo a `.largeTitle`).
    static let largeTitle = Font.custom(
        "Special Gothic Condensed One",
        size: 40,
        relativeTo: .largeTitle
    )
        .weight(.regular)

    /// Título primário de seção ou tela (`32pt`, peso `.regular`, relativo a `.title`).
    static let title1 = Font.custom(
        "Special Gothic Condensed One",
        size: 32,
        relativeTo: .title
    )
        .weight(.regular)

    /// Título secundário para cartões e cabeçalhos intermediários (`24pt`, peso `.regular`, relativo a `.title2`).
    static let title2 = Font.custom(
        "Special Gothic Condensed One",
        size: 24,
        relativeTo: .title2
    )
        .weight(.regular)

    /// Título terciário para subseções (`20pt`, peso `.regular`, relativo a `.title3`).
    static let title3 = Font.custom(
        "Special Gothic Condensed One",
        size: 20,
        relativeTo: .title3
    )
        .weight(.regular)

    // MARK: - Texto (Special Gothic)

    /// Texto de destaque para chamadas e botões (`17pt`, peso `.semibold`, relativo a `.headline`).
    static let headline = Font.custom(
        "Special Gothic",
        size: 17,
        relativeTo: .headline
    )
        .weight(.semibold)

    /// Texto padrão para leitura de conteúdo (`17pt`, peso `.regular`, relativo a `.body`).
    static let body = Font.custom(
        "Special Gothic",
        size: 17,
        relativeTo: .body
    )
        .weight(.regular)

    /// Texto complementar de apoio e ações secundárias (`16pt`, peso `.regular`, relativo a `.callout`).
    static let callout = Font.custom(
        "Special Gothic",
        size: 16,
        relativeTo: .callout
    )
        .weight(.regular)

    /// Subtítulo informativo para descrições curtas (`15pt`, peso `.regular`, relativo a `.subheadline`).
    static let subheadline = Font.custom(
        "Special Gothic",
        size: 15,
        relativeTo: .subheadline
    )
        .weight(.regular)
    
    /// Legenda compacta para rótulos de campos (`12pt`, peso `.medium`, relativo a `.caption`).
    static let subheadlineMedium = Font.custom(
        "Special Gothic",
        size: 15,
        relativeTo: .subheadline
    )
        .weight(.medium)

    /// Nota auxiliar ou metadado secundário (`13pt`, peso `.regular`, relativo a `.footnote`).
    static let footnote = Font.custom(
        "Special Gothic",
        size: 13,
        relativeTo: .footnote
    )
        .weight(.regular)

    /// Legenda compacta para rótulos de campos e indicadores (`12pt`, peso `.medium`, relativo a `.caption`).
    static let caption = Font.custom(
        "Special Gothic",
        size: 12,
        relativeTo: .caption
    )
        .weight(.medium)
    
    /// Legenda compacta para o indicador de campos obrigatórios (`11pt`, peso `.semibold`, relativo a `.caption2`
    static let caption2 = Font.custom(
        "Special Gothic",
        size: 11,
        relativeTo: .caption2
    )
        .weight(.semibold)

    // MARK: - Métricas (Special Gothic Condensed One)

    /// Fonte condensada grande para números de destaque em painéis de métricas (`56pt`, peso `.regular`, relativo a `.largeTitle`).
    static let metricLarge = Font.custom(
        "Special Gothic Condensed One",
        size: 56,
        relativeTo: .largeTitle
    )
        .weight(.regular)

    /// Fonte condensada média para indicadores estatísticos (`36pt`, peso `.regular`, relativo a `.title`).
    static let metricMedium = Font.custom(
        "Special Gothic Condensed One",
        size: 36,
        relativeTo: .title
    )
        .weight(.regular)

    /// Fonte condensada compacta para contadores e resumos (`24pt`, peso `.regular`, relativo a `.title2`).
    static let metricSmall = Font.custom(
        "Special Gothic Condensed One",
        size: 24,
        relativeTo: .title2
    )
        .weight(.regular)

    // MARK: - Estatísticas e tabelas (Special Gothic)

    /// Rótulo descritivo de indicadores estatísticos (`12pt`, peso `.medium`, relativo a `.caption`).
    static let statisticalLabel = Font.custom(
        "Special Gothic",
        size: 12,
        relativeTo: .caption
    )
        .weight(.medium)

    /// Cabeçalho de colunas em tabelas de desempenho (`12pt`, peso `.semibold`, relativo a `.caption`).
    static let tableHeader = Font.custom(
        "Special Gothic",
        size: 12,
        relativeTo: .caption
    )
        .weight(.semibold)

    /// Valor numérico ou textual exibido nas células de tabelas (`15pt`, peso `.medium`, relativo a `.subheadline`).
    static let tableValue = Font.custom(
        "Special Gothic",
        size: 15,
        relativeTo: .subheadline
    )
        .weight(.medium)
}
