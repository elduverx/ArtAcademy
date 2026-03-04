import SwiftUI
import SwiftData
import PhotosUI

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AuthManager.self) private var authManager
    @Query private var allCourses: [Course]
    
    // User State persistido
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @AppStorage("userEmail") private var userEmail = AppConstants.defaultUserEmail
    @AppStorage("userProfileImageData") private var userProfileImageData: Data?
    @AppStorage("userRole") private var userRole = AppConstants.defaultRole.rawValue
    
    @State private var showingEditProfile = false
    
    // Logic for Stats
    var enrolledCourses: [Course] { allCourses.filter { $0.isEnrolled } }
    var favoriteCourses: [Course] { allCourses.filter { $0.isFavorite } }
    
    var completedCourses: [Course] {
        allCourses.filter { course in
            guard let lessons = course.lessons, !lessons.isEmpty else { return false }
            return lessons.allSatisfy { $0.isCompleted }
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // Header section
                headerSection
                
                // Stats
                statsSection
                
                // Achievements
                Section("Tus Logros") {
                    NavigationLink(destination: CertificatesListView()) {
                        Label("Mis Certificados (\(completedCourses.count))", systemImage: "graduationcap.fill")
                    }
                    .contentShape(Rectangle())
                    
                    NavigationLink(destination: FavoritesListView(courses: favoriteCourses)) {
                        Label("Mis Favoritos (\(favoriteCourses.count))", systemImage: "heart.fill")
                            .foregroundStyle(.pink)
                    }
                    .contentShape(Rectangle())
                }
                
                // Academy settings
                Section("Configuración de Cuenta") {
                    HStack {
                        Label("Rol", systemImage: "person.crop.square")
                        Spacer()
                        Text(userRole == UserRole.instructor.rawValue ? "Profe" : "Estudiante")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background((userRole == UserRole.instructor.rawValue ? Color.pink : Color.blue).opacity(0.15))
                            .foregroundStyle(userRole == UserRole.instructor.rawValue ? .pink : .blue)
                            .clipShape(Capsule())
                    }
                    
                    NavigationLink(destination: Text("Suscripción activa")) {
                        HStack {
                            Label("Suscripción PRO", systemImage: "star.fill")
                            Spacer()
                            Text("Activa").font(.caption).foregroundStyle(.secondary)
                        }
                        .foregroundStyle(.pink)
                    }
                    .contentShape(Rectangle())
                    Toggle(isOn: .constant(true)) {
                        Label("Notificaciones", systemImage: "bell")
                    }
                }
                
                Section {
                    Button(role: .destructive) {
                        userName = AppConstants.defaultUserName
                        userEmail = AppConstants.defaultUserEmail
                        userProfileImageData = nil
                        userRole = AppConstants.defaultRole.rawValue
                        authManager.logout()
                    } label: {
                        Label("Cerrar Sesión", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Mi Perfil")
            .sheet(isPresented: $showingEditProfile) {
                EditProfileView(name: $userName, email: $userEmail, profileImageData: $userProfileImageData)
            }
        }
    }
    
    private var headerSection: some View {
        Section {
            HStack(spacing: 16) {
                // Lógica de Foto de Perfil (Real o Placeholder)
                if let data = userProfileImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 70, height: 70)
                        .clipShape(Circle())
                } else {
                    AppRemoteImage(urlString: "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200", contentMode: .fill)
                    .frame(width: 70, height: 70)
                    .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(userName).font(.headline)
                    Text(userEmail).font(.subheadline).foregroundStyle(.secondary)
                    Button("Editar Perfil") { showingEditProfile = true }
                        .font(.caption.bold()).foregroundStyle(.pink)
                        .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    private var statsSection: some View {
        Section("Progreso General") {
            HStack {
                statItem(value: "\(enrolledCourses.count)", label: "Cursos")
                Spacer()
                statItem(value: "\(completedCourses.count)", label: "Completos")
                Spacer()
                statItem(value: "\(completedCourses.count * 100)", label: "Puntos")
            }
            .padding(.vertical, 8)
        }
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack {
            Text(value).font(.title3.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
}

// MARK: - Subviews for Profile

struct EditProfileView: View {
    @Binding var name: String
    @Binding var email: String
    @Binding var profileImageData: Data?
    
    @Environment(\.dismiss) var dismiss
    @State private var selectedItem: PhotosPickerItem?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Foto de Perfil") {
                    HStack {
                        Spacer()
                        VStack {
                            if let data = profileImageData, let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                            } else {
                                Circle()
                                    .fill(Color.gray.opacity(0.1))
                                    .frame(width: 100, height: 100)
                                    .overlay(Image(systemName: "person.fill").font(.largeTitle).foregroundStyle(.gray))
                            }
                            
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                Text("Cambiar foto")
                                    .font(.caption.bold())
                                    .foregroundStyle(.pink)
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical)
                }
                
                Section("Información Personal") {
                    TextField("Nombre completo", text: $name)
                    TextField("Correo electrónico", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
            }
            .navigationTitle("Editar Perfil")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Listo") { dismiss() }
                }
            }
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        profileImageData = data
                    }
                }
            }
        }
    }
}

// MARK: - Favorites and Certificates Lists (Mantenemos igual)

struct CertificatesListView: View {
    @Query private var certificates: [Certificate]
    @State private var selectedCert: Certificate?
    
    var body: some View {
        List {
            if certificates.isEmpty {
                ContentUnavailableView("Sin Certificados", systemImage: "graduationcap.fill", description: Text("Completa un curso para obtener tu certificado."))
            } else {
                ForEach(certificates) { cert in
                    Button {
                        selectedCert = cert
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                            VStack(alignment: .leading) {
                                Text(cert.courseTitle).font(.headline).foregroundStyle(.primary)
                                Text("Ver diploma oficial").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                }
            }
        }
        .navigationTitle("Mis Certificados")
        .sheet(item: $selectedCert) { cert in
            CertificateView(certificate: cert)
        }
    }
}

struct FavoritesListView: View {
    let courses: [Course]
    var body: some View {
        List {
            if courses.isEmpty {
                ContentUnavailableView("Sin Favoritos", systemImage: "heart", description: Text("Guarda los cursos que más te gusten para verlos aquí."))
            } else {
                ForEach(courses) { course in
                    NavigationLink(destination: CourseDetailView(course: course)) {
                        HStack {
                            AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                            .frame(width: 60, height: 60).cornerRadius(8)
                            
                            VStack(alignment: .leading) {
                                Text(course.title).font(.subheadline.bold())
                                Text(course.instructor).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                }
            }
        }
        .navigationTitle("Mis Favoritos")
    }
}
