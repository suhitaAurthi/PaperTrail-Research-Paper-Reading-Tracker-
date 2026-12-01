//
//  PaperRowView.swift
//  PaperTrail
//
//  One row in the Discover and Library lists.
//

import SwiftUI

struct PaperRowView: View {
    let paper: Paper

    // Only the Library passes a status. Discover leaves it nil.
    var status: ReadingStatus? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(paper.title)
                .font(.headline)
                .lineLimit(2)

            HStack {
                Text(paper.authorsShort)
                    .lineLimit(1)
                Spacer()
                Text(paper.yearText)
            }
            .font(.subheadline)
            .foregroundColor(.secondary)

            if let status = status {
                HStack(spacing: 4) {
                    Image(systemName: status.iconName)
                    Text(status.rawValue)
                }
                .font(.caption)
                .foregroundColor(status == .completed ? .green : .orange)
            }
        }
        .padding(.vertical, 4)
    }
}
