import SwiftUI
import SwiftData

struct InstructorDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var allCourses: [Course]
    @AppStorage("userName") private var userName = AppConstants.defaultInstructorName
    @State private var showingNewCourseSheet = false
    
    var myCourses: [Course] {
        allCourses.filter { $0.instructor == userName }
    }
    
    var totalRevenue: Double {
        myCourses.reduce(0) { $0 + (($1.price ?? 0) * Double($1.sales ?? 0)) }
    }
    
    var totalStudents: Int {
        myCourses.reduce(0) { $0 + ($1.sales ?? 0) }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    financialHeader
                    
                    Button {
                        showingNewCourseSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.rectangle.on.folder.fill")
                            Text("Subir Nuevo Curso")
                        }
                        .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(Color.pink).cornerRadius(12).shadow(color: .pink.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                    
                    VStack(alignment: .leading) {
                        Text("Mis Cursos Publicados").font(.title2.bold()).padding(.horizontal)
                        
                        if myCourses.isEmpty {
                            ContentUnavailableView("No tienes cursos", systemImage: "tray.fill", description: Text("Sube tu primer curso para empezar a generar ingresos."))
                        } else {
                            ForEach(myCourses) { course in
                                InstructorCourseCard(course: course)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Mi Aula")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .sheet(isPresented: $showingNewCourseSheet) {
                UploadCourseView()
            }
        }
    }
    
    private var financialHeader: some View {
        VStack(spacing: 16) {
            Text("Ingresos Totales").font(.subheadline).foregroundStyle(.secondary)
            Text(String(format: "$%.2f", totalRevenue)).font(.system(size: 48, weight: .bold, design: .rounded))
            HStack(spacing: 40) {
                VStack { Text("\(totalStudents)").font(.title2.bold()); Text("Alumnas").font(.caption).foregroundStyle(.secondary) }
                Divider().frame(height: 40)
                VStack { Text("\(myCourses.count)").font(.title2.bold()); Text("Cursos").font(.caption).foregroundStyle(.secondary) }
            }
            .padding(.top, 8)
        }
        .padding(24).frame(maxWidth: .infinity).background(Color(.systemBackground)).cornerRadius(20).shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5).padding(.horizontal)
    }
}

struct InstructorCourseCard: View {
    let course: Course
    @Environment(\.modelContext) private var modelContext
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill)
                    } else {
                        AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                    }
                }
                .frame(width: 80, height: 80).clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.title).font(.headline).lineLimit(2)
                    Text("Precio: $\(String(format: "%.2f", course.price ?? 0))").font(.subheadline).foregroundStyle(.pink)
                }
                Spacer()
                
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .padding(8)
                        .background(Color.red.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            
            Divider()
            
            HStack {
                Label("\(course.sales ?? 0) Ventas", systemImage: "cart.fill").font(.caption)
                Spacer()
                Text("Ganancia: $\(String(format: "%.2f", (course.price ?? 0) * Double(course.sales ?? 0)))").font(.caption.bold()).foregroundStyle(.green)
            }
            
            NavigationLink(destination: CourseDetailView(course: course)) {
                Text("Ver como Alumna").font(.caption.bold()).frame(maxWidth: .infinity).padding(.vertical, 10).background(Color.gray.opacity(0.1)).foregroundStyle(.primary).cornerRadius(8)
            }
            
            NavigationLink(destination: StudentManagementView(course: course)) {
                Text("Gestionar Alumnas y Diplomas").font(.caption.bold()).frame(maxWidth: .infinity).padding(.vertical, 10).background(Color.pink.opacity(0.1)).foregroundStyle(.pink).cornerRadius(8)
            }
            
            NavigationLink(destination: ExamManagementView(course: course)) {
                Text("Gestionar Exámenes")
                    .font(.caption.bold())
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.1))
                    .foregroundStyle(.blue)
                    .cornerRadius(8)
            }
        }
        .padding().background(Color(.systemBackground)).cornerRadius(16).padding(.horizontal)
        .alert("¿Eliminar curso?", isPresented: $showingDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar y pagar 20€", role: .destructive) {
                deleteCourse()
            }
        } message: {
            Text("Si eliminas este curso ya publicado, se te cobrará una tasa de gestión de 20€ por los gastos administrativos y de soporte a las alumnas inscritas.")
        }
    }
    
    private func deleteCourse() {
        modelContext.delete(course)
        try? modelContext.save()
    }
}

struct StudentManagementView: View {
    let course: Course
    @Environment(\.modelContext) private var modelContext
    @Query private var transactions: [Transaction]
    @Query private var certificates: [Certificate]
    
    // Filtramos las transacciones que corresponden a este curso
    var courseTransactions: [Transaction] {
        transactions.filter { $0.courseId == course.id }
    }
    
    var body: some View {
        List {
            Section(header: Text("Alumnas que compraron este curso")) {
                if courseTransactions.isEmpty {
                    Text("Aún no hay ventas para este curso.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(courseTransactions) { transaction in
                        studentRow(name: transaction.studentName)
                    }
                }
            }
        }
        .navigationTitle("Gestión de Alumnas")
    }
    
    private func studentRow(name: String) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(name).font(.headline)
                Text("Pago verificado").font(.caption2).foregroundStyle(.green)
            }
            
            Spacer()
            
            let hasCertificate = certificates.contains(where: { $0.courseTitle == course.title && $0.studentName == name })
            
            if hasCertificate {
                Label("Certificado Emitido", systemImage: "checkmark.seal.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.pink)
            } else {
                Button {
                    issueCertificate(to: name)
                } label: {
                    Text("Emitir Diploma")
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.pink)
                        .foregroundStyle(.white)
                        .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func issueCertificate(to studentName: String) {
        let newCert = Certificate(courseTitle: course.title, studentName: studentName)
        modelContext.insert(newCert)
        try? modelContext.save()
    }
}

struct ExamManagementView: View {
    let course: Course
    @Environment(\.modelContext) private var modelContext
    @Query private var attempts: [ExamAttempt]
    @State private var showingCreateExam = false
    
    private var courseExams: [Exam] {
        (course.exams ?? []).sorted { $0.title < $1.title }
    }
    
    private var courseAttempts: [ExamAttempt] {
        attempts.filter { $0.courseTitle == course.title }.sorted { $0.submittedAt > $1.submittedAt }
    }
    
    var body: some View {
        List {
            Section {
                Button {
                    showingCreateExam = true
                } label: {
                    Label("Crear examen", systemImage: "plus.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            
            Section("Exámenes del Curso") {
                if courseExams.isEmpty {
                    Text("No hay exámenes todavía.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(courseExams) { exam in
                        NavigationLink(destination: EditExamView(exam: exam)) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(exam.title).font(.headline)
                                Text("\((exam.questions ?? []).count) preguntas · Nota mínima \(exam.passingScore)%")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteExam)
                }
            }
            
            Section("Resultados de Alumnas") {
                if courseAttempts.isEmpty {
                    Text("Aún no hay intentos.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(courseAttempts) { attempt in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(attempt.studentName).font(.subheadline.bold())
                                Text(attempt.examTitle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(attempt.score)%")
                                .font(.caption.bold())
                                .foregroundStyle(attempt.passed ? .green : .red)
                        }
                    }
                }
            }
        }
        .navigationTitle("Exámenes")
        .sheet(isPresented: $showingCreateExam) {
            CreateExamView(course: course)
        }
    }
    
    private func deleteExam(at offsets: IndexSet) {
        let examsToDelete = offsets.map { courseExams[$0] }
        for exam in examsToDelete {
            modelContext.delete(exam)
        }
        try? modelContext.save()
    }
}

struct CreateExamView: View {
    let course: Course
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var title = ""
    @State private var passingScore = 70
    @State private var timeLimit = 20
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Datos del Examen") {
                    TextField("Título", text: $title)
                    Stepper("Nota mínima: \(passingScore)%", value: $passingScore, in: 50...100, step: 5)
                    Stepper("Tiempo: \(timeLimit) min", value: $timeLimit, in: 5...120, step: 5)
                }
                
                Section {
                    Button("Guardar Examen") {
                        let exam = Exam(title: title, passingScore: passingScore, timeLimitMinutes: timeLimit, isPublished: false)
                        exam.course = course
                        modelContext.insert(exam)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("Nuevo Examen")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}

struct EditExamView: View {
    @Bindable var exam: Exam
    @Environment(\.modelContext) private var modelContext
    @Query private var attempts: [ExamAttempt]
    @Query private var accesses: [ExamAccess]
    @State private var showingAddQuestion = false
    
    private var questions: [ExamQuestion] {
        (exam.questions ?? []).sorted { $0.id.uuidString < $1.id.uuidString }
    }
    
    private var examAttempts: [ExamAttempt] {
        attempts.filter { $0.examId == exam.id }
    }
    
    private var studentsInExam: [String] {
        Array(Set(examAttempts.map(\.studentName))).sorted()
    }
    
    var body: some View {
        List {
            Section("Configuración") {
                TextField("Título", text: $exam.title)
                Stepper("Nota mínima: \(exam.passingScore)%", value: $exam.passingScore, in: 50...100, step: 5)
                Stepper("Tiempo: \(exam.timeLimitMinutes) min", value: $exam.timeLimitMinutes, in: 5...120, step: 5)
                Toggle("Publicado", isOn: $exam.isPublished)
            }
            
            Section {
                Button {
                    showingAddQuestion = true
                } label: {
                    Label("Añadir pregunta", systemImage: "plus.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            
            Section("Preguntas") {
                if questions.isEmpty {
                    Text("Sin preguntas")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(questions) { question in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(question.prompt).font(.subheadline.bold())
                            Text("Correcta: \(question.options[question.correctOptionIndex])")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: deleteQuestion)
                }
            }
            
            Section("Habilitar Nuevos Intentos") {
                let blocked = studentsInExam.filter { isBlocked(studentName: $0) }
                if blocked.isEmpty {
                    Text("No hay alumnas bloqueadas.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(blocked, id: \.self) { student in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(student).font(.subheadline.bold())
                                Text("Intentos usados: \(attemptsUsed(studentName: student))/\(attemptsAllowed(studentName: student))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Habilitar +1") {
                                grantExtraAttempt(studentName: student)
                            }
                            .font(.caption.bold())
                            .buttonStyle(.borderedProminent)
                            .tint(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle("Editar Examen")
        .onDisappear {
            try? modelContext.save()
        }
        .sheet(isPresented: $showingAddQuestion) {
            AddQuestionView(exam: exam)
        }
    }
    
    private func deleteQuestion(at offsets: IndexSet) {
        let questionsToDelete = offsets.map { questions[$0] }
        for question in questionsToDelete {
            modelContext.delete(question)
        }
        try? modelContext.save()
    }
    
    private func attemptsUsed(studentName: String) -> Int {
        examAttempts.filter { $0.studentName == studentName }.count
    }
    
    private func attemptsAllowed(studentName: String) -> Int {
        let extra = accesses.first(where: { $0.examId == exam.id && $0.studentName == studentName })?.extraAttemptsGranted ?? 0
        return 2 + extra
    }
    
    private func hasPassed(studentName: String) -> Bool {
        examAttempts.contains(where: { $0.studentName == studentName && $0.passed })
    }
    
    private func isBlocked(studentName: String) -> Bool {
        !hasPassed(studentName: studentName) && attemptsUsed(studentName: studentName) >= attemptsAllowed(studentName: studentName)
    }
    
    private func grantExtraAttempt(studentName: String) {
        if let access = accesses.first(where: { $0.examId == exam.id && $0.studentName == studentName }) {
            access.extraAttemptsGranted += 1
        } else {
            let access = ExamAccess(examId: exam.id, studentName: studentName, extraAttemptsGranted: 1)
            modelContext.insert(access)
        }
        try? modelContext.save()
    }
}

struct AddQuestionView: View {
    let exam: Exam
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var prompt = ""
    @State private var optionA = ""
    @State private var optionB = ""
    @State private var optionC = ""
    @State private var optionD = ""
    @State private var correctOptionIndex = 0
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Pregunta") {
                    TextField("Escribe la pregunta", text: $prompt, axis: .vertical)
                        .lineLimit(2...4)
                }
                
                Section("Opciones") {
                    TextField("Opción A", text: $optionA)
                    TextField("Opción B", text: $optionB)
                    TextField("Opción C", text: $optionC)
                    TextField("Opción D", text: $optionD)
                }
                
                Section("Respuesta correcta") {
                    Picker("Correcta", selection: $correctOptionIndex) {
                        Text("A").tag(0)
                        Text("B").tag(1)
                        Text("C").tag(2)
                        Text("D").tag(3)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section {
                    Button("Guardar pregunta") {
                        let question = ExamQuestion(
                            prompt: prompt,
                            optionA: optionA,
                            optionB: optionB,
                            optionC: optionC,
                            optionD: optionD,
                            correctOptionIndex: correctOptionIndex
                        )
                        question.exam = exam
                        modelContext.insert(question)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
            .navigationTitle("Nueva Pregunta")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
    
    private var isValid: Bool {
        !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !optionA.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !optionB.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !optionC.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !optionD.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
