import XCTest
@testable import SophiaScriptura

final class SnapshotPruningTests: XCTestCase {
    private func generations(_ directory: URL, ext: String) throws -> Set<String> {
        Set(try FileManager.default.contentsOfDirectory(atPath: directory.path).filter {
            $0.hasSuffix("." + ext) && UUID(uuidString: String($0.dropLast(ext.count + 1))) != nil
        })
    }

    private func target(_ directory: URL, _ name: String, ext: String) throws -> String {
        let pointer = try JSONDecoder().decode(CompanionFileRepository.Pointer.self, from: Data(contentsOf: directory.appendingPathComponent(name)))
        return pointer.id.uuidString + "." + ext
    }

    func testCompanionKeepsOnlyCurrentAndPreviousGenerations() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let orphan = directory.appendingPathComponent(UUID().uuidString + ".json")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: orphan)
        let unrelated = directory.appendingPathComponent("damaged-keep.json")
        try Data("keep".utf8).write(to: unrelated)

        let repository = CompanionFileRepository(directory: directory)
        var revision = 0
        for _ in 0..<5 { revision = try await repository.save(CompanionSnapshot(), expectedRevision: revision).revision }

        let files = try generations(directory, ext: "json")
        XCTAssertEqual(files, [try target(directory, "current.json", ext: "json"), try target(directory, "previous.json", ext: "json")])
        XCTAssertTrue(FileManager.default.fileExists(atPath: unrelated.path))
        let loaded = try await repository.load()
        XCTAssertEqual(loaded.snapshot.revision, 5)
    }

    func testCompanionKeepsEverythingWhilePreservingDamage() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data().write(to: directory.appendingPathComponent("preserve-damaged"))
        let orphan = directory.appendingPathComponent(UUID().uuidString + ".json")
        try Data("old".utf8).write(to: orphan)

        let repository = CompanionFileRepository(directory: directory)
        _ = try await repository.save(CompanionSnapshot(), expectedRevision: 0)
        XCTAssertTrue(FileManager.default.fileExists(atPath: orphan.path))
    }

    func testCollectionsKeepsOnlyCurrentAndPreviousGenerationsAndBackups() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let orphan = directory.appendingPathComponent(UUID().uuidString + ".collections")
        try Data("old".utf8).write(to: orphan)
        let backup = directory.appendingPathComponent("before-plans.collections")
        try Data("backup".utf8).write(to: backup)

        let repository = CollectionsFileRepository(directory: directory)
        var revision = 0
        for _ in 0..<5 { revision = try await repository.save(CollectionsSnapshot(), expectedRevision: revision).revision }

        let files = try generations(directory, ext: "collections")
        XCTAssertEqual(files, [try target(directory, "current.json", ext: "collections"), try target(directory, "previous.json", ext: "collections")])
        XCTAssertTrue(FileManager.default.fileExists(atPath: backup.path))
        let loaded = try await repository.load()
        XCTAssertEqual(loaded.snapshot.revision, 5)
    }
}
