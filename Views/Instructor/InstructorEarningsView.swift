import SwiftUI
import SwiftData

struct InstructorEarningsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @AppStorage("userName") private var userName = AppConstants.defaultInstructorName
    
    private var myTransactions: [Transaction] {
        transactions.filter { $0.instructorName == userName }
    }
    
    private var totalEarnings: Double {
        myTransactions.reduce(0) { $0 + $1.instructorEarnings }
    }
    
    private var pendingPayout: Double {
        totalEarnings * 0.15 // Simulación de saldo retenido o pendiente
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    earningsHeader
                    
                    quickStats
                    
                    payoutSection
                    
                    recentTransactionsSection
                }
                .padding()
            }
            .navigationTitle("Mis Ganancias")
            .background(Color(.systemGroupedBackground))
        }
    }
    
    private var earningsHeader: some View {
        VStack(spacing: 8) {
            Text("Saldo Total Ganado")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("$\(String(format: "%.2f", totalEarnings))")
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            HStack(spacing: 4) {
                Image(systemName: "arrow.up.right.circle.fill")
                Text("+12% este mes")
            }
            .font(.caption.bold())
            .foregroundStyle(.green)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.green.opacity(0.1))
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.03), radius: 10, x: 0, y: 5)
    }
    
    private var quickStats: some View {
        HStack(spacing: 15) {
            statBox(title: "Ventas", value: "\(myTransactions.count)", icon: "cart.fill", color: .blue)
            statBox(title: "Retenciones", value: "20%", icon: "percent", color: .orange)
        }
    }
    
    private func statBox(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Spacer()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(value).font(.title3.bold())
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }
    
    private var payoutSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Próximo Cobro")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Monto Pendiente")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("$\(String(format: "%.2f", pendingPayout))")
                        .font(.title2.bold())
                }
                Spacer()
                Button {
                    // Acción de cobrar
                } label: {
                    Text("Solicitar Pago")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.pink)
                        .cornerRadius(10)
                }
            }
            .padding()
            .background(Color.pink.opacity(0.05))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.pink.opacity(0.1), lineWidth: 1)
            )
        }
    }
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Actividad Reciente")
                .font(.headline)
            
            if myTransactions.isEmpty {
                ContentUnavailableView("Sin ventas aún", systemImage: "creditcard", description: Text("Tus ventas aparecerán aquí una vez que las alumnas se inscriban."))
                    .padding()
            } else {
                VStack(spacing: 0) {
                    ForEach(myTransactions) { transaction in
                        transactionRow(transaction)
                        if transaction.id != myTransactions.last?.id {
                            Divider().padding(.leading, 50)
                        }
                    }
                }
                .background(Color(.systemBackground))
                .cornerRadius(16)
            }
        }
    }
    
    private func transactionRow(_ transaction: Transaction) -> some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: "person.badge.plus")
                    .font(.system(size: 14))
                    .foregroundStyle(.green)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.studentName)
                    .font(.subheadline.bold())
                Text(transaction.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("+$\(String(format: "%.2f", transaction.instructorEarnings))")
                    .font(.subheadline.bold())
                    .foregroundStyle(.green)
                Text("Neto")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}
