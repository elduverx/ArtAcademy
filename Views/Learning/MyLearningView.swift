import SwiftUI
import SwiftData

struct MyLearningView: View {
    @Query(filter: #Predicate<Course> { $0.isEnrolled }, sort: \Course.title) private var enrolledCourses: [Course]
    var viewModel: AcademyViewModel?
    
    var body: some View {
        NavigationStack {
            Group {
                if enrolledCourses.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 60))
                            .foregroundStyle(.gray.opacity(0.5))
                        Text("Aún no tienes cursos")
                            .font(.title2.bold())
                        Text("Explora la sección Descubrir para encontrar tu próximo talento.")
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            if let lastCourse = enrolledCourses.first(where: { viewModel?.getProgress(for: $0) ?? 0 < 1.0 }) {
                                Text("Continuar Viendo").font(.title2.bold())
                                NavigationLink(destination: CourseDetailView(course: lastCourse)) {
                                    resumeCard(course: lastCourse)
                                }
                            }
                            
                            Text("Todos mis cursos").font(.title2.bold())
                            ForEach(enrolledCourses) { course in
                                NavigationLink(destination: CourseDetailView(course: course)) {
                                    LearningCard(course: course, viewModel: viewModel)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Mis Cursos")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
    }
    
    private func resumeCard(course: Course) -> some View {
        ZStack(alignment: .bottomLeading) {
            ZStack {
                if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                }
            }
            .frame(height: 180)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            LinearGradient(colors: [.black.opacity(0.7), .clear], startPoint: .bottom, endPoint: .top)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(course.title).font(.headline).foregroundStyle(.white)
                Text("Haz clic para continuar").font(.caption).foregroundStyle(.white.opacity(0.8))
                
                if let vm = viewModel {
                    ProgressView(value: vm.getProgress(for: course))
                        .tint(.pink)
                        .padding(.top, 4)
                }
            }
            .padding()
        }
    }
}

struct LearningCard: View {
    let course: Course
    let viewModel: AcademyViewModel?
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                }
            }
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 8) {
                Text(course.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                
                if let vm = viewModel {
                    let progress = vm.getProgress(for: course)
                    VStack(alignment: .leading, spacing: 4) {
                        ProgressView(value: progress)
                            .tint(.pink)
                        
                        Text("\(Int(progress * 100))% Completado")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
            Image(systemName: "play.circle.fill")
                .font(.title2)
                .foregroundStyle(.pink)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
