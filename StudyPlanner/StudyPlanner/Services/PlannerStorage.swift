//
//  PlannerStorage.swift
//  StudyPlanner
//
//  Created by Ryan Smith on 12/3/26.
//

import Foundation

struct PlannerStorage {
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = fileURL ?? documents.appendingPathComponent("StudyPlanner.json")
    }

    func load() throws -> PlannerData {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return PlannerData() }
        let data = try JSONDecoder().decode(PlannerData.self, from: Data(contentsOf: fileURL))
        guard data.version == 1,
              Set(data.courses.map(\.id)).count == data.courses.count,
              Set(data.assignments.map(\.id)).count == data.assignments.count,
              data.assignments.allSatisfy({ item in data.courses.contains { $0.id == item.courseID } }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return data
    }

    func save(_ data: PlannerData) throws {
        let bytes = try JSONEncoder().encode(data)
        try bytes.write(to: fileURL, options: .atomic)
    }
}
