//
//  AssignmentDetailView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct AssignmentDetailView: View {
    @EnvironmentObject private var store: PlannerStore
    @Environment(\.dismiss) private var dismiss
    let assignmentID: UUID
    @State private var editing = false
    @State private var confirmingDelete = false

    var body: some View {
        Group {
            if let item = store.assignments.first(where: { $0.id == assignmentID }) {
                List {
                    Section {
                        Text(item.title).font(.title2.bold())
                        Label(store.course(for: item.courseID)?.name ?? "Course", systemImage: "book.closed")
                        LabeledContent("Due", value: item.dueDate.formatted(date: .abbreviated, time: .omitted))
                        LabeledContent("Priority", value: item.priority.rawValue)
                        LabeledContent("Status", value: item.isComplete ? "Completed" : (item.isOverdue() ? "Overdue" : "Active"))
                    }
                    Section("Notes") {
                        Text(item.notes.isEmpty ? "No notes added." : item.notes)
                            .foregroundStyle(item.notes.isEmpty ? .secondary : .primary)
                            .textSelection(.enabled)
                    }
                    Section {
                        Button { store.toggleComplete(item) } label: { Label(item.isComplete ? "Reopen Assignment" : "Mark Complete", systemImage: "checkmark.circle") }
                        Button("Delete Assignment", role: .destructive) { confirmingDelete = true }
                    }
                }
                .toolbar { Button("Edit") { editing = true } }
                .sheet(isPresented: $editing) { AssignmentEditorView(assignment: item) }
                .confirmationDialog("Delete this assignment?", isPresented: $confirmingDelete, titleVisibility: .visible) {
                    Button("Delete", role: .destructive) {
                        if store.deleteAssignment(item) { dismiss() }
                    }
                    Button("Cancel", role: .cancel) { }
                } message: { Text("This cannot be undone.") }
            } else {
                ContentUnavailableView("Assignment Unavailable", systemImage: "doc",
                    description: Text("This assignment has been deleted."))
            }
        }
        .navigationTitle("Assignment Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
