//
//  PaperTrailApp.swift
//  PaperTrail – Research Paper Reading Tracker
//
//  The entry point of the app. It starts Firebase, creates the two shared
//  view models and hands them to every screen with .environmentObject.
//

import SwiftUI
import FirebaseCore

@main
struct PaperTrailApp: App {

    // @StateObject keeps these objects alive for the whole life of the app.
    // SwiftUI creates them the first time `body` needs them, which happens
    // AFTER init() below, so Firebase is already configured by then.
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var libraryViewModel = LibraryViewModel()

    init() {
        // Reads GoogleService-Info.plist and connects the app to Firebase.
        // This must run before we touch Auth or Firestore.
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                // Every view inside RootView can now read these two objects
                // with @EnvironmentObject.
                .environmentObject(authViewModel)
                .environmentObject(libraryViewModel)
        }
    }
}
