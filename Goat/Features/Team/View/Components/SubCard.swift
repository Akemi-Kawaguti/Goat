//
//  SubCard.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//

import SwiftUI
import SwiftData

/// Cartão responsivo que representa uma subdivisão de um ``Team`` na grade de divisões.
///
/// Exibe o nome da divisão com chamada `"Ver atletas"`, ajustando tipografia e espaçamentos
/// automaticamente entre layouts `.regular` (iPad) e `.compact` (iPhone).
struct SubCard: View {
    /// Divisão cujo nome identifica o elenco acessível pelo cartão.
    let division: Division
    /// Nome fornecido na criação do cartão. O título exibido vem de ``division``.
    let nameDivision: String
    
    //p responsividade - regular é ipad e compact é iphone
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    private var isIPadLayout: Bool {
        horizontalSizeClass == .regular
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(division.name.rawValue)
                .font(isIPadLayout ? AppFonts.title2 : AppFonts.title3)
                .foregroundStyle(.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            
            Text("Ver atletas")
                .font(isIPadLayout ? AppFonts.subheadline : AppFonts.caption)
                .foregroundStyle(.textSecondary)
                .lineLimit(1)
        }
        .padding(isIPadLayout ? 24 : 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color("surface"))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}
