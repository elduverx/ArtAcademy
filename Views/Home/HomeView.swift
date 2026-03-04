import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Course.title) private var allCourses: [Course]
    var viewModel: AcademyViewModel?
    
    @State private var searchText = ""
    
    var filteredCourses: [Course] {
        if searchText.isEmpty {
            return allCourses
        } else {
            return allCourses.filter { $0.title.localizedCaseInsensitiveContains(searchText) || 
                                     $0.instructor.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    searchBar
                    
                    if !searchText.isEmpty {
                        searchResultsSection
                    } else {
                        categorySection
                        
                        rutasDeExitoSection
                        
                        // Sección: Top Selección
                        featuredSection(title: "Cursos Destacados", courses: Array(allCourses.prefix(4)))
                        
                        // Sección: Por especialidad (Nail Art)
                        if let nailArtCat = categories.first(where: { $0.name == "Nail Art" }), 
                           let courses = nailArtCat.courses, !courses.isEmpty {
                            featuredSection(title: "Lo mejor en Nail Art", courses: Array(courses.prefix(4)))
                        }
                        
                        instructorsSection
                        
                        // Sección: Todos los cursos en cuadrícula o lista larga
                        allCoursesSection
                    }
                }
                .padding()
            }
            .navigationTitle("Academy")
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
        }
        .tint(.pink)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("¡Hola, Artista!")
                .font(.largeTitle.bold())
            Text("Explora \(allCourses.count) cursos disponibles")
                .font(.subheadline).foregroundStyle(.secondary)
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
            TextField("Buscar cursos, técnicas...", text: $searchText)
                .textFieldStyle(.plain)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private let learningPaths = [
        LearningPath(
            title: "Iniciación Profesional",
            description: "Aprende desde cero las bases de la manicura y el cuidado de manos.",
            icon: "hand.raised.fill",
            color: .blue,
            courseTitles: ["Manicura Básica", "Estructura de la Uña"]
        ),
        LearningPath(
            title: "Experta en Acrílico",
            description: "Domina la técnica de esculpido más demandada en los salones.",
            icon: "sparkles",
            color: .pink,
            courseTitles: ["Acrílico Nivel 1", "Estructuras Avanzadas", "Perfeccionamiento de Limado"]
        ),
        LearningPath(
            title: "Master en Nail Art",
            description: "Convierte tus diseños en obras de arte con técnicas mixtas.",
            icon: "paintpalette.fill",
            color: .purple,
            courseTitles: ["Nail Art Floral", "Técnicas 3D", "Degradados Perfectos"]
        )
    ]
    
    private var rutasDeExitoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Rutas de Éxito").font(.title2.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(learningPaths) { path in
                        NavigationLink(destination: LearningPathDetailView(path: path)) {
                            VStack(alignment: .leading, spacing: 12) {
                                ZStack {
                                    Circle().fill(path.color.opacity(0.2)).frame(width: 50, height: 50)
                                    Image(systemName: path.icon).foregroundStyle(path.color).font(.title3)
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(path.title).font(.headline).foregroundStyle(.primary)
                                    Text("\(path.courseTitles.count) Cursos").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .padding()
                            .frame(width: 160, height: 160, alignment: .topLeading)
                            .background(Color(.systemBackground))
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
                        }
                    }
                }
            }
        }
    }
    
    private var categorySection: some View {
        VStack(alignment: .leading) {
            Text("Especialidades").font(.title2.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(categories) { category in
                        NavigationLink(destination: CategoryDetailView(category: category)) {
                            VStack {
                                Circle().fill(Color.pink.opacity(0.1)).frame(width: 65, height: 65)
                                    .overlay(Image(systemName: category.iconName).font(.title3).foregroundStyle(.pink))
                                Text(category.name).font(.caption.bold()).foregroundStyle(.primary)
                            }
                        }
                    }
                }
            }
        }
    }

    private func featuredSection(title: String, courses: [Course]) -> some View {
        VStack(alignment: .leading) {
            Text(title).font(.title2.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(courses) { course in
                        NavigationLink(destination: CourseDetailView(course: course)) {
                            CourseCard(course: course)
                        }
                    }
                }
            }
        }
    }
    
    private var allCoursesSection: some View {
        VStack(alignment: .leading) {
            Text("Explorar Todo").font(.title2.bold())
            ForEach(allCourses) { course in
                NavigationLink(destination: CourseDetailView(course: course)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(course.title).font(.headline).foregroundStyle(.primary)
                            Text(course.instructor).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer()
                        
                        ZStack {
                            if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } else {
                                AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                            }
                        }
                        .frame(width: 100, height: 60)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    private var instructorsSection: some View {
        VStack(alignment: .leading) {
            Text("Instructores").font(.title2.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(["Daniela Nails", "Sofía Art", "Elena Master", "Lucía Nails"], id: \.self) { name in
                        NavigationLink(destination: InstructorPublicProfileView(instructorName: name)) {
                            VStack {
                                AppRemoteImage(urlString: "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200", contentMode: .fill)
                                .frame(width: 60, height: 60).clipShape(Circle())
                                .overlay(Circle().stroke(Color.pink.opacity(0.1), lineWidth: 2))
                                Text(name).font(.caption.bold()).foregroundStyle(.primary)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Resultados para \"\(searchText)\"").font(.headline)
            ForEach(filteredCourses) { course in
                NavigationLink(destination: CourseDetailView(course: course)) {
                    HStack {
                        Text(course.title).font(.subheadline.bold())
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .padding().background(Color(.systemBackground)).cornerRadius(12)
                }
            }
        }
    }
}
