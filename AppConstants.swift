import Foundation

enum UserRole: String {
    case student
    case instructor
}

enum AppConstants {
    static let defaultRole: UserRole = .student
    static let defaultStudentName = "Marta Estudiante"
    static let defaultStudentEmail = "marta@example.com"
    static let defaultInstructorName = "Daniela Nails"
    static let defaultInstructorEmail = "daniela@academy.com"
    
    static let defaultUserName = defaultStudentName
    static let defaultUserEmail = defaultStudentEmail
    
    static func defaults(for role: UserRole) -> (name: String, email: String) {
        switch role {
        case .student:
            return (defaultStudentName, defaultStudentEmail)
        case .instructor:
            return (defaultInstructorName, defaultInstructorEmail)
        }
    }
}
