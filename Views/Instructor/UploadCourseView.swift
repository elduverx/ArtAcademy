import SwiftUI
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import AVFoundation

// Estructura temporal para las lecciones en el formulario
struct LessonDraft: Identifiable {
    let id = UUID()
    var title: String = ""
    var content: String = ""
    var videoURL: String = ""
    var pdfData: Data? = nil
    var pdfName: String? = nil
    var duration: String = "15m"
}

struct UploadCourseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.name) private var categories: [Category]
    @AppStorage("userName") private var userName = AppConstants.defaultInstructorName
    
    // Estado del Curso
    @State private var title = ""
    @State private var selectedCategory: Category?
    @State private var description = ""
    @State private var price: Double = 49.99
    @State private var duration = ""
    @State private var selectedLevel = "Principiante"
    @State private var selectedCoverImagesData: [Data] = []
    @State private var selectedCoverItems: [PhotosPickerItem] = []
    @State private var isProcessingImage = false
    
    // Lista de Lecciones
    @State private var lessons: [LessonDraft] = []
    @State private var showingAddLesson = false
    
    // Examen inicial del curso
    @State private var hasExam = false
    @State private var examTitle = "Evaluación Final"
    @State private var passingScore = 70
    @State private var examTimeLimit = 20
    @State private var examQuestions: [ExamQuestionDraft] = []
    @State private var showingAddExamQuestion = false
    
    var isFormValid: Bool {
        let basicInfoValid = !title.isEmpty && !description.isEmpty && selectedCategory != nil && !selectedCoverImagesData.isEmpty && !lessons.isEmpty
        if hasExam {
            return basicInfoValid && !examQuestions.isEmpty && !examTitle.isEmpty
        }
        return basicInfoValid
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Información del Curso") {
                    TextField("Título del curso", text: $title)
                    Picker("Categoría", selection: $selectedCategory) {
                        Text("Seleccionar").tag(nil as Category?)
                        ForEach(categories) { Text($0.name).tag($0 as Category?) }
                    }
                    TextEditor(text: $description).frame(height: 80)
                }
                
                Section("Portada del Curso (hasta 5)") {
                    ZStack {
                        PhotosPicker(selection: $selectedCoverItems, maxSelectionCount: 5, matching: .images) {
                            if selectedCoverImagesData.isEmpty {
                                Label("Subir portada", systemImage: "photo.on.rectangle.angled")
                                    .frame(maxWidth: .infinity).frame(height: 150)
                                    .background(Color.pink.opacity(0.05)).cornerRadius(12)
                            } else {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(Array(selectedCoverImagesData.enumerated()), id: \.offset) { index, data in
                                            if let uiImage = UIImage(data: data) {
                                                ZStack(alignment: .topTrailing) {
                                                    Image(uiImage: uiImage)
                                                        .resizable()
                                                        .aspectRatio(contentMode: .fill)
                                                        .frame(width: 130, height: 150)
                                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                                    
                                                    Button {
                                                        selectedCoverImagesData.remove(at: index)
                                                    } label: {
                                                        Image(systemName: "xmark.circle.fill")
                                                            .foregroundStyle(.white, .black.opacity(0.6))
                                                            .font(.title3)
                                                    }
                                                    .padding(6)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        if isProcessingImage { ProgressView().tint(.pink) }
                    }
                    Text("La primera imagen será la portada principal.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                
                Section("Contenido del Curso (\(lessons.count) Clases)") {
                    ForEach(lessons) { lesson in
                        HStack {
                            Image(systemName: "play.circle.fill").foregroundStyle(.pink)
                            VStack(alignment: .leading) {
                                Text(lesson.title).font(.subheadline.bold())
                                Text(lesson.duration).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if lesson.pdfData != nil { Image(systemName: "doc.fill").font(.caption).foregroundStyle(.blue) }
                        }
                    }
                    .onDelete { indices in lessons.remove(atOffsets: indices) }
                    
                    Button {
                        showingAddLesson = true
                    } label: {
                        Label("Añadir Nueva Clase", systemImage: "plus.circle.fill")
                            .foregroundStyle(.pink)
                    }
                }
                
                Section("Precio y Nivel") {
                    HStack {
                        Text("Precio")
                        Spacer()
                        TextField("0.00", value: $price, format: .currency(code: "USD")).keyboardType(.decimalPad).multilineTextAlignment(.trailing)
                    }
                    Picker("Nivel", selection: $selectedLevel) {
                        ForEach(["Principiante", "Intermedio", "Avanzado"], id: \.self) { Text($0) }
                    }
                }
                
                Section {
                    Toggle(isOn: $hasExam) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Incluir Examen Final")
                                .font(.headline)
                            Text("Activa esta opción si el curso requiere una evaluación para el certificado.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(.pink)
                    
                    if hasExam {
                        TextField("Título del examen", text: $examTitle)
                        Stepper("Nota mínima: \(passingScore)%", value: $passingScore, in: 50...100, step: 5)
                        Stepper("Tiempo: \(examTimeLimit) min", value: $examTimeLimit, in: 5...120, step: 5)
                        
                        if examQuestions.isEmpty {
                            Text("Añade al menos una pregunta para poder publicar el curso con examen.")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        } else {
                            ForEach(examQuestions) { question in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(question.prompt).font(.subheadline.bold())
                                    Text("Correcta: \(question.options[question.correctOptionIndex])")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .onDelete { offsets in
                                examQuestions.remove(atOffsets: offsets)
                            }
                        }
                        
                        Button {
                            showingAddExamQuestion = true
                        } label: {
                            Label("Añadir pregunta al examen", systemImage: "plus.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                } header: {
                    Text("Evaluación (Opcional)")
                }
            }
            .navigationTitle("Nuevo Curso")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    if isFormValid {
                        Button {
                            saveCourse()
                        } label: {
                            Text("Publicar")
                                .font(.headline.bold())
                                .foregroundStyle(.pink)
                        }
                    } else {
                        Text("Publicar")
                            .font(.headline)
                            .foregroundStyle(.gray.opacity(0.5))
                    }
                }
            }
            .sheet(isPresented: $showingAddLesson) {
                AddLessonSheet(onSave: { newLesson in
                    lessons.append(newLesson)
                })
            }
            .sheet(isPresented: $showingAddExamQuestion) {
                AddExamQuestionSheet { newQuestion in
                    examQuestions.append(newQuestion)
                }
            }
            .onChange(of: selectedCoverItems) { _, newItems in
                guard !newItems.isEmpty else { return }
                isProcessingImage = true
                Task {
                    var loaded: [Data] = []
                    for item in newItems {
                        if let data = try? await item.loadTransferable(type: Data.self) {
                            loaded.append(data)
                        }
                    }
                    await MainActor.run {
                        selectedCoverImagesData = Array(loaded.prefix(5))
                        isProcessingImage = false
                    }
                }
            }
        }
    }
    
    private func saveCourse() {
        let newCourse = Course(
            title: title,
            instructor: userName,
            descriptionText: description,
            imageURL: "",
            thumbnailData: selectedCoverImagesData.first,
            duration: "\(lessons.count) clases",
            level: selectedLevel,
            price: price,
            sales: 0
        )
        newCourse.category = selectedCategory
        modelContext.insert(newCourse)
        
        for (index, data) in selectedCoverImagesData.enumerated() {
            let image = CourseGalleryImage(imageData: data, orderIndex: index)
            image.course = newCourse
            modelContext.insert(image)
        }
        
        for draft in lessons {
            let lesson = Lesson(title: draft.title, content: draft.content, videoURL: draft.videoURL, duration: draft.duration, pdfData: draft.pdfData, pdfName: draft.pdfName)
            lesson.course = newCourse
            modelContext.insert(lesson)
        }
        
        if hasExam && !examQuestions.isEmpty {
            let newExam = Exam(title: examTitle, passingScore: passingScore, timeLimitMinutes: examTimeLimit, isPublished: true)
            newExam.course = newCourse
            modelContext.insert(newExam)
            
            for questionDraft in examQuestions {
                let question = ExamQuestion(
                    prompt: questionDraft.prompt,
                    optionA: questionDraft.options[0],
                    optionB: questionDraft.options[1],
                    optionC: questionDraft.options[2],
                    optionD: questionDraft.options[3],
                    correctOptionIndex: questionDraft.correctOptionIndex
                )
                question.exam = newExam
                modelContext.insert(question)
            }
        }
        
        try? modelContext.save()
        dismiss()
    }
}

struct ExamQuestionDraft: Identifiable {
    let id = UUID()
    var prompt: String
    var options: [String]
    var correctOptionIndex: Int
}

struct AddExamQuestionSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onSave: (ExamQuestionDraft) -> Void
    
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
                        onSave(
                            ExamQuestionDraft(
                                prompt: prompt,
                                options: [optionA, optionB, optionC, optionD],
                                correctOptionIndex: correctOptionIndex
                            )
                        )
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

// MARK: - Subview para añadir lecciones
struct AddLessonSheet: View {
    @Environment(\.dismiss) var dismiss
    var onSave: (LessonDraft) -> Void
    
    @State private var draft = LessonDraft(duration: "Calculando...")
    @State private var cloudManager = CloudVideoManager()
    @State private var selectedVideoItem: PhotosPickerItem?
    @State private var showingFilePicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Detalles de la Clase") {
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Título de la lección").font(.caption.bold()).foregroundStyle(.secondary)
                            TextField("Escribe el nombre de la clase...", text: $draft.title)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Duración").font(.caption.bold()).foregroundStyle(.secondary)
                            TextField("Esperando video...", text: $draft.duration)
                                .disabled(true)
                                .foregroundStyle(.pink)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Descripción").font(.caption.bold()).foregroundStyle(.secondary)
                            ZStack(alignment: .topLeading) {
                                if draft.content.isEmpty {
                                    Text("Escribe aquí el detalle de lo que se enseña en esta clase...")
                                        .font(.subheadline)
                                        .foregroundStyle(.gray.opacity(0.6))
                                        .padding(.top, 8)
                                        .padding(.leading, 5)
                                }
                                TextEditor(text: $draft.content)
                                    .frame(height: 100)
                                    .opacity(draft.content.isEmpty ? 0.8 : 1)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section("Video de la Clase") {
                    if cloudManager.isUploading {
                        VStack(alignment: .leading, spacing: 8) {
                            ProgressView(value: cloudManager.uploadProgress)
                                .tint(.pink)
                            Text("Subiendo video a la nube (\(Int(cloudManager.uploadProgress * 100))%)...")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 8)
                    } else if !draft.videoURL.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                            Text("Video listo").font(.subheadline.bold())
                            Spacer()
                            Button("Cambiar") { selectedVideoItem = nil; draft.videoURL = "" }
                                .font(.caption.bold())
                                .foregroundStyle(.pink)
                        }
                    } else {
                        PhotosPicker(selection: $selectedVideoItem, matching: .videos) {
                            VStack(spacing: 12) {
                                Image(systemName: "video.badge.plus")
                                    .font(.title)
                                Text("Seleccionar Video de la Galería")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .foregroundStyle(.pink)
                        }
                    }
                }
                
                Section("Recursos (Opcional)") {
                    Button { showingAddLessonFilePicker() } label: {
                        HStack {
                            Label(draft.pdfName ?? "Adjuntar PDF (Guías, Patrones...)", systemImage: "doc.badge.plus")
                            Spacer()
                            if draft.pdfData != nil { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green) }
                        }
                    }
                }
                
                Section {
                    Button {
                        onSave(draft)
                        dismiss()
                    } label: {
                        Text("Añadir a la lista de clases")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(.white)
                    }
                    .listRowBackground(draft.title.isEmpty || draft.videoURL.isEmpty ? Color.gray.opacity(0.2) : Color.pink)
                    .disabled(draft.title.isEmpty || draft.videoURL.isEmpty)
                }
            }
            .navigationTitle("Nueva Clase")
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cerrar") { dismiss() } } }
            .fileImporter(isPresented: $showingFilePicker, allowedContentTypes: [.pdf]) { result in
                if let url = try? result.get(), url.startAccessingSecurityScopedResource() {
                    draft.pdfData = try? Data(contentsOf: url)
                    draft.pdfName = url.lastPathComponent
                    url.stopAccessingSecurityScopedResource()
                }
            }
            .onChange(of: selectedVideoItem) { _, newItem in
                if let item = newItem {
                    Task {
                        if let movieData = try? await item.loadTransferable(type: Data.self) {
                            // 1. Obtener duración automáticamente
                            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mov")
                            try? movieData.write(to: tempURL)
                            
                            let asset = AVURLAsset(url: tempURL)
                            if let duration = try? await asset.load(.duration) {
                                let totalSeconds = Int(CMTimeGetSeconds(duration))
                                let minutes = totalSeconds / 60
                                let seconds = totalSeconds % 60
                                await MainActor.run {
                                    draft.duration = String(format: "%dm %02ds", minutes, seconds)
                                }
                            }
                            try? FileManager.default.removeItem(at: tempURL)
                            
                            // 2. Subir a la nube
                            let url = await cloudManager.uploadVideo(data: movieData)
                            await MainActor.run { draft.videoURL = url ?? "" }
                        }
                    }
                }
            }
        }
    }
    
    private func showingAddLessonFilePicker() { showingFilePicker = true }
}
