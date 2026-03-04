import SwiftUI
import SwiftData

struct CourseDetailView: View {
    let course: Course
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AcademyViewModel?
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @AppStorage("userRole") private var userRole = AppConstants.defaultRole.rawValue
    
    @State private var selectedTab = 0 // 0: Info, 1: Clases, 2: Exámenes
    
    var isMyOwnCourse: Bool {
        course.instructor == userName && userRole == UserRole.instructor.rawValue
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // 1. Imagen de Cabecera con Badge de Nivel
                headerImageSection
                
                VStack(alignment: .leading, spacing: 20) {
                    // 2. Título e Instructor
                    VStack(alignment: .leading, spacing: 8) {
                        Text(course.title)
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                        
                        HStack {
                            Label(course.instructor, systemImage: "person.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill").foregroundStyle(.yellow)
                                Text(String(format: "%.1f", course.rating)).font(.subheadline.bold())
                            }
                        }
                    }
                    .padding(.top, 10)
                    
                    // 3. Selector de Pestañas (Elegante)
                    let publishedExams = (course.exams ?? []).filter { isMyOwnCourse ? true : $0.isPublished }
                    
                    HStack(spacing: 30) {
                        tabButton(title: "Descripción", index: 0)
                        tabButton(title: "Contenido", index: 1)
                        if !publishedExams.isEmpty || isMyOwnCourse {
                            tabButton(title: "Exámenes", index: 2)
                        }
                    }
                    .padding(.vertical, 10)
                    
                    // 4. Contenido Dinámico según Pestaña
                    Group {
                        if selectedTab == 0 {
                            overviewSection
                        } else if selectedTab == 1 {
                            curriculumSection
                        } else if selectedTab == 2 && (!publishedExams.isEmpty || isMyOwnCourse) {
                            examsSection
                        } else {
                            overviewSection // Fallback por si la pestaña desaparece
                        }
                    }
                }
                .padding(20)
            }
        }
        .safeAreaInset(edge: .bottom) {
            purchaseFooter
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel == nil { viewModel = AcademyViewModel(modelContext: modelContext) }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { course.isFavorite.toggle() } label: {
                    Image(systemName: course.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(.pink)
                }
            }
        }
    }
    
    // MARK: - Componentes de UI
    
    private var headerImageSection: some View {
        ZStack(alignment: .bottomLeading) {
            let gallery = (course.galleryImages ?? []).sorted { $0.orderIndex < $1.orderIndex }
            if !gallery.isEmpty {
                TabView {
                    ForEach(gallery) { image in
                        if let uiImage = UIImage(data: image.imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 250)
                                .clipped()
                        } else {
                            Color.gray.opacity(0.1)
                                .frame(height: 250)
                        }
                    }
                }
                .frame(height: 250)
                .tabViewStyle(.page(indexDisplayMode: .automatic))
            } else if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill).frame(height: 250).clipped()
            } else {
                AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                .frame(height: 250).clipped()
            }
            
            // Filtro oscuro si está bloqueado
            if !course.isEnrolled && !isMyOwnCourse {
                Color.black.opacity(0.3)
                VStack {
                    Image(systemName: "lock.fill").font(.system(size: 40)).foregroundStyle(.white.opacity(0.8))
                    Text("Contenido Protegido").font(.caption.bold()).foregroundStyle(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Badge de Nivel
            Text(course.level.uppercased())
                .font(.system(size: 10, weight: .black))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial)
                .cornerRadius(5)
                .padding(16)
        }
    }
    
    private func tabButton(title: String, index: Int) -> some View {
        Button { withAnimation { selectedTab = index } } label: {
            VStack(spacing: 6) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(selectedTab == index ? .pink : .secondary)
                Circle().fill(selectedTab == index ? Color.pink : Color.clear).frame(width: 4, height: 4)
            }
        }
    }
    
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Acerca de este curso")
                .font(.headline)
            Text(course.descriptionText)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
            
            HStack(spacing: 20) {
                Label("\(course.lessons?.count ?? 0) Clases", systemImage: "play.rectangle.fill")
                Label(course.duration, systemImage: "clock.fill")
            }
            .font(.caption.bold())
            .foregroundStyle(.pink)
            .padding()
            .background(Color.pink.opacity(0.05))
            .cornerRadius(12)
        }
    }
    
    private var curriculumSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Plan de estudios").font(.headline)
            
            if let lessons = course.lessons?.sorted(by: { $0.title < $1.title }) {
                ForEach(lessons) { lesson in
                    if course.isEnrolled || isMyOwnCourse {
                        NavigationLink(destination: VideoLessonView(lesson: lesson)) {
                            lessonRow(lesson)
                        }
                    } else {
                        lessonRow(lesson).opacity(0.6)
                    }
                }
            }
        }
    }
    
    private var examsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Evaluaciones").font(.headline)
            
            let exams = (course.exams ?? [])
                .filter { isMyOwnCourse ? true : $0.isPublished }
                .sorted { $0.title < $1.title }
            
            if exams.isEmpty {
                ContentUnavailableView("Sin exámenes", systemImage: "doc.text.magnifyingglass", description: Text("La instructora aún no ha publicado evaluaciones."))
            } else {
                ForEach(exams) { exam in
                    if course.isEnrolled || isMyOwnCourse {
                        NavigationLink(destination: ExamTakeView(course: course, exam: exam, studentName: userName)) {
                            examRow(exam)
                        }
                    } else {
                        examRow(exam).opacity(0.6)
                    }
                }
            }
        }
    }
    
    private func examRow(_ exam: Exam) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.blue.opacity(0.12)).frame(width: 32, height: 32)
                Image(systemName: "checklist").font(.system(size: 12, weight: .bold)).foregroundStyle(.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(exam.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("\((exam.questions ?? []).count) preguntas · Apruebas con \(exam.passingScore)%")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if !exam.isPublished {
                Text("Borrador")
                    .font(.caption2.bold())
                    .foregroundStyle(.orange)
            }
            if !course.isEnrolled && !isMyOwnCourse {
                Image(systemName: "lock.fill").font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.1), lineWidth: 1))
    }
    
    private func lessonRow(_ lesson: Lesson) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(lesson.isCompleted ? Color.green : Color.pink.opacity(0.1)).frame(width: 32, height: 32)
                Image(systemName: lesson.isCompleted ? "checkmark" : "play.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(lesson.isCompleted ? .white : .pink)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(lesson.title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                Text(lesson.duration).font(.system(size: 12)).foregroundStyle(.secondary)
            }
            Spacer()
            if !course.isEnrolled && !isMyOwnCourse {
                Image(systemName: "lock.fill").font(.caption).foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.gray.opacity(0.1), lineWidth: 1))
    }
    
    private var purchaseFooter: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                if isMyOwnCourse {
                    NavigationLink(destination: StudentManagementView(course: course)) {
                        Text("Gestionar Academia")
                            .font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding().background(Color.pink).cornerRadius(14)
                    }
                } else if course.isEnrolled {
                    Label("Ya tienes este curso", systemImage: "checkmark.seal.fill")
                        .font(.headline).foregroundStyle(.green).frame(maxWidth: .infinity).padding()
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Acceso de por vida").font(.caption).foregroundStyle(.secondary)
                        Text("$\(String(format: "%.2f", course.price ?? 49.99))").font(.title2.bold())
                    }
                    Spacer()
                    Button {
                        viewModel?.purchaseCourse(course, studentName: userName)
                    } label: {
                        Text("Inscribirme ya")
                            .font(.headline).foregroundStyle(.white).padding(.horizontal, 30).padding(.vertical, 14).background(Color.pink).cornerRadius(14)
                    }
                }
            }
            .padding(10)
            .background(.ultraThinMaterial)
        }
    }
}

struct ExamTakeView: View {
    let course: Course
    let exam: Exam
    let studentName: String
    
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: AcademyViewModel?
    @State private var answers: [UUID: Int] = [:]
    @State private var submittedAttempt: ExamAttempt?
    @State private var attemptStatus: AcademyViewModel.ExamAttemptStatus?
    
    private var questions: [ExamQuestion] {
        (exam.questions ?? []).sorted { $0.id.uuidString < $1.id.uuidString }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                
                if questions.isEmpty {
                    ContentUnavailableView("Examen vacío", systemImage: "exclamationmark.triangle", description: Text("Este examen no tiene preguntas configuradas todavía."))
                } else {
                    ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                        questionCard(index: index + 1, question: question)
                    }
                    
                    submitButton
                }
                
                if let attempt = submittedAttempt {
                    resultCard(attempt: attempt)
                }
            }
            .padding(16)
        }
        .navigationTitle("Examen")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel == nil {
                viewModel = AcademyViewModel(modelContext: modelContext)
            }
            refreshAttemptStatus()
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(exam.title)
                .font(.title3.bold())
            Text("\(questions.count) preguntas · Nota mínima: \(exam.passingScore)%")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            if let status = attemptStatus {
                Text("Intentos: \(status.attemptsUsed)/\(status.attemptsAllowed)")
                    .font(.caption.bold())
                    .foregroundStyle(status.canAttempt || status.hasPassed ? Color.secondary : Color.red)
                if !status.canAttempt && !status.hasPassed {
                    Text("Necesitas habilitación de tu profe para un nuevo intento.")
                        .font(.caption2)
                        .foregroundStyle(.red)
                }
            }
        }
    }
    
    private func questionCard(index: Int, question: ExamQuestion) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pregunta \(index)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
            Text(question.prompt)
                .font(.subheadline.bold())
            
            ForEach(Array(question.options.enumerated()), id: \.offset) { optionIndex, option in
                Button {
                    answers[question.id] = optionIndex
                } label: {
                    HStack {
                        Image(systemName: answers[question.id] == optionIndex ? "largecircle.fill.circle" : "circle")
                        Text(option)
                            .multilineTextAlignment(.leading)
                        Spacer()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .padding(10)
                    .background(answers[question.id] == optionIndex ? Color.pink.opacity(0.12) : Color(.systemGray6))
                    .cornerRadius(10)
                }
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(14)
    }
    
    private var submitButton: some View {
        Button {
            submittedAttempt = viewModel?.submitExam(exam: exam, course: course, studentName: studentName, answers: answers)
            refreshAttemptStatus()
        } label: {
            Text(submitButtonTitle)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(canSubmit ? Color.pink : Color.gray)
                .cornerRadius(12)
        }
        .disabled(!canSubmit)
    }
    
    private func resultCard(attempt: ExamAttempt) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(
                attempt.passed ? "Aprobado" : "Reprobado",
                systemImage: attempt.passed ? "checkmark.seal.fill" : "xmark.octagon.fill"
            )
            .font(.headline)
            .foregroundStyle(attempt.passed ? .green : .red)
            
            Text("Resultado: \(attempt.score)% · \(attempt.totalQuestions) preguntas")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((attempt.passed ? Color.green : Color.red).opacity(0.1))
        .cornerRadius(12)
    }
    
    private var canSubmit: Bool {
        answers.count == questions.count && (attemptStatus?.canAttempt ?? true)
    }
    
    private var submitButtonTitle: String {
        if let status = attemptStatus, !status.canAttempt && !status.hasPassed {
            return "Intentos bloqueados"
        }
        return "Enviar examen"
    }
    
    private func refreshAttemptStatus() {
        attemptStatus = viewModel?.getExamAttemptStatus(exam: exam, studentName: studentName)
    }
}
