//
//  DiscoverView.swift
//  PaperTrail
//
//  Tab 1: search Crossref for papers. Shows a loading spinner, an error with
//  Retry / Load sample papers, "No papers found", or the list of papers.
//

import SwiftUI

struct DiscoverView: View {
    // @StateObject: this view creates and owns its view model.
    @StateObject private var viewModel = DiscoverViewModel()

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Discover")
                // Opens the details screen for the tapped paper.
                .navigationDestination(for: Paper.self) { paper in
                    PaperDetailView(paper: paper)
                }
                // The search bar in the navigation bar.
                .searchable(text: $viewModel.searchText, prompt: "Search by title or keyword")
                // Runs when the user presses Search on the keyboard.
                .onSubmit(of: .search) {
                    viewModel.search()
                }
                // Load the default topic the first time the tab appears.
                .onAppear {
                    viewModel.loadIfEmpty()
                }
        }
    }

    // Picks what to show for the current state.
    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView("Loading papers…")

        } else if let message = viewModel.errorMessage {
            VStack(spacing: 16) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.largeTitle)
                    .foregroundColor(.secondary)
                Text(message)
                    .multilineTextAlignment(.center)
                Button("Retry") {
                    viewModel.search()
                }
                .buttonStyle(.borderedProminent)
                Button("Load sample papers") {
                    viewModel.loadSamplePapers()
                }
                .buttonStyle(.bordered)
            }
            .padding()

        } else if viewModel.papers.isEmpty {
            Text("No papers found")
                .foregroundColor(.secondary)

        } else {
            List {
                Section {
                    ForEach(viewModel.papers) { paper in
                        // NavigationLink(value:) + navigationDestination(for:) above.
                        NavigationLink(value: paper) {
                            PaperRowView(paper: paper)
                        }
                    }
                } header: {
                    Text(headerText)
                }
            }
        }
    }

    // "Results for “machine learning”" or "Sample papers (offline)".
    private var headerText: String {
        if viewModel.shownQuery.isEmpty {
            return "Sample papers (offline)"
        }
        return "Results for “\(viewModel.shownQuery)”"
    }
}
