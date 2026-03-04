//
//  AcademyModels.swift
//  Art academy
//
//  Created by duverney muriel on 28/2/26.
//

import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID = UUID()
    var name: String
    var iconName: String
    @Relationship(deleteRule: .cascade, inverse: \Course.category)
    var courses: [Course]? = []
    
    init(name: String, iconName: String) {
        self.name = name
        self.iconName = iconName
    }
}

@Model
final class Course {
    var id: UUID = UUID()
    var title: String
    var instructor: String
    var academyName: String?
    var descriptionText: String
    var imageURL: String
    var thumbnailURL: String?
    var thumbnailData: Data?
    var duration: String
    var level: String
    var price: Double?
    var sales: Int?
    var rating: Double = 4.5
    var reviewCount: Int = Int.random(in: 10...500)
    var isEnrolled: Bool = false
    var isFavorite: Bool = false
    var category: Category?
    @Relationship(deleteRule: .cascade, inverse: \Lesson.course)
    var lessons: [Lesson]? = []
    @Relationship(deleteRule: .cascade, inverse: \CourseGalleryImage.course)
    var galleryImages: [CourseGalleryImage]? = []
    @Relationship(deleteRule: .cascade, inverse: \Exam.course)
    var exams: [Exam]? = []
    
    init(title: String, instructor: String, descriptionText: String, imageURL: String, thumbnailURL: String? = nil, thumbnailData: Data? = nil, duration: String, level: String, price: Double? = 49.99, sales: Int? = 0, isEnrolled: Bool = false, isFavorite: Bool = false) {
        self.title = title
        self.instructor = instructor
        self.descriptionText = descriptionText
        self.imageURL = imageURL
        self.thumbnailURL = thumbnailURL
        self.thumbnailData = thumbnailData
        self.duration = duration
        self.level = level
        self.price = price
        self.sales = sales
        self.isEnrolled = isEnrolled
        self.isFavorite = isFavorite
    }
}

@Model
final class CourseGalleryImage {
    var id: UUID = UUID()
    var imageData: Data
    var orderIndex: Int
    var course: Course?
    
    init(imageData: Data, orderIndex: Int) {
        self.imageData = imageData
        self.orderIndex = orderIndex
    }
}

@Model
final class Exam {
    var id: UUID = UUID()
    var title: String
    var passingScore: Int = 70
    var timeLimitMinutes: Int = 20
    var isPublished: Bool = true
    var course: Course?
    @Relationship(deleteRule: .cascade, inverse: \ExamQuestion.exam)
    var questions: [ExamQuestion]? = []
    
    init(title: String, passingScore: Int = 70, timeLimitMinutes: Int = 20, isPublished: Bool = true) {
        self.title = title
        self.passingScore = passingScore
        self.timeLimitMinutes = timeLimitMinutes
        self.isPublished = isPublished
    }
}

@Model
final class ExamQuestion {
    var id: UUID = UUID()
    var prompt: String
    var optionA: String
    var optionB: String
    var optionC: String
    var optionD: String
    var correctOptionIndex: Int
    var exam: Exam?
    
    init(prompt: String, optionA: String, optionB: String, optionC: String, optionD: String, correctOptionIndex: Int) {
        self.prompt = prompt
        self.optionA = optionA
        self.optionB = optionB
        self.optionC = optionC
        self.optionD = optionD
        self.correctOptionIndex = correctOptionIndex
    }
    
    var options: [String] { [optionA, optionB, optionC, optionD] }
}

@Model
final class ExamAttempt {
    var id: UUID = UUID()
    var examId: UUID
    var examTitle: String
    var courseTitle: String
    var studentName: String
    var score: Int
    var totalQuestions: Int
    var passed: Bool
    var submittedAt: Date = Date()
    
    init(examId: UUID, examTitle: String, courseTitle: String, studentName: String, score: Int, totalQuestions: Int, passed: Bool) {
        self.examId = examId
        self.examTitle = examTitle
        self.courseTitle = courseTitle
        self.studentName = studentName
        self.score = score
        self.totalQuestions = totalQuestions
        self.passed = passed
    }
}

@Model
final class ExamAccess {
    var id: UUID = UUID()
    var examId: UUID
    var studentName: String
    var extraAttemptsGranted: Int = 0
    
    init(examId: UUID, studentName: String, extraAttemptsGranted: Int = 0) {
        self.examId = examId
        self.studentName = studentName
        self.extraAttemptsGranted = extraAttemptsGranted
    }
}

@Model
final class CourseBoardEntry {
    var id: UUID = UUID()
    var courseId: UUID
    var courseTitle: String
    var authorName: String
    var entryType: String // "duda" | "nota"
    var message: String
    var createdAt: Date = Date()
    
    init(courseId: UUID, courseTitle: String, authorName: String, entryType: String, message: String) {
        self.courseId = courseId
        self.courseTitle = courseTitle
        self.authorName = authorName
        self.entryType = entryType
        self.message = message
    }
}

@Model
final class Lesson {
    var id: UUID = UUID()
    var title: String
    var content: String
    var videoURL: String
    var thumbnailURL: String?
    var duration: String
    var isCompleted: Bool = false
    var userNotes: String = "" // NUEVO: Apuntes persistentes de la alumna
    var pdfData: Data?
    var pdfName: String?
    var course: Course?
    
    init(title: String, content: String, videoURL: String, thumbnailURL: String? = nil, duration: String, isCompleted: Bool = false, userNotes: String = "", pdfData: Data? = nil, pdfName: String? = nil) {
        self.title = title
        self.content = content
        self.videoURL = videoURL
        self.thumbnailURL = thumbnailURL
        self.duration = duration
        self.isCompleted = isCompleted
        self.userNotes = userNotes
        self.pdfData = pdfData
        self.pdfName = pdfName
    }
}

@Model
final class CommunityPost {
    var id: UUID = UUID()
    var studentName: String
    var userImageURL: String
    var postImageData: Data?
    var postImageURL: String?
    var caption: String
    var likes: Int = 0
    var date: Date = Date()
    @Relationship(deleteRule: .cascade, inverse: \PostComment.post)
    var comments: [PostComment]? = []
    
    init(studentName: String, userImageURL: String, postImageData: Data? = nil, postImageURL: String? = nil, caption: String, likes: Int = 0) {
        self.studentName = studentName
        self.userImageURL = userImageURL
        self.postImageData = postImageData
        self.postImageURL = postImageURL
        self.caption = caption
        self.likes = likes
    }
}

@Model
final class PostComment {
    var id: UUID = UUID()
    var post: CommunityPost?
    var userName: String
    var userImageURL: String
    var content: String
    var date: Date = Date()
    
    init(userName: String, userImageURL: String, content: String) {
        self.userName = userName
        self.userImageURL = userImageURL
        self.content = content
    }
}

@Model
final class Transaction {
    var id: UUID = UUID()
    var courseId: UUID
    var studentName: String
    var instructorName: String
    var totalAmount: Double
    var platformFee: Double
    var instructorEarnings: Double
    var date: Date = Date()
    
    init(courseId: UUID, studentName: String, instructorName: String, totalAmount: Double, feePercentage: Double = 0.20) {
        self.courseId = courseId
        self.studentName = studentName
        self.instructorName = instructorName
        self.totalAmount = totalAmount
        self.platformFee = totalAmount * feePercentage
        self.instructorEarnings = totalAmount - (totalAmount * feePercentage)
    }
}

@Model
final class Certificate {
    var id: UUID = UUID()
    var courseTitle: String
    var studentName: String
    var issueDate: Date = Date()
    var verificationCode: String
    
    init(courseTitle: String, studentName: String) {
        self.courseTitle = courseTitle
        self.studentName = studentName
        self.verificationCode = "CERT-\(UUID().uuidString.prefix(8).uppercased())"
    }
}
