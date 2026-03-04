import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var authManager
    @AppStorage("userRole") private var userRole = AppConstants.defaultRole.rawValue
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @AppStorage("userEmail") private var userEmail = AppConstants.defaultUserEmail
    
    var body: some View {
        ZStack {
            // Fondo con imagen Mock profesional de Arte/Manicura
            AsyncImage(url: URL(string: "https://images.unsplash.com/photo-1632345031435-8727f6897d53?q=80&w=1000")) { image in
                image.resizable().aspectRatio(contentMode: .fill)
            } placeholder: { Color.black }
            .ignoresSafeArea()
            
            Color.black.opacity(0.4).ignoresSafeArea() // Filtro oscuro
            
            VStack(spacing: 30) {
                Spacer()
                
                VStack(spacing: 12) {
                    Text("ART ACADEMY")
                        .font(.system(size: 40, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                    Text("Transforma tu pasión en tu carrera profesional")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                .padding()
                
                Spacer()
                
                VStack(spacing: 12) {
                    Button {
                        login(as: .student)
                    } label: {
                        HStack {
                            Image(systemName: "person.fill")
                            Text("Iniciar como Estudiante")
                                .font(.headline)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(16)
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.3), lineWidth: 1))
                    }
                    
                    Button {
                        login(as: .instructor)
                    } label: {
                        HStack {
                            Image(systemName: "briefcase.fill")
                            Text("Iniciar como Profe")
                                .font(.headline)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pink.opacity(0.75))
                        .cornerRadius(16)
                    }
                }
                .padding(.horizontal, 40)
                
                Text("Seguridad de nivel bancario para tus cursos")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding(.bottom, 30)
            }
        }
    }
    
    private func login(as role: UserRole) {
        userRole = role.rawValue
        let defaults = AppConstants.defaults(for: role)
        userName = defaults.name
        userEmail = defaults.email
        authManager.authenticate()
    }
}
