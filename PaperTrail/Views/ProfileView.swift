//
//  ProfileView.swift
//  PaperTrail
//
//  Tab 3: the logged-in email, reading counts and the Logout button.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var libraryViewModel: LibraryViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    LabeledContent("Email", value: authViewModel.user?.email ?? "Unknown")
                }

                Section("Reading") {
                    LabeledContent("Saved papers", value: String(libraryViewModel.totalCount))
                    LabeledContent("To Read", value: String(libraryViewModel.toReadCount))
                    LabeledContent("Completed", value: String(libraryViewModel.completedCount))
                }

                Section {
                    Button("Logout", role: .destructive) {
                        // 1. Remove the Firestore listener and clear the library.
                        libraryViewModel.stopListening()
                        // 2. Sign out of Firebase. RootView then shows LoginView.
                        authViewModel.logout()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Profile")
        }
    }
}
