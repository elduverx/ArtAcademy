import SwiftUI
import AVKit
import SwiftData

struct VideoLessonView: View {
    @Bindable var lesson: Lesson
    @Environment(\.modelContext) private var modelContext
    @Query private var boardEntries: [CourseBoardEntry]
    @State private var viewModel: AcademyViewModel?
    @State private var selectedTab = 0
    @State private var newDoubtText = ""
    @State private var newNoteText = ""
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @AppStorage("userRole") private var userRole = AppConstants.defaultRole.rawValue
    
    private var isInstructor: Bool {
        userRole == UserRole.instructor.rawValue
    }
    
    private var courseId: UUID? {
        lesson.course?.id
    }
    
    private var doubts: [CourseBoardEntry] {
        guard let courseId else { return [] }
        return boardEntries
            .filter { $0.courseId == courseId && $0.entryType == "duda" }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    private var notes: [CourseBoardEntry] {
        guard let courseId else { return [] }
        return boardEntries
            .filter { $0.courseId == courseId && $0.entryType == "nota" }
            .sorted { $0.createdAt > $1.createdAt }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Reproductor de Video Optimizado
            if let url = URL(string: lesson.videoURL) {
                AdvancedVideoPlayer(url: url)
                    .frame(height: 230)
            } else {
                ZStack {
                    Color.black.frame(height: 230)
                    Text("Video no disponible").foregroundStyle(.white)
                }
            }
            
            // Selector de Contenido (Info / Recursos / Dudas / Notas)
            Picker("", selection: $selectedTab) {
                Text("Info").tag(0)
                Text("Dudas").tag(1)
                Text("Notas").tag(2)
            }
            .pickerStyle(.segmented)
            .padding()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if selectedTab == 0 {
                        infoTab
                    } else if selectedTab == 1 {
                        qaTab
                    } else {
                        notesTab
                    }
                }
                .padding()
            }
            
            // Barra de navegación de lecciones
            lessonNavigationFooter
        }
        .onAppear {
            if viewModel == nil { viewModel = AcademyViewModel(modelContext: modelContext) }
        }
        .navigationTitle("Clase")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var infoTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lesson.title)
                .font(.title2.bold())
            
            HStack {
                Label(lesson.duration, systemImage: "clock")
                Spacer()
                if lesson.isCompleted {
                    Label("Completada", systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            
            Divider()
            
            Text("Descripción")
                .font(.headline)
            Text(lesson.content)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
            
            if let pdfData = lesson.pdfData, let pdfName = lesson.pdfName {
                Divider()
                Text("Recursos").font(.headline)
                HStack {
                    Image(systemName: "doc.fill").foregroundStyle(.pink)
                    Text(pdfName).font(.subheadline)
                    Spacer()
                    Image(systemName: "eye.fill").foregroundStyle(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(10)
            }
        }
    }
    
    private var qaTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dudas del curso").font(.headline)
            
            if let course = lesson.course {
                entryComposer(
                    text: $newDoubtText,
                    placeholder: "Escribe tu duda...",
                    actionTitle: "Publicar duda"
                ) {
                    addEntry(type: "duda", message: newDoubtText, course: course)
                    newDoubtText = ""
                }
            }
            
            if doubts.isEmpty {
                Text("Todavía no hay dudas publicadas.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(doubts) { entry in
                    boardEntryRow(entry)
                }
            }
        }
    }
    
    private var notesTab: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Notas del curso").font(.headline)
            
            if let course = lesson.course {
                entryComposer(
                    text: $newNoteText,
                    placeholder: "Comparte una nota útil para todas...",
                    actionTitle: "Publicar nota"
                ) {
                    addEntry(type: "nota", message: newNoteText, course: course)
                    newNoteText = ""
                }
            }
            
            if notes.isEmpty {
                Text("Todavía no hay notas colaborativas.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(notes) { entry in
                    boardEntryRow(entry)
                }
            }
        }
    }
    
    private func entryComposer(text: Binding<String>, placeholder: String, actionTitle: String, onSubmit: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(placeholder, text: text, axis: .vertical)
                .lineLimit(2...4)
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
            
            Button(actionTitle, action: onSubmit)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.pink)
                .cornerRadius(10)
                .disabled(text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }
    
    private func boardEntryRow(_ entry: CourseBoardEntry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.authorName).font(.caption.bold())
                Spacer()
                Text(entry.createdAt.formatted(.relative(presentation: .numeric)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text(entry.message)
                .font(.subheadline)
            if canDelete(entry) {
                Button(role: .destructive) {
                    modelContext.delete(entry)
                    try? modelContext.save()
                } label: {
                    Label("Eliminar", systemImage: "trash")
                        .font(.caption2)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(10)
        .background(Color(.systemBackground))
        .cornerRadius(10)
    }
    
    private func addEntry(type: String, message: String, course: Course) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let entry = CourseBoardEntry(
            courseId: course.id,
            courseTitle: course.title,
            authorName: userName,
            entryType: type,
            message: trimmed
        )
        modelContext.insert(entry)
        try? modelContext.save()
    }
    
    private func canDelete(_ entry: CourseBoardEntry) -> Bool {
        isInstructor || entry.authorName == userName
    }
    
    private var lessonNavigationFooter: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                Button {
                    viewModel?.toggleLessonCompletion(lesson, studentName: userName)
                } label: {
                    Text(lesson.isCompleted ? "Completada" : "Finalizar Clase")
                        .font(.subheadline.bold())
                        .foregroundStyle(lesson.isCompleted ? .green : .pink)
                        .padding(.vertical, 8).padding(.horizontal, 16)
                        .background(lesson.isCompleted ? Color.green.opacity(0.1) : Color.pink.opacity(0.1))
                        .cornerRadius(20)
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill").font(.title2).foregroundStyle(.pink)
            }
            .padding()
            .background(.ultraThinMaterial)
        }
    }
}


