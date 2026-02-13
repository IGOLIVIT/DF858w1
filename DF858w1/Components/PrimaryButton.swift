//
//  PrimaryButton.swift
//  DF858w1
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundColor(Theme.primaryBackground)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Theme.primaryAccent)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Spacing.md))
        }
        .buttonStyle(.plain)
    }
}
