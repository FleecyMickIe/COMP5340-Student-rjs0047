//
//  PlannerStore.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import Foundation
import Combine

@MainActor
final class PlannerStore: ObservableObject {
    @Published private(set) var data = PlannerData()
    @Published private(set) var isLoading = true
    @Published private(set) var canWrite = false
    @Published var errorMessage: String?
    @Published var feedback: String?
    private let storage: PlannerStorage

    init(storage: PlannerStorage? = nil) {
        self.storage = storage ?? PlannerStorage()
    }

    var courses: [Course] { data.courses.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending } }
    var assignments: [StudyAssignment] { data.assignments.sorted { $0.dueDate < $1.dueDate } }
    var active: [StudyAssignment] { assignments.filter { !$0.isComplete } }
    var completedCount: Int { assignments.filter(\.isComplete).count }
    var overdueCount: Int { active.filter { $0.isOverdue() }.count }

    func course(for id: UUID) -> Course? { courses.first { $0.id == id } }

    func load() {
        isLoading = true
        defer { isLoading = false }
        do {
            data = try storage.load()
            canWrite = true
            errorMessage = nil
        } catch {
            canWrite = false
            errorMessage = "Your planner could not be loaded. Existing saved data has been kept. Try loading again."
        }
    }

    private func commit(_ updated: PlannerData, message: String) -> Bool {
        guard canWrite else {
            errorMessage = "Load your saved planner before making changes."
            return false
        }
        do {
            try storage.save(updated)
            data = updated
            errorMessage = nil
            feedback = message
            return true
        } catch {
            errorMessage = "Changes could not be saved. Your previous planner has been kept. Please try again."
            return false
        }
    }

    func saveCourse(_ course: Course) -> Bool {
        var course = course
        course.name = course.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !course.name.isEmpty else {
            errorMessage = "Enter a course name."
            return false
        }
        guard !courses.contains(where: { $0.id != course.id && $0.name.caseInsensitiveCompare(course.name) == .orderedSame }) else {
            errorMessage = "A course with this name already exists."
            return false
        }
        var updated = data
        if let index = updated.courses.firstIndex(where: { $0.id == course.id }) { updated.courses[index] = course }
        else { updated.courses.append(course) }
        return commit(updated, message: "Course saved")
    }

    func deleteCourse(_ course: Course) {
        var updated = data
        updated.courses.removeAll { $0.id == course.id }
        updated.assignments.removeAll { $0.courseID == course.id }
        _ = commit(updated, message: "Course and its assignments deleted")
    }

    func saveAssignment(_ assignment: StudyAssignment) -> Bool {
        var assignment = assignment
        assignment.title = assignment.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !assignment.title.isEmpty else {
            errorMessage = "Enter an assignment title."
            return false
        }
        guard course(for: assignment.courseID) != nil else {
            errorMessage = "Choose an available course."
            return false
        }
        var updated = data
        if let index = updated.assignments.firstIndex(where: { $0.id == assignment.id }) { updated.assignments[index] = assignment }
        else { updated.assignments.append(assignment) }
        return commit(updated, message: "Assignment saved")
    }

    func toggleComplete(_ assignment: StudyAssignment) {
        var updated = assignment
        updated.isComplete.toggle()
        _ = saveAssignment(updated)
        if errorMessage == nil { feedback = updated.isComplete ? "Assignment completed" : "Assignment reopened" }
    }

    @discardableResult
    func deleteAssignment(_ assignment: StudyAssignment) -> Bool {
        var updated = data
        updated.assignments.removeAll { $0.id == assignment.id }
        return commit(updated, message: "Assignment deleted")
    }

    func addDemoData() {
        guard data.courses.isEmpty, data.assignments.isEmpty else { return }
        let cs = Course(name: "Computer Science", color: .indigo)
        let math = Course(name: "Mathematics", color: .teal)
        let today = Calendar.current.startOfDay(for: Date())
        func day(_ offset: Int) -> Date { Calendar.current.date(byAdding: .day, value: offset, to: today)! }
        var sample = PlannerData()
        sample.courses = [cs, math]
        sample.assignments = [
            StudyAssignment(courseID: cs.id, title: "Finish mobile app demo", notes: "Record adding, editing, completing, and reopening an assignment.", dueDate: day(0), priority: .high),
            StudyAssignment(courseID: math.id, title: "Review practice problems", notes: "Try problems 1–5 before checking the answers.", dueDate: day(2)),
            StudyAssignment(courseID: cs.id, title: "Read networking chapter", dueDate: day(-1), priority: .low),
            StudyAssignment(courseID: math.id, title: "Submit quiz", dueDate: day(-2), isComplete: true)
        ]
        _ = commit(sample, message: "Sample planner added")
    }
}
