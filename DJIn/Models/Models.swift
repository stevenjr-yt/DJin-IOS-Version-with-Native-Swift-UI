import Foundation

struct UserDto: Codable, Identifiable {
    let id: String
    let nim: String
    let name: String
    let email: String
    let prodi: String
    let avatarUrl: String?
    let role: String
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct AuthResponse: Codable {
    let token: String
    let user: UserDto
}

struct ReportResponse: Codable, Identifiable {
    let id: String
    let code: String
    let building: String
    let room: String
    let category: String
    let urgency: String
    let description: String
    let photoUrl: String?
    let status: String
    let createdAt: String
    let updatedAt: String
    let technicianPhotoUrl: String?
}

struct AspirationResponse: Codable, Identifiable {
    let id: String
    let title: String
    let content: String
    let category: String
    let isAnonymous: Bool
    let authorName: String
    let authorNim: String?
    let upvoteCount: Int
    let isUpvoted: Bool
    let isOfficialResponse: Bool
    let officialResponse: String?
    let createdAt: String
}

struct CreateAspirationRequest: Codable {
    let title: String
    let content: String
    let category: String
    let isAnonymous: Bool
}
