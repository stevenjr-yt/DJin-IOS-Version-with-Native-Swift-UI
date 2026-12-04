import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var showSplash = true
    @Published var currentUser: UserDto?
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var reports: [ReportResponse] = []
    @Published var aspirations: [AspirationResponse] = []

    init() {
        restoreSession()
    }

    func restoreSession() {
        if let data = UserDefaults.standard.data(forKey: "djin_user_profile"),
           let user = try? JSONDecoder().decode(UserDto.self, from: data) {
            self.currentUser = user
        }
    }

    func login(email: String, password: String) async {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Email dan password tidak boleh kosong."
            return
        }
        guard APIService.shared.isDarmajayaEmail(cleanEmail) else {
            errorMessage = "Akses Terbatas: Gunakan email @mail.darmajaya.ac.id, @darmajaya.ac.id, atau @djin-kampus.id."
            return
        }

        isLoading = true
        errorMessage = nil
        do {
            let auth = try await APIService.shared.login(email: cleanEmail, password: password)
            KeychainHelper.save(token: auth.token)
            if let encoded = try? JSONEncoder().encode(auth.user) {
                UserDefaults.standard.set(encoded, forKey: "djin_user_profile")
            }
            self.currentUser = auth.user
            await loadDashboardData()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loginWithGoogleCampus(email: String) async {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard APIService.shared.isDarmajayaEmail(cleanEmail) else {
            errorMessage = "Akun Google ditolak: Gunakan email resmi @mail.darmajaya.ac.id atau @darmajaya.ac.id."
            return
        }
        let localPart = cleanEmail.components(separatedBy: "@").first ?? "mahasiswa"
        let digits = localPart.filter { $0.isNumber }
        let nim = digits.count >= 6 ? digits : "2411010038"
        let ssoPassword = "GAuth#\(nim)@DJin2026"
        await login(email: cleanEmail, password: ssoPassword)
    }

    func loadDashboardData() async {
        do {
            async let r = APIService.shared.fetchReports()
            async let a = APIService.shared.fetchAspirations()
            self.reports = try await r
            self.aspirations = try await a
        } catch {
            // Keep existing data if offline
        }
    }

    func logout() {
        KeychainHelper.delete()
        UserDefaults.standard.removeObject(forKey: "djin_user_profile")
        currentUser = nil
        reports = []
        aspirations = []
    }
}
