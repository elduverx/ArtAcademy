import SwiftUI
import SwiftData

struct InstructorPublicProfileView: View {
    let instructorName: String
    @Environment(\.modelContext) private var modelContext
    @Query private var allCourses: [Course]
    
    private var instructorCourses: [Course] {
        allCourses.filter { $0.instructor == instructorName }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header del Perfil
                VStack(spacing: 16) {
                    AppRemoteImage(urlString: "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200", contentMode: .fill)
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.pink.opacity(0.2), lineWidth: 4))
                    
                    VStack(spacing: 4) {
                        Text(instructorName)
                            .font(.title.bold())
                        Text("Instructora Master")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack(spacing: 30) {
                        statItem(value: "\(instructorCourses.count)", label: "Cursos")
                        statItem(value: "4.9", label: "Rating")
                        statItem(value: "1.2k", label: "Alumnas")
                    }
                }
                .padding(.top, 20)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Cursos de \(instructorName)")
                        .font(.title3.bold())
                        .padding(.horizontal)
                    
                    LazyVStack(spacing: 16) {
                        ForEach(instructorCourses) { course in
                            NavigationLink(destination: CourseDetailView(course: course)) {
                                instructorCourseCard(course: course)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .navigationTitle("Perfil de Instructora")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
    
    private func statItem(value: String, label: String) -> some View {
        VStack {
            Text(value).font(.headline).foregroundStyle(.pink)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
    
    private func instructorCourseCard(course: Course) -> some View {
        HStack(spacing: 16) {
            ZStack {
                if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill)
                } else {
                    AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                }
            }
            .frame(width: 100, height: 70)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(course.title).font(.headline).lineLimit(2).foregroundStyle(.primary).multilineTextAlignment(.leading)
                Text("$\(String(format: "%.2f", course.price ?? 0))").font(.subheadline.bold()).foregroundStyle(.pink)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }
}
