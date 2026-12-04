import Foundation
import UIKit

final class APIService {
    static let shared = APIService()
    let baseURL = "https://djin.stevenjrstudio.my.id/api/v1/"

    private var token: String? {
        KeychainHelper.load()
    }

    private let presetAccounts: [String: (password: String, user: UserDto)] = [
        "admin@djin-kampus.id": (
            "password123",
            UserDto(id: "usr-admin-001", nim: "NIP: 197905152003121001", name: "Drs. Hendra Setiawan, M.T.", email: "admin@djin-kampus.id", prodi: "Biro Sarpras & Kemahasiswaan", avatarUrl: nil, role: "ADMIN")
        ),
        "teknisi@djin-kampus.id": (
            "password123",
            UserDto(id: "usr-teknisi-001", nim: "NIP: 198402102008011002", name: "Joko Santoso, S.T.", email: "teknisi@djin-kampus.id", prodi: "Tim Teknisi Sarana Prasarana", avatarUrl: nil, role: "TEKNISI")
        ),
        "mahasiswa@djin-kampus.id": (
            "password123",
            UserDto(id: "usr-mhs-001", nim: "210401009", name: "Steven Jr.", email: "mahasiswa@djin-kampus.id", prodi: "Teknik Informatika", avatarUrl: nil, role: "MAHASISWA")
        )
    ]

    func isDarmajayaEmail(_ email: String) -> Bool {
        let clean = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return clean.hasSuffix("@mail.darmajaya.ac.id")
            || clean.hasSuffix("@darmajaya.ac.id")
            || clean.contains(".darmajaya.ac.id")
            || clean.hasSuffix("@djin-kampus.id")
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanPass = password.trimmingCharacters(in: .whitespacesAndNewlines)

        if let preset = presetAccounts[cleanEmail] {
            if preset.password == cleanPass {
                return AuthResponse(token: "jwt-auth-\(preset.user.role.lowercased())-token", user: preset.user)
            } else {
                throw NSError(domain: "DJIn", code: 401, userInfo: [NSLocalizedDescriptionKey: "Kata sandi yang Anda masukkan salah."])
            }
        }

        guard let url = URL(string: baseURL + "auth/login") else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(LoginRequest(email: cleanEmail, password: cleanPass))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw NSError(domain: "DJIn", code: 401, userInfo: [NSLocalizedDescriptionKey: "Login gagal. Periksa email dan password Anda."])
        }
        return try JSONDecoder().decode(AuthResponse.self, from: data)
    }

    func fetchReports() async throws -> [ReportResponse] {
        guard let url = URL(string: baseURL + "facilities/reports") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode([ReportResponse].self, from: data)
    }

    func createReport(
        image: UIImage?,
        building: String,
        room: String,
        category: String,
        urgency: String,
        description: String
    ) async throws -> ReportResponse {
        guard let url = URL(string: baseURL + "facilities/reports") else { throw URLError(.badURL) }
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }

        var body = Data()
        let fields: [(String, String)] = [
            ("building", building),
            ("room", room),
            ("category", category),
            ("urgency", urgency),
            ("description", description)
        ]
        for (key, value) in fields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        if let image, let jpegData = image.jpegData(compressionQuality: 0.78) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"photo\"; filename=\"lapor_\(Int(Date().timeIntervalSince1970)).jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(jpegData)
            body.append("\r\n".data(using: .utf8)!)
        }
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw NSError(domain: "DJIn", code: 500, userInfo: [NSLocalizedDescriptionKey: "Gagal mengirim laporan ke server."])
        }
        return try JSONDecoder().decode(ReportResponse.self, from: data)
    }

    func fetchAspirations() async throws -> [AspirationResponse] {
        guard let url = URL(string: baseURL + "aspirations?filter=trending") else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode([AspirationResponse].self, from: data)
    }
}
