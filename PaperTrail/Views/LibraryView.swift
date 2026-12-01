//
//  LibraryView.swift
//  PaperTrail
//
//  Tab 2: the papers the user saved, updated in real time from Firestore.
//  A segmented filter at the top, swipe left to delete,
//  swipe right to switch To Read <-> Completed.
//

import SwiftUI

// The three choices of the filter at the top of the Library.
enum LibraryFilter: String, CaseIterable {
    case all = "All"
    case toRead = "To Read"
    case completed = "Completed"
}

struct LibraryView: View {
    @EnvironmentObject var libraryViewModel: LibraryViewModel

    // @State: the selected filter belongs only to this screen.
    @State private var filter: LibraryFilter = .all

    // The saved papers that match the selected filter.
    private var filteredPapers: [SavedPaper] {
        switch filter {
        case .all:
            return libraryViewModel.savedPapers
        case .toRead:
            return libraryViewModel.savedPapers.filter { $0.status == .toRead }
        case .completed:
            return libraryViewModel.savedPapers.filter { $0.status == .completed }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Filter", selection: $filter) {
                    ForEach(LibraryFilter.allCases, id: \.self) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Shows a Firestore error, if there is one.
                if let message = libraryViewModel.errorMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                if filteredPapers.isEmpty {
                    Spacer()
                    Text(emptyText)
                        .foregroundColor(.secondary)
                    Spacer()
                } else {
                    List {
                        ForEach(filteredPapers) { savedPaper in
                            NavigationLink(value: savedPaper.paper) {
                                PaperRowView(paper: savedPaper.paper, status: savedPaper.status)
                            }
                            // Swipe left: delete the bookmark.
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    libraryViewModel.delete(savedPaper.paper)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            // Swipe right: To Read <-> Completed.
                            .swipeActions(edge: .leading) {
                                Button {
                                    libraryViewModel.updateStatus(savedPaper.paper,
                                                                  to: savedPaper.status.toggled)
                                } label: {
                                    Label(savedPaper.status.toggled.rawValue,
                                          systemImage: savedPaper.status.toggled.iconName)
                                }
                                .tint(savedPaper.status == .toRead ? .green : .orange)
                            }
                        }
                    }
                }
            }
            // The same grey as the list, so the filter and the list look like one screen.
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Library")
            .navigationDestination(for: Paper.self) { paper in
                PaperDetailView(paper: paper)
            }
        }
    }

    // "No saved papers yet", or a message for an empty filter.
    private var emptyText: String {
        if libraryViewModel.savedPapers.isEmpty {
            return "No saved papers yet"
        }
        return "No papers in \"\(filter.rawValue)\""
    }
}
