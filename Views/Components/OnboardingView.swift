import SwiftUI

struct OnboardingStep: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentStep = 0
    
    let steps = [
        OnboardingStep(
            title: "Aprende de las Mejores",
            description: "Cursos profesionales de manicura, nail art y estética creados por maestras certificadas.",
            icon: "sparkles",
            color: .pink
        ),
        OnboardingStep(
            title: "Comunidad Vibrante",
            description: "Comparte tus prácticas en nuestro feed estilo TikTok y recibe feedback de tus compañeras.",
            icon: "person.2.fill",
            color: .purple
        ),
        OnboardingStep(
            title: "Rutas de Éxito",
            description: "Sigue rutas de aprendizaje diseñadas para llevarte de principiante a experta master.",
            icon: "map.fill",
            color: .blue
        ),
        OnboardingStep(
            title: "Certifícate",
            description: "Aprueba tus exámenes y obtén diplomas oficiales que validan tu talento profesional.",
            icon: "checkmark.seal.fill",
            color: .orange
        )
    ]
    
    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Button("Saltar") {
                        isOnboardingComplete = true
                    }
                    .foregroundStyle(.secondary)
                    .padding()
                }
                
                TabView(selection: $currentStep) {
                    ForEach(0..<steps.count, id: \.self) { index in
                        VStack(spacing: 40) {
                            // Mock de la Interfaz
                            onboardingMock(for: index)
                                .frame(height: 350)
                                .padding()
                            
                            VStack(spacing: 16) {
                                Text(steps[index].title)
                                    .font(.system(size: 28, weight: .bold, design: .rounded))
                                    .multilineTextAlignment(.center)
                                
                                Text(steps[index].description)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 32)
                            }
                            
                            Spacer()
                        }
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Indicadores y Botones
                VStack(spacing: 20) {
                    HStack(spacing: 8) {
                        ForEach(0..<steps.count, id: \.self) { index in
                            Capsule()
                                .fill(currentStep == index ? Color.pink : Color.gray.opacity(0.3))
                                .frame(width: currentStep == index ? 24 : 8, height: 8)
                                .animation(.spring(), value: currentStep)
                        }
                    }
                    
                    Button {
                        if currentStep < steps.count - 1 {
                            withAnimation { currentStep += 1 }
                        } else {
                            isOnboardingComplete = true
                        }
                    } label: {
                        Text(currentStep == steps.count - 1 ? "Empezar ahora" : "Siguiente")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.pink)
                            .cornerRadius(16)
                            .padding(.horizontal, 32)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
    
    @ViewBuilder
    private func onboardingMock(for index: Int) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(steps[index].color.opacity(0.1))
                .shadow(color: .black.opacity(0.05), radius: 10)
            
            switch index {
            case 0: // Cursos
                VStack(spacing: 12) {
                    RoundedRectangle(cornerRadius: 12).fill(.gray.opacity(0.2)).frame(height: 120)
                    ForEach(0..<2) { _ in
                        HStack {
                            RoundedRectangle(cornerRadius: 8).fill(.gray.opacity(0.2)).frame(width: 40, height: 40)
                            VStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4).fill(.gray.opacity(0.2)).frame(width: 150, height: 10)
                                RoundedRectangle(cornerRadius: 4).fill(.gray.opacity(0.1)).frame(width: 100, height: 8)
                            }
                            Spacer()
                        }
                    }
                }.padding()
            case 1: // Comunidad (TikTok)
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 12).fill(.black.opacity(0.8))
                    VStack(alignment: .trailing, spacing: 15) {
                        Circle().fill(.white).frame(width: 30, height: 30)
                        Image(systemName: "heart.fill").foregroundStyle(.pink)
                        Image(systemName: "bubble.right.fill").foregroundStyle(.white)
                    }.padding().frame(maxWidth: .infinity, alignment: .trailing)
                    VStack(alignment: .leading, spacing: 8) {
                        RoundedRectangle(cornerRadius: 4).fill(.white.opacity(0.5)).frame(width: 80, height: 8)
                        RoundedRectangle(cornerRadius: 4).fill(.white.opacity(0.3)).frame(width: 120, height: 8)
                    }.padding()
                }
            case 2: // Rutas
                VStack(spacing: 20) {
                    ForEach(0..<3) { i in
                        HStack {
                            Circle().stroke(Color.blue, lineWidth: 2).frame(width: 20, height: 20)
                                .overlay(Circle().fill(i == 0 ? .blue : .clear).frame(width: 10, height: 10))
                            RoundedRectangle(cornerRadius: 8).fill(.blue.opacity(0.1)).frame(height: 40)
                        }
                    }
                }.padding()
            case 3: // Certificados
                VStack {
                    ZStack {
                        Circle().fill(.orange.opacity(0.2)).frame(width: 100, height: 100)
                        Image(systemName: "laurel.leading").font(.system(size: 60)).foregroundStyle(.orange)
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 40)).foregroundStyle(.orange)
                    }
                    Text("DIPLOMA").font(.caption.bold()).kerning(4)
                }
            default: EmptyView()
            }
            
            Image(systemName: steps[index].icon)
                .font(.system(size: 40))
                .foregroundStyle(steps[index].color)
                .offset(y: -140)
        }
    }
}
