import SwiftUI

struct CertificateView: View {
    let certificate: Certificate
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).ignoresSafeArea()
                
                VStack(spacing: 30) {
                    diplomaCard
                    
                    downloadButton
                }
                .padding(20)
            }
            .navigationTitle("Tu Logro")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
    }
    
    // MARK: - Subviews
    
    private var diplomaCard: some View {
        VStack(spacing: 20) {
            headerIcon
            
            titlesSection
            
            studentNameSection
            
            courseInfoSection
            
            Divider().padding(.horizontal, 40)
            
            verificationFooter
            
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 40))
                .foregroundStyle(Color.gold)
                .padding(.top, 10)
        }
        .padding(40)
        .background(Color.white)
        .overlay(borderDecoration)
        .shadow(radius: 20)
    }
    
    private var headerIcon: some View {
        Image(systemName: "graduationcap.fill")
            .font(.system(size: 60))
            .foregroundStyle(.pink)
    }
    
    private var titlesSection: some View {
        Text("CERTIFICADO DE EXCELENCIA")
            .font(.system(size: 14, weight: .black))
            .tracking(4)
            .foregroundStyle(.secondary)
    }
    
    private var studentNameSection: some View {
        VStack(spacing: 8) {
            Text("Otorgado a:")
                .font(.italic(.body)())
            
            Text(certificate.studentName.uppercased())
                .font(.system(size: 32, weight: .bold, design: .serif))
                .multilineTextAlignment(.center)
        }
    }
    
    private var courseInfoSection: some View {
        VStack(spacing: 8) {
            Text("Por haber completado satisfactoriamente el curso de:")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Text(certificate.courseTitle)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.pink)
        }
    }
    
    private var verificationFooter: some View {
        HStack(spacing: 50) {
            VStack {
                Text(certificate.issueDate.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption.bold())
                Text("Fecha de emisión").font(.system(size: 8)).foregroundStyle(.secondary)
            }
            
            VStack {
                Text(certificate.verificationCode)
                    .font(.caption.bold())
                Text("Código de Verificación").font(.system(size: 8)).foregroundStyle(.secondary)
            }
        }
    }
    
    private var borderDecoration: some View {
        RoundedRectangle(cornerRadius: 4)
            .stroke(Color.pink.opacity(0.3), lineWidth: 10)
            .padding(10)
    }
    
    private var downloadButton: some View {
        Button {
            // Compartir PDF logic
        } label: {
            Label("Descargar Diploma (PDF)", systemImage: "arrow.down.doc.fill")
                .font(.headline)
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.pink)
                .cornerRadius(12)
        }
        .padding(.top, 20)
    }
}

extension Color {
    static let gold = Color(red: 0.83, green: 0.68, blue: 0.21)
}
