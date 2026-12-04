//
//  Models.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import Foundation
import SwiftUI

enum CourseColor: String, Codable, CaseIterable, Identifiable {
    case indigo, blue, teal, orange, pink
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .indigo: return .indigo
        case .blue: return .blue
        case .teal: return .teal
        case .orange: return .orange
        case .pink: return .pink
        }
    }
}

struct Course: Identifiable, Codable {
    var id = UUID()
    var name: String
    var color: CourseColor = .indigo
}

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low = "Low", medium = "Medium", high = "High"
    var id: String { rawValue }
}

struct StudyAssignment: Identifiable, Codable {
    var id = UUID()
    var courseID: UUID
    var title: String
    var notes = ""
    var dueDate: Date
    var priority: Priority = .medium
    var isComplete = false

    func isOverdue(on date: Date = Date(), calendar: Calendar = .current) -> Bool {
        !isComplete && calendar.startOfDay(for: dueDate) < calendar.startOfDay(for: date)
    }
}

struct PlannerData: Codable {
    var version = 1
    var courses: [Course] = []
    var assignments: [StudyAssignment] = []
}

enum AssignmentFilter: String, CaseIterable, Identifiable {
    case active = "Active", all = "All", completed = "Completed", overdue = "Overdue"
    var id: String { rawValue }
}
