import SwiftUI
import SwiftData

struct LearningPath: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
    let courseTitles: [String]
}

struct LearningPathDetailView: View {
    let path: LearningPath
    @Query private var allCourses: [Course]
    
    private var pathCourses: [Course] {
        allCourses.filter { course in
            path.courseTitles.contains { $0.localizedCaseInsensitiveContains(course.title) }
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(path.color.opacity(0.1))
                            .frame(width: 80, height: 80)
                        Image(systemName: path.icon)
                            .font(.largeTitle)
                            .foregroundStyle(path.color)
                    }
                    
                    Text(path.title)
                        .font(.title.bold())
                    
                    Text(path.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
                .background(Color(.systemBackground))
                
                // Lista de Pasos/Cursos
                VStack(alignment: .leading, spacing: 20) {
                    Text("Tu ruta paso a paso")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    ForEach(Array(path.courseTitles.enumerated()), id: \.offset) { index, title in
                        let course = pathCourses.first { $0.title.localizedCaseInsensitiveContains(title) }
                        
                        HStack(alignment: .top, spacing: 16) {
                            // Indicador de paso
                            VStack {
                                Text("\(index + 1)")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 24, height: 24)
                                    .background(path.color)
                                    .clipShape(Circle())
                                
                                if index < path.courseTitles.count - 1 {
                                    Rectangle()
                                        .fill(path.color.opacity(0.3))
                                        .frame(width: 2, height: 60)
                                }
                            }
                            
                            if let course = course {
                                NavigationLink(destination: CourseDetailView(course: course)) {
                                    pathCourseCard(course: course)
                                }
                            } else {
                                // Placeholder si el curso no se encuentra (por si la data seed cambia)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text("Próximamente disponible")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
        }
        .navigationTitle("Ruta de Éxito")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
    
    private func pathCourseCard(course: Course) -> some View {
        HStack(spacing: 12) {
            ZStack {
                if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill)
                } else {
                    AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                }
            }
            .frame(width: 80, height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(course.title).font(.subheadline.bold()).foregroundStyle(.primary).lineLimit(1)
                Text(course.instructor).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}
