//
//  CustomPickerOptional.swift
//  Goat
//
//  Created by Guilherme Alves de Souza on 08/12/26.
//


import SwiftUI

/// Menu para escolher uma opção ou limpar a seleção atual.
///
/// A opção “Nenhuma seleção” atribui `nil` a ``selection`` e volta a exibir ``title``.
/// Use ``label`` para apresentar valores que não têm uma representação textual própria.
struct CustomPickerOptional<T: Hashable>: View {

    /// Texto exibido quando nenhuma opção está selecionada.
    let title: String
    /// Valores na ordem de apresentação. Cada valor também identifica sua opção no menu.
    let options: [T]
    /// Vínculo com a escolha atual do formulário.
    @Binding var selection: T?
    /// Converte uma opção no texto exibido no menu e no campo após a escolha.
    let label: (T) -> String
    /// Cor do símbolo de seleção. Quando omitida, o símbolo usa `Color.textPrimary`.
    var checkmarkColor: Color?

    var body: some View {
        Menu {
            Button {
                selection = nil
            } label: {
                Text("Nenhuma seleção")
            }

            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    HStack {
                        Text(label(option))
                        if selection == option {
                            Spacer()
                            Image(systemName: "checkmark")
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(checkmarkColor ?? .textPrimary)
                        }
                    }
                }
                .tint(selection == option ? checkmarkColor : nil)
            }

        } label: {
            HStack {
                Text(selection.map { label($0) } ?? title)
                    .font(AppFonts.body)
                    .foregroundStyle(Color.textPrimary)
                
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


