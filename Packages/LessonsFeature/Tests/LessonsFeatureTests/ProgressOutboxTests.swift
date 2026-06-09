import XCTest
import SwiftData
@testable import LessonsFeature
import Networking

final class ProgressOutboxTests: XCTestCase {
    @MainActor
    func testEnqueueAndDrain() async throws {
        let container = try ModelContainer(for: ProgressPendingItem.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let mock = MockAPIClient()
        let service = LessonService(api: mock)
        let outbox = ProgressOutbox(container: container, service: service)
        outbox.enqueue(ProgressUpsert(cmsCourseId: "c1", cmsLessonId: "l1", completed: false, lastPositionSeconds: 30, progressPercent: 10))
        let count = outbox.pendingCount()
        XCTAssertEqual(count, 1)
        await outbox.drain()
        let after = outbox.pendingCount()
        XCTAssertEqual(after, 0)
    }
}
