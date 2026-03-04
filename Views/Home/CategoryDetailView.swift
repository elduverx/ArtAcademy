import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    let category: Category
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                
                if let courses = category.courses, !courses.isEmpty {
                    LazyVStack(spacing: 16) {
                        ForEach(courses) { course in
                            NavigationLink(destination: CourseDetailView(course: course)) {
                                categoryCourseCard(course: course)
                            }
                        }
                    }
                    .padding()
                } else {
                    ContentUnavailableView(
                        "No hay cursos aún",
                        systemImage: category.iconName,
                        description: Text("Pronto tendremos contenido nuevo en \(category.name).")
                    )
                    .padding(.top, 40)
                }
            }
        }
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
    
    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.pink.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: category.iconName)
                    .font(.largeTitle)
                    .foregroundStyle(.pink)
            }
            
            Text(category.name)
                .font(.title2.bold())
            
            Text("\(category.courses?.count ?? 0) Cursos disponibles")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(Color(.systemBackground))
    }
    
    private func categoryCourseCard(course: Course) -> some View {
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
            .frame(width: 100, height: 70)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(course.title)
                    .font(.headline)
                    .lineLimit(2)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow)
                    Text(String(format: "%.1f", course.rating)).font(.caption.bold())
                    Text("· \(course.instructor)").font(.caption).foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
