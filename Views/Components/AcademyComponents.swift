import SwiftUI
import UIKit

struct CircularProgressView: View {
    let progress: Double
    var body: some View {
        ZStack {
            Circle().stroke(Color.gray.opacity(0.1), lineWidth: 4)
            Circle().trim(from: 0, to: progress).stroke(Color.pink, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct CourseCard: View {
    let course: Course
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                if let data = course.thumbnailData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    AppRemoteImage(urlString: course.thumbnailURL, contentMode: .fill)
                }
            }
            .frame(width: 240, height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(course.category?.name ?? "ESPECIALIDAD").font(.caption.bold()).foregroundStyle(.pink).textCase(.uppercase)
                Text(course.title).font(.headline).lineLimit(1).foregroundStyle(.primary)
                
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").foregroundStyle(.yellow)
                    Text(String(format: "%.1f", course.rating)).font(.caption.bold())
                    Text("(\(course.reviewCount))").font(.caption).foregroundStyle(.secondary)
                }
                
                Text(course.instructor).font(.subheadline).foregroundStyle(.secondary)
            }
            .frame(width: 240, alignment: .leading)
        }
    }
}

struct AppRemoteImage: View {
    let urlString: String?
    var contentMode: ContentMode = .fill
    var cornerRadius: CGFloat = 0
    @State private var didTimeout = false
    
    var body: some View {
        Group {
            if let resolvedURL = resolvedURL, !didTimeout {
                AsyncImage(url: resolvedURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: contentMode)
                    case .empty:
                        placeholder
                    case .failure:
                        fallback
                    @unknown default:
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: urlString) {
            didTimeout = false
            guard resolvedURL != nil else { return }
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            if !Task.isCancelled {
                didTimeout = true
            }
        }
    }
    
    private var resolvedURL: URL? {
        guard let urlString, !urlString.isEmpty else { return nil }
        return URL(string: urlString)
    }
    
    private var placeholder: some View {
        ZStack {
            Color.gray.opacity(0.12)
            Image(systemName: "photo")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }
    
    private var fallback: some View {
        ZStack {
            Color.gray.opacity(0.10)
            Image(systemName: "photo.badge.exclamationmark")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
    }
}

extension View {
    func dismissKeyboardOnTap() -> some View {
        simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
            }
        )
    }
}
