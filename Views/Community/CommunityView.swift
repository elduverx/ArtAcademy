import SwiftUI
import SwiftData
import PhotosUI

struct CommunityView: View {
    @Query(sort: \CommunityPost.date, order: .reverse) private var posts: [CommunityPost]
    @Environment(\.modelContext) private var modelContext
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @State private var showingNewPost = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if posts.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 60))
                        .foregroundStyle(.white.opacity(0.5))
                    Text("No hay publicaciones aún")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Button("Sé la primera en compartir") {
                        showingNewPost = true
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                }
            } else {
                // TikTok Style Vertical Paging
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(posts) { post in
                            TikTokPostRow(post: post)
                                .containerRelativeFrame(.vertical)
                        }
                    }
                }
                .scrollTargetBehavior(.paging)
                .scrollIndicators(.hidden)
                .ignoresSafeArea(edges: .top) // Solo ignoramos arriba para que el TabView tenga su espacio natural
            }
            
            // Botón superior para añadir post
            VStack {
                HStack {
                    Text("Comunidad")
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .padding(.leading)
                    Spacer()
                    Button {
                        showingNewPost = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                    }
                    .padding()
                }
                .padding(.top, 50) // Espacio para el notch
                Spacer()
            }
        }
        .sheet(isPresented: $showingNewPost) {
            NewPostView()
        }
    }
}

struct TikTokPostRow: View {
    let post: CommunityPost
    @Environment(\.modelContext) private var modelContext
    @State private var isLiked = false
    @State private var likeCount: Int = 0
    @State private var showingComments = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // 1. Fondo: Imagen a pantalla completa
            GeometryReader { geo in
                ZStack {
                    if let data = post.postImageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    } else {
                        AppRemoteImage(urlString: post.postImageURL, contentMode: .fill)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                    }
                    
                    // Gradiente inferior para legibilidad
                    LinearGradient(
                        colors: [.black.opacity(0.7), .clear, .clear, .black.opacity(0.3)],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                }
            }
            
            // 2. Capa de Contenido (UI)
            HStack(alignment: .bottom, spacing: 0) {
                // Información inferior (Nombre y Caption)
                VStack(alignment: .leading, spacing: 12) {
                    Text("@\(post.studentName.replacingOccurrences(of: " ", with: "").lowercased())")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text(post.caption)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    
                    HStack(spacing: 6) {
                        Image(systemName: "music.note")
                        Text("Sonido original - \(post.studentName)")
                            .font(.caption)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                }
                .padding(.leading, 16)
                .padding(.bottom, 25) // Espacio para estar cómodo sobre el TabView
                
                Spacer()
                
                // Botones laterales de interacción
                VStack(spacing: 22) {
                    // Avatar
                    AppRemoteImage(urlString: post.userImageURL, contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white, lineWidth: 1.5))
                        .overlay(
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.pink)
                                .font(.system(size: 16))
                                .background(Circle().fill(.white))
                                .offset(y: 24)
                        )
                        .padding(.bottom, 8)
                    
                    interactionButton(icon: isLiked ? "heart.fill" : "heart.fill", color: isLiked ? .pink : .white, count: "\(likeCount)") {
                        toggleLike()
                    }
                    
                    interactionButton(icon: "ellipsis.bubble.fill", color: .white, count: "\(post.comments?.count ?? 0)") {
                        showingComments = true
                    }
                    
                    interactionButton(icon: "arrowshape.turn.up.right.fill", color: .white, count: "Share") {
                        // Compartir
                    }
                    
                    // Disco giratorio (Efecto visual)
                    ZStack {
                        Circle().fill(.black.opacity(0.8)).frame(width: 40, height: 40)
                        Image(systemName: "record.circle").foregroundStyle(.white.opacity(0.6))
                    }
                }
                .padding(.trailing, 12)
                .padding(.bottom, 25) // Alineado con el texto
            }
        }
        .onAppear {
            likeCount = post.likes
        }
        .sheet(isPresented: $showingComments) {
            CommentsSheet(post: post)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
    
    private func interactionButton(icon: String, color: Color, count: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundStyle(color)
                Text(count)
                    .font(.caption.bold())
                    .foregroundStyle(.white)
            }
        }
    }
    
    private func toggleLike() {
        isLiked.toggle()
        let change = isLiked ? 1 : -1
        likeCount += change
        post.likes = max(0, post.likes + change)
        try? modelContext.save()
    }
}

// MARK: - CommentsSheet (Sin cambios significativos, solo limpieza)

struct CommentsSheet: View {
    let post: CommunityPost
    @Environment(\.modelContext) var modelContext
    @AppStorage("userName") private var userName = AppConstants.defaultUserName
    @State private var newComment = ""
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text("\(post.comments?.count ?? 0) comentarios")
                    .font(.subheadline.bold())
                Spacer()
            }
            .padding()
            
            Divider()
            
            ScrollView {
                let comments = post.comments ?? []
                if !comments.isEmpty {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(comments.sorted(by: { $0.date > $1.date }), id: \.id) { comment in
                            HStack(alignment: .top, spacing: 12) {
                                AppRemoteImage(urlString: comment.userImageURL, contentMode: .fill)
                                    .frame(width: 36, height: 32)
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(comment.userName).font(.caption.bold()).foregroundStyle(.secondary)
                                    Text(comment.content).font(.subheadline)
                                    Text(comment.date, style: .relative).font(.caption2).foregroundStyle(.tertiary)
                                }
                            }
                        }
                    }
                    .padding()
                } else {
                    ContentUnavailableView("Sin comentarios", systemImage: "bubble.left", description: Text("Sé la primera en comentar."))
                        .padding(.top, 40)
                }
            }
            
            Divider()
            
            HStack(spacing: 12) {
                TextField("Añadir comentario...", text: $newComment)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Color(.systemGray6)).cornerRadius(22)
                
                Button { addComment() } label: {
                    Image(systemName: "paperplane.fill").foregroundStyle(newComment.isEmpty ? .gray : .pink)
                }
                .disabled(newComment.isEmpty)
            }
            .padding()
        }
    }
    
    private func addComment() {
        let comment = PostComment(
            userName: userName,
            userImageURL: "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200",
            content: newComment
        )
        if post.comments == nil { post.comments = [] }
        post.comments?.append(comment)
        try? modelContext.save()
        newComment = ""
    }
}

// MARK: - NewPostView (Se mantiene igual para funcionalidad)

struct NewPostView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) var modelContext
    @AppStorage("userName") private var userName = AppConstants.defaultUserName

    @State private var caption = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    ZStack {
                        if let data = selectedImageData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage).resizable().aspectRatio(contentMode: .fill).frame(height: 280).cornerRadius(16).clipped()
                        } else {
                            PhotosPicker(selection: $selectedItem, matching: .images) {
                                VStack(spacing: 12) {
                                    Image(systemName: "photo.badge.plus").font(.system(size: 40))
                                    Text("Elegir foto de tu práctica").font(.headline)
                                }
                                .frame(maxWidth: .infinity).frame(height: 280).background(Color.pink.opacity(0.05)).foregroundStyle(.pink).cornerRadius(16)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("¿Qué quieres compartir?").font(.headline)
                        TextField("Describe tu trabajo...", text: $caption, axis: .vertical)
                            .lineLimit(5...8).padding().background(Color(.systemGray6)).cornerRadius(12)
                    }

                    Button { savePost() } label: {
                        Text("Publicar ahora").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity).padding(.vertical, 16).background(selectedImageData == nil ? Color.gray : Color.pink).cornerRadius(14)
                    }
                    .disabled(selectedImageData == nil || caption.isEmpty)
                }
                .padding(20)
            }
            .navigationTitle("Compartir").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarLeading) { Button("Cerrar") { dismiss() } } }
            .onChange(of: selectedItem) { _, newItem in
                Task { if let data = try? await newItem?.loadTransferable(type: Data.self) { await MainActor.run { selectedImageData = data } } }
            }
        }
    }

    private func savePost() {
        let newPost = CommunityPost(studentName: userName, userImageURL: "https://images.unsplash.com/photo-1544005313-94ddec02648e?q=80&w=200", postImageData: selectedImageData, caption: caption, likes: 0)
        modelContext.insert(newPost)
        try? modelContext.save()
        dismiss()
    }
}
