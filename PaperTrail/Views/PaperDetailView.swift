//
//  PaperDetailView.swift
//  PaperTrail
//
//  All the information about one paper, a link to open it, a bookmark button
//  (save / remove in Firestore) and, for saved papers, the reading status.
//  Used by both the Discover and the Library tab.
//

import SwiftUI

struct PaperDetailView: View {
    let paper: Paper
    @EnvironmentObject var libraryViewModel: LibraryViewModel

    var body: some View {
        List {
            // Title and all authors.
            Section {
                Text(paper.title)
                    .font(.title3)
                    .bold()
                Text(paper.authorsFull)
                    .foregroundColor(.secondary)
            }

            // Reading status: only for saved papers.
            Section("Reading status") {
                if libraryViewModel.isSaved(paper) {
                    StatusPickerView(status: statusBinding)
                } else {
                    Text("Tap the bookmark to save this paper to your Library.")
                        .foregroundColor(.secondary)
                }
            }

            Section("Details") {
                LabeledContent("Year", value: paper.yearText)
                LabeledContent("Journal", value: paper.journal ?? "Unknown")
                LabeledContent("DOI", value: paper.id)
            }

            Section("Abstract") {
                Text(paper.abstract ?? "No abstract available")
                    .foregroundColor(paper.abstract == nil ? .secondary : .primary)
            }

            // Opens https://doi.org/<DOI> in Safari.
            if let url = paper.doiURL {
                Section {
                    Link(destination: url) {
                        Label("Open Paper", systemImage: "safari")
                    }
                }
            }
        }
        .navigationTitle("Paper Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Bookmark button: filled when the paper is saved.
            ToolbarItem(placement: .primaryAction) {
                Button {
                    libraryViewModel.toggleBookmark(paper)
                } label: {
                    Image(systemName: libraryViewModel.isSaved(paper) ? "bookmark.fill" : "bookmark")
                }
                .accessibilityLabel(libraryViewModel.isSaved(paper) ? "Remove from Library" : "Save to Library")
            }
        }
    }

    // The Binding handed to StatusPickerView. A Binding is a pair of closures:
    //   get: read the current status from the library (a live copy of Firestore)
    //   set: the user picked a new status, so write it to Firestore
    // The Firestore listener then updates the library, and `get` returns
    // the new value.
    private var statusBinding: Binding<ReadingStatus> {
        Binding(
            get: {
                return libraryViewModel.status(of: paper) ?? .toRead
            },
            set: { newStatus in
                libraryViewModel.updateStatus(paper, to: newStatus)
            }
        )
    }
}
