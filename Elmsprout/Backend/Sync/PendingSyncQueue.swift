//
//  PendingSyncQueue.swift
//  Elmsprout
//
//  Durable retry list for sync operations that failed (network or 5xx).
//  Stored as a JSON array in Application Support — NOT UserDefaults — because
//  some ops carry free-text user content (relapse reflections, urge notes)
//  that needs FileProtectionType.complete (encrypted while device locked).
//
//  Each op is tagged with the intended user_id. On flush we drop ops whose
//  user_id doesn't match the current session — prevents User A's queued ops
//  from writing under User B's auth after a sign-out/sign-in race.
//

import Foundation

struct PendingSync: Codable {
    /// Each case names exactly one Encodable payload type so replay() can
    /// decode the queued JSON without try-in-order guessing. Adding a new
    /// sub-case is cheaper than the silent-wrong-decode bugs that come from
    /// type-sniffing.
    enum Kind: String, Codable {
        case pushProfileFull              // ProfileRecord
        case pushProfilePlantName         // _PlantNameUpdate
        case pushProfileOnboardingPatch   // _ProfileOnboardingPatch
        case pushQuitStateFull            // QuitStateRecord
        case pushQuitStateUrges           // UrgesResistedPatch
        case pushQuitStateLastPledge      // LastPledgePatch
        case pushQuitStateRelapse         // RelapsePatch
        case pushQuitStateLineMode        // LineModeLimitPatch
        case pushOnboarding               // OnboardingAnswersRecord
        case logRelapseEvent              // RelapseEventRecord
        case logUrgeEvent                 // UrgeEventRecord
        case logMoodEvent                 // MoodEventRecord
    }

    let id: UUID                 // op id, for our own dedup
    let userId: UUID             // intended user — drop on flush if session differs
    let kind: Kind
    let payload: Data            // JSON-encoded operation body
    var attempts: Int
    let queuedAt: Date
    var nextRetryAt: Date

    init(userId: UUID, kind: Kind, payload: Data) {
        self.id = UUID()
        self.userId = userId
        self.kind = kind
        self.payload = payload
        self.attempts = 0
        self.queuedAt = .now
        self.nextRetryAt = .now
    }
}

actor PendingSyncQueue {
    static let shared = PendingSyncQueue()

    private static let maxAttempts = 5
    private static let backoffSeconds: [TimeInterval] = [1, 2, 5, 15, 60]

    private let fileURL: URL
    private var cache: [PendingSync]?

    init() {
        let fm = FileManager.default
        let dir = (try? fm.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )) ?? fm.temporaryDirectory
        self.fileURL = dir.appendingPathComponent("sync_queue.json")
    }

    // MARK: - Public API

    func enqueue(_ op: PendingSync) {
        var ops = load()
        ops.append(op)
        persist(ops)
    }

    func all() -> [PendingSync] {
        load()
    }

    func remove(id: UUID) {
        var ops = load()
        ops.removeAll { $0.id == id }
        persist(ops)
    }

    /// Drop all queued ops belonging to a user_id that isn't the current session.
    /// Called on hydrate and on every flush to prevent cross-user contamination.
    func dropOpsNotMatching(currentUserId: UUID?) {
        var ops = load()
        if let currentUserId {
            ops.removeAll { $0.userId != currentUserId }
        } else {
            ops.removeAll()
        }
        persist(ops)
    }

    /// Increment retry counter and compute next retry timestamp.
    /// Returns false if max attempts exceeded — caller should drop the op.
    func markFailed(id: UUID) -> Bool {
        var ops = load()
        guard let idx = ops.firstIndex(where: { $0.id == id }) else { return false }
        ops[idx].attempts += 1
        guard ops[idx].attempts < Self.maxAttempts else {
            ops.remove(at: idx)
            persist(ops)
            return false
        }
        let backoffIdx = min(ops[idx].attempts, Self.backoffSeconds.count - 1)
        ops[idx].nextRetryAt = Date().addingTimeInterval(Self.backoffSeconds[backoffIdx])
        persist(ops)
        return true
    }

    /// Returns ops that are ready to retry now (nextRetryAt <= now) for the
    /// current user, sorted by `queuedAt` ascending. Sort matters for partial
    /// patches (urges counter, pledge date) — an older write replaying after
    /// a newer one would clobber the newer value.
    func readyOps(currentUserId: UUID?) -> [PendingSync] {
        guard let currentUserId else { return [] }
        let now = Date.now
        return load()
            .filter { $0.userId == currentUserId && $0.nextRetryAt <= now }
            .sorted { $0.queuedAt < $1.queuedAt }
    }

    /// Nuke the queue file entirely (called on sign-out).
    func wipe() {
        cache = []
        try? FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - Storage

    private func load() -> [PendingSync] {
        if let cache { return cache }
        guard let data = try? Data(contentsOf: fileURL) else {
            cache = []
            return []
        }
        let decoded = (try? JSONDecoder().decode([PendingSync].self, from: data)) ?? []
        cache = decoded
        return decoded
    }

    private func persist(_ ops: [PendingSync]) {
        cache = ops
        guard let data = try? JSONEncoder().encode(ops) else { return }
        do {
            try data.write(to: fileURL, options: [.atomic, .completeFileProtection])
            var url = fileURL
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try? url.setResourceValues(values)
        } catch {
            // Persistence failure isn't fatal — op is still in cache and will retry next foreground.
            print("PendingSyncQueue persist failed: \(error)")
        }
    }
}
