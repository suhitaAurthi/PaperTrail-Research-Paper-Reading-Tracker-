//
//  LoginView.swift
//  PaperTrail
//
//  One Form for both "Login" and "Create Account".
//  A button at the bottom switches between the two modes.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    // @State: values that belong only to this screen.
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    var body: some View {
        NavigationStack {
            Form {
                // App name and a one-line description.
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Image(systemName: "doc.text.magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.accentColor)
                        Text("PaperTrail")
                            .font(.title2)
                            .bold()
                        Text("Find research papers and track what you have read.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                // Email and password fields.
                Section {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    SecureField("Password", text: $password)
                } footer: {
                    if isCreatingAccount {
                        Text("Use at least 6 characters.")
                    }
                }

                // The main button. Shows a spinner while Firebase is working.
                Section {
                    Button {
                        Task {
                            if isCreatingAccount {
                                await authViewModel.register(email: email, password: password)
                            } else {
                                await authViewModel.login(email: email, password: password)
                            }
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if authViewModel.isLoading {
                                ProgressView()
                            } else {
                                Text(isCreatingAccount ? "Create Account" : "Login")
                                    .bold()
                            }
                            Spacer()
                        }
                    }
                    .disabled(authViewModel.isLoading)
                }

                // Red error text from Firebase (wrong password, weak password, ...).
                if let message = authViewModel.errorMessage {
                    Section {
                        Text(message)
                            .foregroundColor(.red)
                    }
                }

                // Switches between Login and Create Account.
                Section {
                    Button(isCreatingAccount ? "Already have an account? Login"
                                             : "New here? Create an account") {
                        isCreatingAccount.toggle()
                        authViewModel.errorMessage = nil
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle(isCreatingAccount ? "Create Account" : "Login")
        }
    }
}
