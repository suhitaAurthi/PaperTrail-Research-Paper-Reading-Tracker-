//
//  StatusPickerView.swift
//  PaperTrail
//
//  A small child view with a segmented picker: To Read / Completed.
//
//  @Binding means this view does NOT own the status. It reads and writes
//  a value that belongs to its parent (PaperDetailView). When the user taps
//  a segment, the parent's binding runs and updates Firestore.
//

import SwiftUI

struct StatusPickerView: View {
    @Binding var status: ReadingStatus

    var body: some View {
        Picker("Reading status", selection: $status) {
            ForEach(ReadingStatus.allCases, id: \.self) { option in
                Text(option.rawValue)
                    .tag(option)
            }
        }
        .pickerStyle(.segmented)
    }
}
