import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showGoogleSheet = false
    @State private var googleEmail = ""

    var body: some View {
        ZStack(alignment: .top) {
            Color(red: 0.945, green: 0.961, blue: 0.976)
                .ignoresSafeArea()

            // Top Deep-Blue Gradient Header
            LinearGradient(
                colors: [
                    Color(red: 0.039, green: 0.114, blue: 0.271),
                    Color(red: 0.075, green: 0.212, blue: 0.478),
                    Color(red: 0.118, green: 0.314, blue: 0.784)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 310)
            .clipShape(RoundedCornerShape(radius: 28, corners: [.bottomLeft, .bottomRight]))
            .ignoresSafeArea(edges: .top)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Brand Header
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(Color(red: 0.145, green: 0.388, blue: 0.922))
                                    .frame(width: 44, height: 44)
                                Text("DJ")
                                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("DJ'in Campus")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Digital Campus Hub")
                                    .font(.system(size: 12.5))
                                    .foregroundColor(Color(red: 0.576, green: 0.773, blue: 0.992))
                            }
                        }

                        Text("Lapor Fasilitas,\nAspirasi & Info Kampus")
                            .font(.system(size: 24, weight: .heavy))
                            .foregroundColor(.white)
                            .lineSpacing(4)

                        Text("© 2026 DJ'in — Digital Campus Hub")
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.576, green: 0.773, blue: 0.992).opacity(0.85))
                    }
                    .padding(.top, 16)
                    .padding(.horizontal, 4)

                    // Floating White Login Card
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Masuk Sistem")
                                .font(.system(size: 22, weight: .heavy))
                                .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.165))
                            Text("Masuk ke akun kampus Anda.")
                                .font(.system(size: 14))
                                .foregroundColor(Color(red: 0.392, green: 0.455, blue: 0.545))
                        }

                        // Email Input
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Email Kampus")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color(red: 0.200, green: 0.255, blue: 0.333))
                            TextField("Masukkan email kampus", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .padding(13)
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color(red: 0.796, green: 0.835, blue: 0.882), lineWidth: 1)
                                )
                        }

                        // Password Input
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Password")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Color(red: 0.200, green: 0.255, blue: 0.333))
                            HStack {
                                if showPassword {
                                    TextField("Masukkan password", text: $password)
                                } else {
                                    SecureField("Masukkan password", text: $password)
                                }
                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Image(systemName: showPassword ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(13)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(red: 0.796, green: 0.835, blue: 0.882), lineWidth: 1)
                            )
                        }

                        if let error = appState.errorMessage {
                            Text(error)
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(.red)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.red.opacity(0.08))
                                .cornerRadius(10)
                        }

                        // Primary CTA Button
                        Button {
                            Task {
                                await appState.login(email: email, password: password)
                            }
                        } label: {
                            HStack {
                                if appState.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Masuk Dashboard")
                                        .font(.system(size: 15, weight: .bold))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(red: 0.145, green: 0.388, blue: 0.922))
                            .cornerRadius(12)
                            .shadow(color: Color(red: 0.145, green: 0.388, blue: 0.922).opacity(0.3), radius: 6, y: 3)
                        }
                        .disabled(appState.isLoading)

                        // Google Kampus Button
                        Button {
                            showGoogleSheet = true
                        } label: {
                            HStack(spacing: 10) {
                                Text("G")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(Color(red: 0.259, green: 0.522, blue: 0.957))
                                    .frame(width: 24, height: 24)
                                    .background(Color(red: 0.945, green: 0.961, blue: 0.976))
                                    .clipShape(Circle())
                                Text("Masuk dengan Google Kampus")
                                    .font(.system(size: 13.5, weight: .semibold))
                                    .foregroundColor(Color(red: 0.118, green: 0.161, blue: 0.231))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(red: 0.886, green: 0.910, blue: 0.941), lineWidth: 1)
                            )
                        }
                        .disabled(appState.isLoading)

                        Divider().padding(.vertical, 6)

                        HStack(spacing: 4) {
                            Spacer()
                            Text("Created by")
                                .foregroundColor(Color(red: 0.392, green: 0.455, blue: 0.545))
                            Text("SteVenJr Studio")
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.145, green: 0.388, blue: 0.922))
                            Spacer()
                        }
                        .font(.system(size: 12.5))
                    }
                    .padding(22)
                    .background(Color.white)
                    .cornerRadius(22)
                    .shadow(color: Color.black.opacity(0.08), radius: 14, y: 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .alert("Masuk dengan Google Kampus", isPresented: $showGoogleSheet) {
            TextField("nim@mail.darmajaya.ac.id", text: $googleEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            Button("Lanjutkan") {
                Task { await appState.loginWithGoogleCampus(email: googleEmail) }
            }
            Button("Batal", role: .cancel) {}
        } message: {
            Text("Masukkan akun Google resmi civitas IIB Darmajaya Anda.")
        }
    }
}

struct RoundedCornerShape: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
