import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AcademyViewModel?
    @State private var hasSeededData = false
    @AppStorage("userRole") private var userRole = AppConstants.defaultRole.rawValue
    @AppStorage("isOnboardingComplete") private var isOnboardingComplete = false
    
    private var isInstructor: Bool {
        userRole == UserRole.instructor.rawValue
    }

    var body: some View {
        ZStack {
            TabView {
                Group {
                    if isInstructor {
                        InstructorDashboardView()
                    } else {
                        HomeView(viewModel: viewModel)
                    }
                }
                .tabItem {
                    Label(isInstructor ? "Mi Aula" : "Descubrir", systemImage: isInstructor ? "rectangle.stack.badge.person.crop.fill" : "sparkle.magnifyingglass")
                }
                
                if isInstructor {
                    InstructorEarningsView()
                        .tabItem {
                            Label("Ganancias", systemImage: "dollarsign.circle.fill")
                        }
                } else {
                    CommunityView()
                        .tabItem {
                            Label("Comunidad", systemImage: "person.2.fill")
                        }
                }
                
                if isInstructor {
                    // El panel de instructor ya está en la primera pestaña ahora
                    // Podríamos poner algo más aquí o simplemente dejarlo más limpio
                    MyLearningView(viewModel: viewModel)
                        .tabItem {
                            Label("Mis Cursos", systemImage: "play.rectangle.on.rectangle")
                        }
                } else {
                    MyLearningView(viewModel: viewModel)
                        .tabItem {
                            Label("Mis Cursos", systemImage: "play.rectangle.on.rectangle")
                        }
                }
                
                ProfileView()
                    .tabItem {
                        Label("Perfil", systemImage: "person.crop.circle")
                    }
            }
            .tint(.pink)
            
            if !isOnboardingComplete && !isInstructor {
                OnboardingView(isOnboardingComplete: $isOnboardingComplete)
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = AcademyViewModel(modelContext: modelContext)
            }
            if !hasSeededData {
                viewModel?.seedManicureDataIfNeeded()
                hasSeededData = true
            }
        }
    }
}
