//
//  AuthViewModel.swift
//  PaperTrail
//
//  Handles login, registration and logout with Firebase Authentication
//  (email + password). RootView watches `user` to decide which screen to show.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

// @MainActor: all code in this class runs on the main thread,
// which is required because it changes what is on screen.
@MainActor
class AuthViewModel: ObservableObject {

    // The logged-in Firebase user, or nil when nobody is logged in.
    @Published var user: User?

    // True while a login / registration request is running (shows a ProgressView).
    @Published var isLoading = false

    // A readable error, shown in red on the login screen.
    @Published var errorMessage: String?

    // Keeps the auth listener alive. This view model lives as long as the app,
    // so the listener never needs to be removed.
    private var authListener: NSObjectProtocol?

    init() {
        // Firebase saves the logged-in user on the device. Reading it here
        // means a returning user goes straight to the tabs after a restart.
        user = Auth.auth().currentUser

        // The listener runs every time the user logs in or logs out.
        authListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.user = user
        }
    }

    // MARK: - Login

    func login(email: String, password: String) async {
        guard checkFields(email: email, password: password) else { return }

        isLoading = true
        errorMessage = nil
        do {
            // `try await` waits for Firebase. If it fails we jump to `catch`.
            _ = try await Auth.auth().signIn(withEmail: email, password: password)
            // No need to set `user` here: the auth listener above does it,
            // and RootView then switches to MainTabView.
        } catch {
            errorMessage = readableMessage(for: error)
        }
        isLoading = false
    }

    // MARK: - Registration

    func register(email: String, password: String) async {
        guard checkFields(email: email, password: password) else { return }

        isLoading = true
        errorMessage = nil
        do {
            // 1. Create the account in Firebase Authentication.
            let result = try await Auth.auth().createUser(withEmail: email, password: password)

            // 2. Create the Firestore document users/{uid} with email and createdAt.
            let userData: [String: Any] = [
                "email": email,
                "createdAt": FieldValue.serverTimestamp()   // the server's clock, not the phone's
            ]
            try await Firestore.firestore()
                .collection("users")
                .document(result.user.uid)
                .setData(userData)
        } catch {
            errorMessage = readableMessage(for: error)
        }
        isLoading = false
    }

    // MARK: - Logout

    func logout() {
        do {
            try Auth.auth().signOut()
            // The auth listener sets `user` to nil, so RootView shows LoginView again.
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Helpers

    // Simple check before we call Firebase. Returns false if a field is empty.
    private func checkFields(email: String, password: String) -> Bool {
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        if trimmedEmail.isEmpty || password.isEmpty {
            errorMessage = "Please enter your email and password."
            return false
        }
        return true
    }

    // Turns Firebase's error codes into short, friendly sentences.
    // Unknown errors fall back to Firebase's own message.
    private func readableMessage(for error: Error) -> String {
        let code = (error as NSError).code

        switch code {
        case AuthErrorCode.wrongPassword.rawValue,
             AuthErrorCode.invalidCredential.rawValue,
             AuthErrorCode.userNotFound.rawValue:
            return "Wrong email or password."
        case AuthErrorCode.weakPassword.rawValue:
            return "The password is too weak. Use at least 6 characters."
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return "This email is already used by another account."
        case AuthErrorCode.invalidEmail.rawValue:
            return "This email address is not valid."
        case AuthErrorCode.networkError.rawValue:
            return "No internet connection. Please try again."
        default:
            return error.localizedDescription
        }
    }
}
