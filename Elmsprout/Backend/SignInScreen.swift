//
//  SignInScreen.swift
//  Elmsprout
//
//  Gate screen shown when the user has no Supabase session. One button:
//  Sign in with Apple. On success, the AuthState listener flips the gate
//  and ContentView routes onward to onboarding (or tabs if returning user).
//

import SwiftUI
import AuthenticationServices
import Supabase

struct SignInScreen: View {
    @State private var currentNonce: String?
    @State private var isWorking = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                Text("🌱")
                    .font(.system(size: 88))
                Text("Elmsprout")
                    .font(.system(size: 36, weight: .bold))
                Text("Quit short-form video.\nGrow your tree.")
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(spacing: 12) {
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                SignInWithAppleButton(.signIn) { request in
                    // Atomic: lock + nonce together. Stops a fast double-tap
                    // from firing two concurrent flows with mismatched nonces.
                    guard !isWorking else { return }
                    isWorking = true
                    let raw = AppleNonce.random()
                    currentNonce = raw
                    request.requestedScopes = [.fullName, .email]
                    request.nonce = AppleNonce.sha256(raw)
                } onCompletion: { result in
                    handleResult(result)
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .disabled(isWorking)
                .opacity(isWorking ? 0.6 : 1)

                Text("Your streak syncs across devices.\nWe never share your data.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }

    private func handleResult(_ result: Result<ASAuthorization, Error>) {
        Task {
            do {
                let auth = try result.get()
                guard let cred = auth.credential as? ASAuthorizationAppleIDCredential else {
                    throw AuthError.badCredential
                }
                guard let nonce = currentNonce else { throw AuthError.missingNonce }
                guard let tokenData = cred.identityToken,
                      let idToken = String(data: tokenData, encoding: .utf8)
                else { throw AuthError.missingIdToken }

                errorMessage = nil

                let session = try await SupabaseManager.shared.auth.signInWithIdToken(
                    credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
                )

                // Apple returns fullName ONLY on first sign-in — persist it now or it's gone forever.
                if let nameComponents = cred.fullName {
                    let formatter = PersonNameComponentsFormatter()
                    let fullName = formatter.string(from: nameComponents)
                    if !fullName.isEmpty {
                        try? await SupabaseManager.shared
                            .from("profiles")
                            .update(ProfileNameUpdate(display_name: fullName))
                            .eq("id", value: session.user.id)
                            .execute()
                    }
                }

                isWorking = false
            } catch {
                isWorking = false
                currentNonce = nil
                // Apple "cancel" tap surfaces as ASAuthorizationError.canceled;
                // treat as silent dismiss rather than an error to show.
                if let authError = error as? ASAuthorizationError,
                   authError.code == .canceled {
                    return
                }
                errorMessage = "Couldn't sign in: \(error.localizedDescription)"
            }
        }
    }

    private enum AuthError: LocalizedError {
        case badCredential, missingNonce, missingIdToken

        var errorDescription: String? {
            switch self {
            case .badCredential: "Apple returned an unexpected credential."
            case .missingNonce:  "Sign-in lost its security nonce. Try again."
            case .missingIdToken: "Apple didn't return an identity token."
            }
        }
    }

    private struct ProfileNameUpdate: Encodable {
        let display_name: String
    }
}

#Preview {
    SignInScreen()
}
