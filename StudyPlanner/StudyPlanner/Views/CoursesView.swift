//
//  CoursesView.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import SwiftUI

struct CoursesView: View {
    @EnvironmentObject private var store: PlannerStore
    @State private var adding = false
    @State private var editing: Course?
    @State private var deleting: Course?

    var body: some View {
        NavigationStack {
            List {
                if store.courses.isEmpty {
                    ContentUnavailableView("Your Courses Start Here", systemImage: "books.vertical",
                        description: Text("Add a course to organize your assignments."))
                    Button("Add Course") { adding = true }
                } else {
                    Section("Tap a Course to Edit") {
                        ForEach(store.courses) { course in
                            Button { editing = course } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "book.closed.fill").foregroundStyle(course.color.color)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(course.name).font(.headline).foregroundStyle(.primary)
                                        let items = store.assignments.filter { $0.courseID == course.id }
                                        Text("\(items.filter { !$0.isComplete }.count) active · \(items.count) total")
                                            .font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
                                }.padding(.vertical, 5)
                            }
                            .swipeActions {
                                Button("Delete", role: .destructive) { deleting = course }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Courses")
            .toolbar { Button { adding = true } label: { Label("Add Course", systemImage: "plus") } }
            .sheet(isPresented: $adding) { CourseEditorView() }
            .sheet(item: $editing) { CourseEditorView(course: $0) }
            .confirmationDialog("Delete course and its assignments?", isPresented: Binding(
                get: { deleting != nil }, set: { if !$0 { deleting = nil } }
            ), titleVisibility: .visible) {
                Button("Delete Course and Assignments", role: .destructive) {
                    if let deleting { store.deleteCourse(deleting) }
                    deleting = nil
                }
                Button("Cancel", role: .cancel) { deleting = nil }
            } message: {
                let count = store.assignments.filter { $0.courseID == deleting?.id }.count
                Text("This will delete \(deleting?.name ?? "this course") and \(count) assignments. This cannot be undone.")
            }
        }
    }
}
#Preview {
    CoursesView()
        .environmentObject(PlannerStore())
}
