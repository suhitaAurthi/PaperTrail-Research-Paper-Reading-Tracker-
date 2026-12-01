//
//  DiscoverViewModel.swift
//  PaperTrail
//
//  Holds the state of the Discover tab: the search text, the papers found,
//  and whether we are loading or got an error.
//

import Foundation

@MainActor
class DiscoverViewModel: ObservableObject {

    // The topic shown when the search bar is empty.
    let defaultTopic = "machine learning"

    @Published var papers: [Paper] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // The search the current list is showing, e.g. "machine learning".
    // Empty when the list shows the offline sample papers.
    @Published var shownQuery = ""

    // Bound to the search bar with .searchable.
    @Published var searchText = "" {
        didSet {
            // When the user clears the search bar (or taps Cancel),
            // go back to the default topic.
            if searchText.isEmpty && shownQuery != defaultTopic {
                search()
            }
        }
    }

    private let service = PaperAPIService()

    // Called from .onAppear. Only loads when the list is still empty,
    // so switching tabs does not download everything again.
    func loadIfEmpty() {
        if papers.isEmpty {
            search()
        }
    }

    // Searches Crossref for the text in the search bar.
    // An empty search bar means the default topic.
    func search() {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let query = trimmed.isEmpty ? defaultTopic : trimmed

        isLoading = true
        errorMessage = nil

        // Task starts async work from normal (non-async) code.
        Task {
            do {
                let results = try await service.searchPapers(query: query)
                papers = results
                shownQuery = query
            } catch {
                papers = []
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    // Offline backup: the five sample papers from SampleData.swift.
    func loadSamplePapers() {
        papers = SampleData.papers()
        shownQuery = ""
        errorMessage = nil
    }
}
