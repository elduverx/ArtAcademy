import Foundation
import SwiftData
import SwiftUI

@Observable
class AcademyViewModel {
    private enum SeedData {
        static let categories = ["Manicura", "Nail Art", "Acrílico", "Negocios", "Estética", "Pedicura"]

        static let courses: [(title: String, instructor: String, category: String, image: String, level: String)] = [
            ("Máster en Manicura Profesional", "Daniela Nails", "Manicura", "https://images.unsplash.com/photo-1522337660859-02fbefca4702?q=80&w=600", "Desde Cero"),
            ("Nail Art 3D y Cristalería", "Sofía Art", "Nail Art", "https://images.unsplash.com/photo-1604654894610-df490998cb60?q=80&w=600", "Avanzado"),
            ("Estructuras Extremas en Acrílico", "Elena Master", "Acrílico", "https://images.unsplash.com/photo-1516975080661-46bfbf913a52?q=80&w=600", "Intermedio"),
            ("Marketing para Salones", "Admin Beauty", "Negocios", "https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?q=80&w=600", "Todos"),
            ("Revolución Soft Gel", "Lucía Nails", "Acrílico", "https://images.unsplash.com/photo-1639763326176-0294c6f501b1?q=80&w=600", "Principiante"),
            ("Diseño de Cejas Pro", "Karla Beauty", "Estética", "https://images.unsplash.com/photo-1522338242992-e1a54906a8da?q=80&w=600", "Todos"),
            ("Pintura China One Stroke", "Elena Master", "Nail Art", "https://images.unsplash.com/photo-1632345031435-8727f6897d53?q=80&w=600", "Avanzado"),
            ("Pedicura Spa & Relax", "Daniela Nails", "Pedicura", "https://images.unsplash.com/photo-1519014816548-bf5fe059798b?q=80&w=600", "Principiante"),
            ("Pedicura Clínica", "Dr. Foot", "Pedicura", "https://images.unsplash.com/photo-1519415510236-861752b44460?q=80&w=600", "Avanzado"),
            ("Manicura Express 20m", "Admin Beauty", "Negocios", "https://images.unsplash.com/photo-1540555700478-4be289fbecef?q=80&w=600", "Profesional"),
            ("Efecto Espejo y Aurora", "Sofía Art", "Nail Art", "https://images.unsplash.com/photo-1607779097040-26e80aa78e66?q=80&w=600", "Intermedio"),
            ("Polygel Masterclass", "Lucía Nails", "Acrílico", "https://images.unsplash.com/photo-1610992015732-2449b0c26670?q=80&w=600", "Intermedio"),
            ("Esmaltado Semipermanente", "Daniela Nails", "Manicura", "https://images.unsplash.com/photo-1519014816548-bf5fe059798b?q=80&w=600", "Principiante")
        ]

        static let posts: [(student: String, avatar: String, image: String, caption: String, likes: Int)] = [
            ("Marta Art", "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200", "https://images.unsplash.com/photo-1604654894610-df490998cb60?q=80&w=400", "¡Miren mis uñas de hoy usando la técnica rusa!", 24),
            ("Elena Ruiz", "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?q=80&w=200", "https://images.unsplash.com/photo-1519014816548-bf5fe059798b?q=80&w=400", "Practicando con acuarelas. ¡Amo este curso!", 12),
            ("Sofía Beauty", "https://images.unsplash.com/photo-1554151228-14d9def656e4?q=80&w=200", "https://images.unsplash.com/photo-1632345031435-8727f6897d53?q=80&w=400", "Primer set de acrílico terminado. ¿Qué les parece?", 45)
        ]
    }

    var modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    struct ExamAttemptStatus {
        let attemptsUsed: Int
        let attemptsAllowed: Int
        let hasPassed: Bool
        let canAttempt: Bool
    }

    func purchaseCourse(_ course: Course, studentName: String) {
        guard !course.isEnrolled else { return }

        course.isEnrolled = true
        course.sales = (course.sales ?? 0) + 1

        let transaction = Transaction(
            courseId: course.id,
            studentName: studentName,
            instructorName: course.instructor,
            totalAmount: course.price ?? 49.99,
            feePercentage: 0.20
        )
        modelContext.insert(transaction)
        try? modelContext.save()
    }

    func toggleLessonCompletion(_ lesson: Lesson, studentName: String) {
        lesson.isCompleted.toggle()

        if lesson.isCompleted,
           let course = lesson.course,
           getProgress(for: course) == 1.0,
           !hasCertificate(for: course.title, studentName: studentName) {
            issueCertificate(for: course, studentName: studentName)
        }

        try? modelContext.save()
    }

    func getProgress(for course: Course) -> Double {
        guard let lessons = course.lessons, !lessons.isEmpty else { return 0 }
        let completed = lessons.filter { $0.isCompleted }.count
        return Double(completed) / Double(lessons.count)
    }
    
    func submitExam(exam: Exam, course: Course, studentName: String, answers: [UUID: Int]) -> ExamAttempt? {
        let status = getExamAttemptStatus(exam: exam, studentName: studentName)
        guard status.canAttempt else { return nil }
        
        let questions = (exam.questions ?? []).sorted { $0.id.uuidString < $1.id.uuidString }
        guard !questions.isEmpty else { return nil }
        
        let correctAnswers = questions.filter { question in
            answers[question.id] == question.correctOptionIndex
        }.count
        
        let scorePercent = Int((Double(correctAnswers) / Double(questions.count)) * 100.0)
        let passed = scorePercent >= exam.passingScore
        
        let attempt = ExamAttempt(
            examId: exam.id,
            examTitle: exam.title,
            courseTitle: course.title,
            studentName: studentName,
            score: scorePercent,
            totalQuestions: questions.count,
            passed: passed
        )
        modelContext.insert(attempt)
        try? modelContext.save()
        return attempt
    }
    
    func getExamAttemptStatus(exam: Exam, studentName: String) -> ExamAttemptStatus {
        let examId = exam.id
        let attemptsDescriptor = FetchDescriptor<ExamAttempt>(
            predicate: #Predicate {
                $0.examId == examId && $0.studentName == studentName
            }
        )
        let attempts = (try? modelContext.fetch(attemptsDescriptor)) ?? []
        
        let accessDescriptor = FetchDescriptor<ExamAccess>(
            predicate: #Predicate {
                $0.examId == examId && $0.studentName == studentName
            }
        )
        let access = (try? modelContext.fetch(accessDescriptor))?.first
        
        let attemptsUsed = attempts.count
        let attemptsAllowed = 2 + (access?.extraAttemptsGranted ?? 0)
        let hasPassed = attempts.contains(where: { $0.passed })
        let canAttempt = !hasPassed && attemptsUsed < attemptsAllowed
        
        return ExamAttemptStatus(
            attemptsUsed: attemptsUsed,
            attemptsAllowed: attemptsAllowed,
            hasPassed: hasPassed,
            canAttempt: canAttempt
        )
    }
    
    func grantExtraAttempt(exam: Exam, studentName: String) {
        let examId = exam.id
        let descriptor = FetchDescriptor<ExamAccess>(
            predicate: #Predicate {
                $0.examId == examId && $0.studentName == studentName
            }
        )
        if let access = (try? modelContext.fetch(descriptor))?.first {
            access.extraAttemptsGranted += 1
        } else {
            let newAccess = ExamAccess(examId: exam.id, studentName: studentName, extraAttemptsGranted: 1)
            modelContext.insert(newAccess)
        }
        try? modelContext.save()
    }

    func seedManicureDataIfNeeded() {
        let existingCategories = (try? modelContext.fetch(FetchDescriptor<Category>())) ?? []
        let existingCourses = (try? modelContext.fetch(FetchDescriptor<Course>())) ?? []
        let existingPosts = (try? modelContext.fetch(FetchDescriptor<CommunityPost>())) ?? []

        var categoriesByName: [String: Category] = [:]
        for name in SeedData.categories {
            if let existing = existingCategories.first(where: { $0.name == name }) {
                categoriesByName[name] = existing
            } else {
                let category = Category(name: name, iconName: getIcon(for: name))
                modelContext.insert(category)
                categoriesByName[name] = category
            }
        }

        for courseData in SeedData.courses where !existingCourses.contains(where: { $0.title == courseData.title }) {
            let isCurrentInstructor = courseData.instructor == AppConstants.defaultInstructorName
            let newCourse = Course(
                title: courseData.title,
                instructor: courseData.instructor,
                descriptionText: "Aprende todo sobre \(courseData.title) de la mano de los mejores expertos del sector.",
                imageURL: "",
                thumbnailURL: courseData.image,
                duration: "5h 30m",
                level: courseData.level,
                price: isCurrentInstructor ? [29.99, 49.99, 99.99].randomElement() ?? 49.99 : 39.99,
                sales: isCurrentInstructor ? Int.random(in: 10...150) : 0
            )
            newCourse.category = categoriesByName[courseData.category]
            modelContext.insert(newCourse)

            let introLesson = Lesson(
                title: "Introducción a \(courseData.title)",
                content: "Contenido inicial...",
                videoURL: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
                thumbnailURL: courseData.image,
                duration: "10m"
            )
            introLesson.course = newCourse
            modelContext.insert(introLesson)
            
            // Seed de examen inicial por curso para tener flujo de evaluación desde el MVP
            let exam = Exam(title: "Evaluación Final · \(courseData.title)", passingScore: 70, timeLimitMinutes: 20)
            exam.course = newCourse
            modelContext.insert(exam)
            
            let q1 = ExamQuestion(
                prompt: "¿Cuál es la regla más importante antes de iniciar el servicio?",
                optionA: "Trabajar más rápido",
                optionB: "Desinfección y bioseguridad",
                optionC: "Aplicar producto sin diagnóstico",
                optionD: "Omitir preparación de la uña",
                correctOptionIndex: 1
            )
            q1.exam = exam
            modelContext.insert(q1)
            
            let q2 = ExamQuestion(
                prompt: "¿Qué mejora más la retención del producto?",
                optionA: "Preparación correcta de superficie",
                optionB: "Capa gruesa de producto",
                optionC: "Secado incompleto",
                optionD: "Saltar el sellado final",
                correctOptionIndex: 0
            )
            q2.exam = exam
            modelContext.insert(q2)
        }

        if existingPosts.isEmpty {
            for post in SeedData.posts {
                let newPost = CommunityPost(
                    studentName: post.student,
                    userImageURL: post.avatar,
                    postImageURL: post.image,
                    caption: post.caption,
                    likes: post.likes
                )
                modelContext.insert(newPost)
            }
        }
        
        // Backfill: si hay cursos ya creados sin exámenes, crear uno mínimo.
        let allCourses = (try? modelContext.fetch(FetchDescriptor<Course>())) ?? []
        for course in allCourses {
            if (course.exams ?? []).isEmpty {
                let exam = Exam(title: "Evaluación Final · \(course.title)", passingScore: 70, timeLimitMinutes: 20)
                exam.course = course
                modelContext.insert(exam)
                
                let q1 = ExamQuestion(
                    prompt: "¿Cuál es la regla más importante antes de iniciar el servicio?",
                    optionA: "Trabajar más rápido",
                    optionB: "Desinfección y bioseguridad",
                    optionC: "Aplicar producto sin diagnóstico",
                    optionD: "Omitir preparación de la uña",
                    correctOptionIndex: 1
                )
                q1.exam = exam
                modelContext.insert(q1)
                
                let q2 = ExamQuestion(
                    prompt: "¿Qué mejora más la retención del producto?",
                    optionA: "Preparación correcta de superficie",
                    optionB: "Capa gruesa de producto",
                    optionC: "Secado incompleto",
                    optionD: "Saltar el sellado final",
                    correctOptionIndex: 0
                )
                q2.exam = exam
                modelContext.insert(q2)
            }
        }

        try? modelContext.save()
    }

    private func issueCertificate(for course: Course, studentName: String) {
        let cert = Certificate(courseTitle: course.title, studentName: studentName)
        modelContext.insert(cert)
    }

    private func hasCertificate(for courseTitle: String, studentName: String) -> Bool {
        let descriptor = FetchDescriptor<Certificate>(
            predicate: #Predicate { certificate in
                certificate.courseTitle == courseTitle && certificate.studentName == studentName
            }
        )
        let certificates = (try? modelContext.fetch(descriptor)) ?? []
        return !certificates.isEmpty
    }

    private func getIcon(for name: String) -> String {
        switch name {
        case "Manicura": return "hand.raised.fill"
        case "Nail Art": return "sparkles"
        case "Acrílico": return "paintpalette.fill"
        case "Negocios": return "chart.line.uptrend.xyaxis"
        case "Estética": return "face.smiling"
        case "Pedicura": return "shoeprints.fill"
        default: return "star"
        }
    }
}
