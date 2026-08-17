import SwiftUI

struct GeoMeNowRootView: View {
    @EnvironmentObject private var session: GeoMeNowSession
    let container: AppContainer
    @State private var authRoute: AuthRoute?
    @State private var launchArAfterSetup = false

    enum AuthRoute: Hashable {
        case createAccount
        case forgotPassword
    }

    var body: some View {
        Group {
            if !session.isOnboarded {
                OnboardingRoute {
                    session.completeOnboarding()
                }
            } else if !session.canAccessMain {
                NavigationStack {
                    SignInRoute(
                        authenticate: { email, password in
                            let user = try await container.authRepository.login(identifier: email, password: password)
                            session.signIn(user: user)
                            return user
                        },
                        onCreateAccount: {
                            authRoute = .createAccount
                        },
                        onForgotPassword: {
                            authRoute = .forgotPassword
                        },
                        onContinueAsGuest: {
                            session.enterGuestMode()
                        },
                        oauth: { provider in
                            let user = try await container.authRepository.oauth(provider: provider)
                            session.signIn(user: user)
                            return user
                        }
                    )
                    .navigationDestination(item: $authRoute) { route in
                        switch route {
                        case .createAccount:
                            CreateAccountRoute(
                                onComplete: { name, email, password in
                                    let user = try await container.authRepository.register(name: name, email: email, password: password)
                                    session.signIn(user: user)
                                    return user
                                },
                                oauth: { provider in
                                    let user = try await container.authRepository.oauth(provider: provider)
                                    session.signIn(user: user)
                                    return user
                                }
                            )
                        case .forgotPassword:
                            ForgotPasswordRoute(
                                forgotPassword: { email in
                                    try await container.authRepository.forgotPassword(email: email)
                                },
                                onCreateAccount: {
                                    authRoute = .createAccount
                                },
                                onSignIn: {
                                    authRoute = nil
                                }
                            )
                        }
                    }
                }
            } else if !session.isSetupComplete {
                SetupStepRoute {
                    session.completeSetup()
                }
            } else if !session.isPermissionsComplete {
                PermissionSetupRoute(
                    container: container,
                    onComplete: { session.completePermissions() },
                    onLaunchAr: {
                        launchArAfterSetup = true
                        session.completePermissions()
                    }
                )
            } else {
                GeoMeNowAppShell(container: container, initialTab: launchArAfterSetup ? .ar : .home)
            }
        }
        .environmentObject(session)
        .environment(\.locale, session.locale)
        .environment(\.layoutDirection, session.locale.identifier.hasPrefix("ar") ? .rightToLeft : .leftToRight)
    }

}
