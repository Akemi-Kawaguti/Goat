//
//  CustomPicker.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 07/12/26.
//

import SwiftUI

/// Seletor genérico em formato de menu suspenso para enumerações representadas por `String`.
///
/// Exibe `title` como texto de espaço reservado quando `selection` é `nil` e, após uma escolha,
/// apresenta o `rawValue` da opção selecionada com indicador `"chevron.down"`.
///
/// ### Exemplo de uso
/// ```swift
/// CustomPicker(
///     title: "Selecione uma divisão",
///     options: DivisionsName.allCases,
///     selection: $division
/// )
/// ```
///
/// ## Topics
///
/// ### Configuração
/// - ``title``
/// - ``options``
/// - ``selection``
struct CustomPicker<T: Hashable & CaseIterable & RawRepresentable>: View where T.RawValue == String {
    
    /// Texto exibido quando nenhuma opção foi selecionada.
    let title: String
    /// Coleção completa de casos disponíveis para escolha.
    let options: T.AllCases
    /// Vínculo reativo com a opção atualmente selecionada (ou `nil`).
    @Binding var selection: T?
    
    @State private var viewModel = SheetAddAthleteViewModel()
    
    var body: some View {
        Menu {
            ForEach(Array(options), id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    Text(option.rawValue)
                }
            }
        } label: {
            HStack {
                Text(selection?.rawValue ?? title)
                    .font(AppFonts.body)
                    .foregroundStyle(Color.primary)
                
                Spacer()
                
                Image(systemName: "chevron.down")
                    .foregroundStyle(Color.textPrimary)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(Color.separator)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    @Previewable @State var viewModel = SheetAddAthleteViewModel()
    CustomPicker(
        title: "Selecione uma posição",
        options: Positions.allCases,
        selection: $viewModel.athletePosition
    )
}
