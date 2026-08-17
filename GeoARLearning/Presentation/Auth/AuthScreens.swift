import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct SignInRoute: View {
    @EnvironmentObject private var session: GeoMeNowSession
    let authenticate: (String, String) async throws -> AppUser
    let onCreateAccount: () -> Void
    let onForgotPassword: () -> Void
    var onContinueAsGuest: () -> Void = {}
    let oauth: (String) async throws -> AppUser

    @State private var name = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var showPassword = false
    @State private var isLoading = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    logo
                    Spacer()
                    Menu {
                        Button("English (US)") { session.setLanguage("en") }
                        Button("العربية") { session.setLanguage("ar") }
                    } label: {
                        Image(systemName: "globe")
                            .font(.headline)
                            .foregroundStyle(GeoMeNowTheme.teal700)
                            .frame(width: 40, height: 40)
                            .background(GeoMeNowTheme.teal50, in: Circle())
                    }
                }
                Text(L10n.string("auth_welcome_back"))
                    .font(.system(size: 30, weight: .heavy))
                    .foregroundStyle(GeoMeNowTheme.neutral900)
                    .padding(.top, 28)

                Text(L10n.string("auth_signin_subtitle"))
                    .font(.system(size: 16))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                    .lineSpacing(4)
                    .padding(.top, 8)

                FigmaField(
                    label: L10n.string("auth_full_name_label"),
                    placeholder: L10n.string("auth_name_placeholder"),
                    text: $name,
                    icon: "person.fill"
                )
                .padding(.top, 30)

                FigmaPasswordField(
                    label: L10n.string("auth_password_label"),
                    placeholder: L10n.string("auth_password_placeholder"),
                    text: $password,
                    showPassword: $showPassword
                )
                .padding(.top, 18)

                Button(L10n.string("auth_forgot_password"), action: onForgotPassword)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(GeoMeNowTheme.teal500)
                    .padding(.vertical, 14)

                FigmaPrimaryButton(title: isLoading ? L10n.string("auth_signing_in") : L10n.string("auth_sign_in")) {
                    guard !name.isEmpty, !password.isEmpty else {
                        errorMessage = L10n.string("auth_enter_name_password")
                        return
                    }
                    errorMessage = nil
                    isLoading = true
                    Task {
                        do {
                            let user = try await authenticate(name.trimmingCharacters(in: .whitespacesAndNewlines), password)
                            session.signIn(user: user)
                            isLoading = false
                            name = ""
                            password = ""
                        } catch {
                            isLoading = false
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .disabled(isLoading)
                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GeoMeNowTheme.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }

                FigmaOutlineButton(title: L10n.string("auth_create_account"), action: onCreateAccount)
                    .padding(.top, 12)

                Button(L10n.string("auth_continue_as_guest"), action: onContinueAsGuest)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(GeoMeNowTheme.teal700)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .disabled(isLoading)

                OrDivider().padding(.vertical, 24)

                FigmaSocialButton(
                    icon: "apple.logo",
                    title: isLoading ? L10n.string("auth_connecting_apple") : L10n.string("auth_continue_apple")
                ) {
                    signInOAuth("apple")
                }
                FigmaSocialButton(
                    icon: "globe",
                    title: isLoading ? L10n.string("auth_connecting_google") : L10n.string("auth_continue_google")
                ) {
                    signInOAuth("google")
                }
                .padding(.top, 12)

                AuthLegalFooter()
                    .padding(.top, 28)
                    .padding(.bottom, 18)
            }
            .padding(.horizontal, 36)
        }
        .background(.white)
        .scrollDismissesKeyboard(.interactively)
        .toolbar(.hidden, for: .navigationBar)
        .id(session.locale.identifier)
    }

    private func signInOAuth(_ provider: String) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true
        Task {
            do {
                let user = try await oauth(provider)
                session.signIn(user: user)
                isLoading = false
            } catch {
                isLoading = false
                errorMessage = error.localizedDescription
            }
        }
    }

    private var logo: some View {
        Group {
            if let image = bundledImage(named: "geomenow_logo") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 148, height: 62)
            }
        }
        .padding(.top, 10)
    }
}

struct CreateAccountRoute: View {
    let onComplete: (String, String, String) async throws -> AppUser
    let oauth: (String) async throws -> AppUser
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: GeoMeNowSession
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var accepted = false
    @State private var showPassword = false
    @State private var showConfirm = false
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var mismatch: Bool {
        !confirmPassword.isEmpty && password != confirmPassword
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 14) {
                    Button { dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(GeoMeNowTheme.neutral700)
                            .frame(width: 42, height: 42)
                            .background(GeoMeNowTheme.neutral100, in: Circle())
                    }
                    if let image = bundledImage(named: "geomenow_logo") {
                        Image(uiImage: image).resizable().scaledToFit().frame(width: 130, height: 54)
                    }
                    Spacer()
                }

                Text(L10n.string("auth_create_account"))
                    .font(.system(size: 30, weight: .heavy))
                    .padding(.top, 18)
                Text(L10n.string("auth_create_subtitle"))
                    .font(.system(size: 15))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                    .lineSpacing(3)
                    .padding(.top, 8)

                FigmaField(
                    label: L10n.string("auth_full_name_label"),
                    placeholder: L10n.string("auth_name_placeholder"),
                    text: $name,
                    icon: "person.fill"
                )
                .padding(.top, 26)
                FigmaField(
                    label: L10n.string("auth_email_label"),
                    placeholder: L10n.string("auth_email_placeholder"),
                    text: $email,
                    icon: "envelope.fill"
                )
                .padding(.top, 18)
                FigmaPasswordField(
                    label: L10n.string("auth_create_password_label"),
                    placeholder: L10n.string("auth_password_placeholder"),
                    text: $password,
                    showPassword: $showPassword
                )
                .padding(.top, 18)
                FigmaPasswordField(
                    label: L10n.string("auth_confirm_password_label"),
                    placeholder: L10n.string("auth_password_placeholder"),
                    text: $confirmPassword,
                    showPassword: $showConfirm,
                    isError: mismatch
                )
                .padding(.top, 18)

                if mismatch {
                    Text(L10n.string("auth_passwords_mismatch"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(GeoMeNowTheme.error)
                        .padding(.top, 6)
                }

                Button { accepted.toggle() } label: {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 5)
                            .stroke(GeoMeNowTheme.neutral300, lineWidth: 1)
                            .fill(accepted ? GeoMeNowTheme.teal500 : .white)
                            .frame(width: 20, height: 20)
                            .overlay {
                                if accepted {
                                    Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                                }
                            }
                        termsAgreementText
                        Spacer()
                    }
                }
                .padding(.top, 20)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(GeoMeNowTheme.error)
                        .padding(.top, 8)
                }

                FigmaPrimaryButton(
                    title: isLoading ? L10n.string("auth_creating_account") : L10n.string("auth_create_account")
                ) {
                    submit()
                }
                .disabled(isLoading)
                .padding(.top, 28)

                HStack {
                    Spacer()
                    Text(L10n.string("auth_already_account")).foregroundStyle(GeoMeNowTheme.neutral700)
                    Button(L10n.string("auth_sign_in")) { dismiss() }
                        .fontWeight(.bold)
                        .foregroundStyle(GeoMeNowTheme.teal500)
                    Spacer()
                }
                .font(.system(size: 14))
                .padding(.top, 26)

                OrDivider().padding(.vertical, 22)
                FigmaSocialButton(icon: "apple.logo", title: L10n.string("auth_continue_apple")) {
                    signInOAuth("apple")
                }
                FigmaSocialButton(icon: "globe", title: L10n.string("auth_continue_google")) {
                    signInOAuth("google")
                }
                .padding(.top, 12)
                Spacer(minLength: 16)
            }
            .padding(.horizontal, 36)
        }
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .id(session.locale.identifier)
    }

    private var termsAgreementText: Text {
        let prefix = L10n.string("auth_terms_agree_prefix")
        let terms = L10n.string("onboarding_terms_link")
        let privacy = L10n.string("onboarding_privacy_link")
        return Text(prefix).foregroundStyle(GeoMeNowTheme.neutral700)
            + Text(terms).foregroundStyle(GeoMeNowTheme.teal500)
            + Text(" & ").foregroundStyle(GeoMeNowTheme.neutral700)
            + Text(privacy).foregroundStyle(GeoMeNowTheme.teal500)
    }

    private func submit() {
        errorMessage = nil
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = L10n.string("auth_complete_fields")
            return
        }
        guard !mismatch else {
            errorMessage = L10n.string("auth_passwords_mismatch")
            return
        }
        guard accepted else {
            errorMessage = L10n.string("auth_must_agree")
            return
        }
        isLoading = true
        Task {
            do {
                _ = try await onComplete(name, email, password)
                isLoading = false
                dismiss()
            } catch {
                isLoading = false
                errorMessage = error.localizedDescription
            }
        }
    }

    private func signInOAuth(_ provider: String) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true
        Task {
            do {
                let user = try await oauth(provider)
                session.signIn(user: user)
                isLoading = false
            } catch {
                isLoading = false
                errorMessage = error.localizedDescription
            }
        }
    }
}

struct ForgotPasswordRoute: View {
    let forgotPassword: (String) async throws -> String
    let onCreateAccount: () -> Void
    let onSignIn: () -> Void
    @EnvironmentObject private var session: GeoMeNowSession
    @State private var email = ""
    @State private var message: String?
    @State private var isError = false
    @State private var isLoading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let image = bundledImage(named: "geomenow_logo") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 148, height: 62)
                    .padding(.top, 10)
            }
            Text(L10n.string("forgot_password_title"))
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(GeoMeNowTheme.neutral900)
                .padding(.top, 44)
            Text(L10n.string("forgot_password_body"))
                .font(.system(size: 16))
                .foregroundStyle(GeoMeNowTheme.neutral600)
                .lineSpacing(4)
                .padding(.top, 8)

            FigmaField(
                label: L10n.string("forgot_password_email_label"),
                placeholder: L10n.string("forgot_password_email_placeholder"),
                text: $email,
                icon: "envelope.fill"
            )
            .padding(.top, 24)

            if let message {
                Text(message)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(isError ? GeoMeNowTheme.error : GeoMeNowTheme.teal700)
                    .padding(.top, 8)
            }

            FigmaPrimaryButton(
                title: isLoading ? L10n.string("forgot_password_sending") : L10n.string("forgot_password_send")
            ) {
                sendReset()
            }
            .disabled(isLoading)
            .padding(.top, 24)

            FigmaOutlineButton(title: L10n.string("forgot_password_create_account"), action: onCreateAccount)
                .padding(.top, 12)

            Spacer()

            HStack(spacing: 4) {
                Text(L10n.string("forgot_password_remembered"))
                    .foregroundStyle(GeoMeNowTheme.neutral600)
                Button(L10n.string("forgot_password_sign_in"), action: onSignIn)
                    .fontWeight(.bold)
                    .underline()
                    .foregroundStyle(GeoMeNowTheme.teal500)
            }
            .font(.system(size: 14))
            .frame(maxWidth: .infinity)
            .padding(.bottom, 18)
        }
        .padding(.horizontal, 36)
        .background(.white)
        .toolbar(.hidden, for: .navigationBar)
        .id(session.locale.identifier)
    }

    private func sendReset() {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.contains("@") else {
            message = L10n.string("forgot_password_enter_email")
            isError = true
            return
        }
        isLoading = true
        message = nil
        Task {
            do {
                message = try await forgotPassword(trimmed)
                isError = false
                isLoading = false
            } catch {
                message = error.localizedDescription
                isError = true
                isLoading = false
            }
        }
    }
}

private struct AuthLegalFooter: View {
    var body: some View {
        let prefix = L10n.string("onboarding_terms_prefix")
        let terms = L10n.string("onboarding_terms_link")
        let and = L10n.string("onboarding_terms_and")
        let privacy = L10n.string("onboarding_privacy_link")
        let suffix = L10n.string("onboarding_terms_suffix")
        (Text(prefix).foregroundStyle(GeoMeNowTheme.neutral500)
            + Text(terms).foregroundStyle(GeoMeNowTheme.teal500).underline()
            + Text(and).foregroundStyle(GeoMeNowTheme.neutral500)
            + Text(privacy).foregroundStyle(GeoMeNowTheme.teal500).underline()
            + Text(suffix).foregroundStyle(GeoMeNowTheme.neutral500))
            .font(.system(size: 11, weight: .medium))
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
    }
}

private struct FigmaField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
            HStack(spacing: 12) {
                Image(systemName: icon).font(.system(size: 14)).foregroundStyle(GeoMeNowTheme.neutral500)
                TextField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(GeoMeNowTheme.neutral900)
                    .autocorrectionDisabled()
                    #if canImport(UIKit)
                    .textInputAutocapitalization(.never)
                    #endif
            }
            .padding(.horizontal, 15)
            .frame(height: 54)
            .background(Color(red: 0.985, green: 0.99, blue: 0.995))
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(GeoMeNowTheme.neutral300, lineWidth: 1))
        }
    }
}

private struct FigmaPasswordField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @Binding var showPassword: Bool
    var isError: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.system(size: 12, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral600)
            HStack(spacing: 12) {
                Image(systemName: "lock.fill").font(.system(size: 14)).foregroundStyle(GeoMeNowTheme.neutral500)
                Group {
                    if showPassword { TextField(placeholder, text: $text) }
                    else { SecureField(placeholder, text: $text) }
                }
                .font(.system(size: 15, weight: .medium))
                Button { showPassword.toggle() } label: {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(GeoMeNowTheme.neutral500)
                }
                .accessibilityLabel(L10n.string(showPassword ? "auth_hide_password" : "auth_show_password"))
            }
            .padding(.horizontal, 15)
            .frame(height: 54)
            .background(isError ? GeoMeNowTheme.errorContainer : Color(red: 0.985, green: 0.99, blue: 0.995))
            .clipShape(RoundedRectangle(cornerRadius: 13))
            .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .stroke(isError ? GeoMeNowTheme.error : GeoMeNowTheme.neutral300, lineWidth: 1)
            )
        }
    }
}

private struct FigmaPrimaryButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 15, weight: .bold))
                .frame(maxWidth: .infinity).frame(height: 53)
                .foregroundStyle(.white)
                .background(GeoMeNowTheme.teal500)
                .clipShape(Capsule())
        }
    }
}

private struct FigmaOutlineButton: View {
    let title: String
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title).font(.system(size: 15, weight: .bold))
                .frame(maxWidth: .infinity).frame(height: 53)
                .foregroundStyle(GeoMeNowTheme.teal500)
                .background(.white)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(GeoMeNowTheme.teal500, lineWidth: 1))
        }
    }
}

private struct OrDivider: View {
    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
            Text(L10n.string("auth_or")).font(.system(size: 12, weight: .bold)).foregroundStyle(GeoMeNowTheme.neutral500)
            Rectangle().fill(GeoMeNowTheme.neutral200).frame(height: 1)
        }
    }
}

private struct FigmaSocialButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 18) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 22)
                Text(title).font(.system(size: 15, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 26)
            .frame(maxWidth: .infinity).frame(height: 53)
            .foregroundStyle(GeoMeNowTheme.neutral900)
            .background(.white)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(GeoMeNowTheme.neutral200, lineWidth: 1))
        }
    }
}
