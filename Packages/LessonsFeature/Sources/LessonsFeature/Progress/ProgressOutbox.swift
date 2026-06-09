import Foundation
import SwiftData
import Networking

@Model
public final class ProgressPendingItem {
    @Attribute(.unique) public var id: UUID
    public var cmsCourseId: String
    public var cmsLessonId: String
    public var completed: Bool?
    public var lastPositionSeconds: Int?
    public var progressPercent: Double?
    public var createdAt: Date

    public init(upsert: ProgressUpsert) {
        self.id = UUID()
        self.cmsCourseId = upsert.cmsCourseId
        self.cmsLessonId = upsert.cmsLessonId
        self.completed = upsert.completed
        self.lastPositionSeconds = upsert.lastPositionSeconds
        self.progressPercent = upsert.progressPercent
        self.createdAt = .now
    }

    public var toUpsert: ProgressUpsert {
        ProgressUpsert(cmsCourseId: cmsCourseId, cmsLessonId: cmsLessonId,
                       completed: completed, lastPositionSeconds: lastPositionSeconds,
                       progressPercent: progressPercent)
    }
}

@MainActor
public final class ProgressOutbox {
    private let container: ModelContainer
    private let service: LessonServicing

    public init(container: ModelContainer, service: LessonServicing) {
        self.container = container
        self.service = service
    }

    public func enqueue(_ upsert: ProgressUpsert) {
        let ctx = ModelContext(container)
        ctx.insert(ProgressPendingItem(upsert: upsert))
        try? ctx.save()
    }

    public func pendingCount() -> Int {
        let ctx = ModelContext(container)
        let descriptor = FetchDescriptor<ProgressPendingItem>()
        return (try? ctx.fetch(descriptor).count) ?? 0
    }

    public func drain() async {
        let ctx = ModelContext(container)
        let descriptor = FetchDescriptor<ProgressPendingItem>(sortBy: [SortDescriptor(\.createdAt)])
        guard let items = try? ctx.fetch(descriptor) else { return }
        for item in items {
            do {
                try await service.upsertProgress(item.toUpsert)
                ctx.delete(item)
                try? ctx.save()
            } catch {
                // leave queued, try again later
                break
            }
        }
    }
}
