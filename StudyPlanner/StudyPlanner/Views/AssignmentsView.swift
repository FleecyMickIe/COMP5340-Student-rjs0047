//
//  AssignmentsView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct AssignmentsView: View {
    @EnvironmentObject private var store: PlannerStore
    @State private var query = ""
    @State private var filter: AssignmentFilter = .active
    @State private var courseID: UUID?
    @State private var addingAssignment = false

    private var matches: [StudyAssignment] {
        store.assignments.filter { item in
            let statusMatches: Bool
            switch filter {
            case .active: statusMatches = !item.isComplete
            case .all: statusMatches = true
            case .completed: statusMatches = item.isComplete
            case .overdue: statusMatches = item.isOverdue()
            }
            let search = query.trimmingCharacters(in: .whitespacesAndNewlines)
            return statusMatches && (courseID == nil || item.courseID == courseID)
                && (search.isEmpty || item.title.localizedCaseInsensitiveContains(search)
                    || item.notes.localizedCaseInsensitiveContains(search)
                    || (store.course(for: item.courseID)?.name.localizedCaseInsensitiveContains(search) ?? false))
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Status", selection: $filter) {
                        ForEach(AssignmentFilter.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Course", selection: $courseID) {
                        Text("All Courses").tag(Optional<UUID>.none)
                        ForEach(store.courses) { Text($0.name).tag(Optional($0.id)) }
                    }
                    Text("\(matches.count) shown · \(store.assignments.count) saved")
                        .font(.caption).foregroundStyle(.secondary)
                }
                if store.courses.isEmpty {
                    ContentUnavailableView("Add a Course First", systemImage: "books.vertical",
                        description: Text("Open the Courses tab to add your first course."))
                } else if matches.isEmpty {
                    ContentUnavailableView("No Matching Assignments", systemImage: "checklist",
                        description: Text("Add an assignment or change the search and filters."))
                    Button("Clear Search and Filters") { query = ""; filter = .all; courseID = nil }
                } else {
                    Section("Assignments · Earliest Due First") {
                        ForEach(matches) { assignment in
                            NavigationLink { AssignmentDetailView(assignmentID: assignment.id) } label: { AssignmentRow(assignment: assignment) }
                            .swipeActions(edge: .leading) {
                                Button { store.toggleComplete(assignment) } label: { Label(assignment.isComplete ? "Reopen" : "Complete", systemImage: "checkmark") }
                                .tint(assignment.isComplete ? .orange : .green)
                            }
                        }
                    }
                }
            }
            .searchable(text: $query, prompt: "Search titles, notes, or courses")
            .navigationTitle("Assignments")
            .toolbar {
                Button { addingAssignment = true } label: { Label("Add Assignment", systemImage: "plus") }
                    .disabled(store.courses.isEmpty)
            }
            .sheet(isPresented: $addingAssignment) { AssignmentEditorView() }
            .onChange(of: store.courses.map(\.id)) { _, ids in
                if let courseID, !ids.contains(courseID) { self.courseID = nil }
            }
        }
    }
}
#Preview {
    AssignmentsView()
        .environmentObject(PlannerStore())
}
