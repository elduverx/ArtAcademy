//
//  Art_academyApp.swift
//  Art academy
//
//  Created by duverney muriel on 28/2/26.
//

import SwiftUI
import SwiftData

@main
struct Art_academyApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Category.self,
            Course.self,
            Lesson.self,
            CourseGalleryImage.self,
            Exam.self,
            ExamQuestion.self,
            ExamAttempt.self,
            ExamAccess.self,
            CourseBoardEntry.self,
            CommunityPost.self,
            Transaction.self,
            Certificate.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @State private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .modelContainer(sharedModelContainer)
        .environment(authManager)
    }
}
