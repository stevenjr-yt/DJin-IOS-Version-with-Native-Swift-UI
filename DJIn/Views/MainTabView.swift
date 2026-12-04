import SwiftUI
import UIKit

struct MainTabView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        TabView {
            ReportListView()
                .tabItem {
                    Label("Laporan", systemImage: "wrench.and.screwdriver.fill")
                }

            CreateReportView()
                .tabItem {
                    Label("Lapor", systemImage: "camera.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.crop.circle.fill")
                }
        }
        .tint(Color(red: 0.145, green: 0.388, blue: 0.922))
        .task {
            await appState.loadDashboardData()
        }
    }
}

struct ReportListView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            List {
                if appState.reports.isEmpty {
                    Text("Belum ada laporan fasilitas.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(appState.reports) { report in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(report.building)
                                    .font(.headline)
                                Spacer()
                                Text(report.status)
                                    .font(.caption.bold())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.blue.opacity(0.12))
                                    .foregroundColor(.blue)
                                    .cornerRadius(6)
                            }
                            Text("\(report.room) • \(report.category)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text(report.description)
                                .font(.body)
                                .lineLimit(2)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Laporan Fasilitas")
            .refreshable {
                await appState.loadDashboardData()
            }
        }
    }
}

struct CreateReportView: View {
    @EnvironmentObject var appState: AppState
    @State private var building = "Gedung B (Lab Komputer)"
    @State private var room = ""
    @State private var category = "Listrik / AC"
    @State private var urgency = "MEDIUM"
    @State private var description = ""
    @State private var selectedImage: UIImage?

    @State private var showPhotoSheet = false
    @State private var showImagePicker = false
    @State private var pickerSourceType: UIImagePickerController.SourceType = .camera
    @State private var isSubmitting = false
    @State private var statusAlert: String?

    let buildings = [
        "Gedung A (Rektorat)", "Gedung B (Lab Komputer)", "Gedung C (Kelas)",
        "Gedung D (Pascasarjana)", "Gedung E (Student Center)", "Gedung F (Perpustakaan)"
    ]
    let categories = ["Listrik / AC", "Furnitur / Meja", "Sanitasi / Toilet", "TI / Proyektor", "Lainnya"]
    let urgencies = ["LOW", "MEDIUM", "HIGH"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Foto Bukti Kerusakan") {
                    Button {
                        showPhotoSheet = true
                    } label: {
                        if let image = selectedImage {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 180)
                                .clipped()
                                .cornerRadius(12)
                        } else {
                            HStack {
                                Image(systemName: "camera.fill")
                                Text("Ambil Foto (Kamera / Galeri)")
                            }
                            .frame(maxWidth: .infinity, minHeight: 90)
                            .foregroundColor(.blue)
                        }
                    }
                }

                Section("Detail Lokasi & Kerusakan") {
                    Picker("Gedung", selection: $building) {
                        ForEach(buildings, id: \.self) { Text($0) }
                    }
                    TextField("Ruangan (Contoh: Lab B.2.1)", text: $room)
                    Picker("Kategori", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    Picker("Urgensi", selection: $urgency) {
                        ForEach(urgencies, id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                    TextField("Deskripsi kerusakan...", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section {
                    Button {
                        Task { await submitReport() }
                    } label: {
                        if isSubmitting {
                            ProgressView().frame(maxWidth: .infinity)
                        } else {
                            Text("Kirim Laporan Fasilitas")
                                .fontWeight(.bold)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(isSubmitting || room.isEmpty || description.isEmpty)
                }
            }
            .navigationTitle("Buat Laporan")
            .confirmationDialog("Pilih Sumber Foto", isPresented: $showPhotoSheet) {
                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                    Button("Buka Kamera") {
                        pickerSourceType = .camera
                        showImagePicker = true
                    }
                }
                Button("Pilih dari Galeri") {
                    pickerSourceType = .photoLibrary
                    showImagePicker = true
                }
                Button("Batal", role: .cancel) {}
            }
            .sheet(isPresented: $showImagePicker) {
                NativeImagePicker(sourceType: pickerSourceType, selectedImage: $selectedImage)
            }
            .alert("Info", isPresented: Binding(get: { statusAlert != nil }, set: { if !$0 { statusAlert = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(statusAlert ?? "")
            }
        }
    }

    private func submitReport() async {
        isSubmitting = true
        do {
            _ = try await APIService.shared.createReport(
                image: selectedImage,
                building: building,
                room: room,
                category: category,
                urgency: urgency,
                description: description
            )
            room = ""
            description = ""
            selectedImage = nil
            statusAlert = "Laporan berhasil dikirim!"
            await appState.loadDashboardData()
        } catch {
            statusAlert = error.localizedDescription
        }
        isSubmitting = false
    }
}

struct ProfileView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            List {
                if let user = appState.currentUser {
                    Section("Informasi Akun") {
                        LabeledContent("Nama", value: user.name)
                        LabeledContent("NIM / NIP", value: user.nim)
                        LabeledContent("Email", value: user.email)
                        LabeledContent("Prodi / Unit", value: user.prodi)
                        LabeledContent("Role", value: user.role)
                    }
                }
                Section {
                    Button("Keluar", role: .destructive) {
                        appState.logout()
                    }
                }
            }
            .navigationTitle("Profil")
        }
    }
}

struct NativeImagePicker: UIViewControllerRepresentable {
    let sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: NativeImagePicker
        init(_ parent: NativeImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
