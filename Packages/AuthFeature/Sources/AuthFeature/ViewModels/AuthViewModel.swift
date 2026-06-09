import Foundation
import Observation
import Networking
import AppCore

@MainActor
@Observable
public final class AuthViewModel {
    public var email: String = ""
    public var password: String = ""
    public var firstName: String = ""
    public var lastName: String = ""
    public var isSubmitting: Bool = false
    public var errorMessage: String?

    private let service: AuthServicing
    private let session: SessionStore

    public init(service: AuthServicing, session: SessionStore) {
        self.service = service
        self.session = session
    }

    public func submitLogin() async {
        guard validateEmail(), validatePassword() else { return }
        isSubmitting = true; errorMessage = nil
        defer { isSubmitting = false }
        do {
            let s = try await service.login(email: email, password: password)
            await session.setSession(s)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Login failed."
        }
    }

    public func submitRegister() async {
        guard validateEmail(), validatePassword() else { return }
        isSubmitting = true; errorMessage = nil
        defer { isSubmitting = false }
        do {
            let s = try await service.register(email: email, password: password,
                                               firstName: firstName.isEmpty ? nil : firstName,
                                               lastName: lastName.isEmpty ? nil : lastName)
            await session.setSession(s)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Registration failed."
        }
    }

    public func submitApple(payload: AppleLoginRequest) async {
        isSubmitting = true; errorMessage = nil
        defer { isSubmitting = false }
        do {
            let s = try await service.appleSignIn(payload)
            await session.setSession(s)
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Apple Sign In failed."
        }
    }

    private func validateEmail() -> Bool {
        let pattern = #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#
        let valid = email.range(of: pattern, options: .regularExpression) != nil
        if !valid { errorMessage = "Please enter a valid email." }
        return valid
    }

    private func validatePassword() -> Bool {
        if password.count < 8 {
            errorMessage = "Password must be at least 8 characters."
            return false
        }
        return true
    }
}
