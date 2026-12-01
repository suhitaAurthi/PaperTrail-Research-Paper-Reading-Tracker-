//
//  RootView.swift
//  PaperTrail
//
//  The first view. Shows LoginView when nobody is logged in,
//  otherwise the three tabs.
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var libraryViewModel: LibraryViewModel

    var body: some View {
        Group {
            if authViewModel.user == nil {
                LoginView()
            } else {
                MainTabView()
            }
        }
        // Runs once at launch and again every time `user` changes.
        // It starts the Library's Firestore listener for a logged-in user
        // and stops it when the user logs out.
        .onReceive(authViewModel.$user) { user in
            if let user = user {
                libraryViewModel.startListening(userID: user.uid)
            } else {
                libraryViewModel.stopListening()
            }
        }
    }
}
