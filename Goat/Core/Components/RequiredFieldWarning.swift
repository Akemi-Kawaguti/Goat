//
//  RequiredFieldWarning.swift
//  Goat
//
//  Created by João Cláudio dos Santos Souza on 20/12/26.
//

import SwiftUI

struct RequiredFieldWarning: View {
    var body: some View {
        Text("* Obrigatório")
            .font(AppFonts.caption2)
            .foregroundStyle(.red)
    }
}

#Preview {
    RequiredFieldWarning()
}
