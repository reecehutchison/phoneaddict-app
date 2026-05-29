//
//  SyncService.swift
//  Elmsprout
//
//  All read/write traffic to Supabase lives here. Public surface:
//    - hydrate(...)            // new-device first signin
//    - pushProfile(...)        // first signin / plant name / timezone
//    - upsertQuitState(...)    // onboarding complete (initial full row)
//    - patchQuitState(...)     // partial updates (urges / pledge / relapse / line mode)
//    - pushOnboarding(...)     // onboarding complete / reasons or intentions edit
//    - updatePlantName(...)    // plant naming sheet
//    - logRelapseEvent(...)    // relapse confirm
//    - logUrgeEvent(...)       // panic resolved / take-a-pause bail
//    - logMoodEvent(...)       // daily mood
//    - flushPending()          // foreground retry of failed ops
//    - deleteMyAccount()       // GDPR right-to-erasure
//
//  Pattern: every public method tries the network push once. On failure the
//  exact payload + an explicit Kind tag get queued so replay() knows which
//  concrete Encodable type to decode back. UI never waits on these calls.
//

import Foundation
import Supabase

actor SyncService {
    static let shared = SyncService()

    private var client: SupabaseClient { SupabaseManager.shared }

    // MARK: - Profile

    func pushProfile(_ record: ProfileRecord) async {
        await tryPushOrQueue(.pushProfileFull, payload: record) {
            _ = try await self.client.from("profiles")
                .update(record)
                .eq("id", value: try await self.currentUserId())
                .execute()
        }
    }

    func updatePlantName(_ name: String) async {
        let body = _PlantNameUpdate(plant_name: name)
        await tryPushOrQueue(.pushProfilePlantName, payload: body) {
            _ = try await self.client.from("profiles")
                .update(body)
                .eq("id", value: try await self.currentUserId())
                .execute()
        }
    }

    // MARK: - Quit state

    func upsertQuitState(_ record: QuitStateRecord) async {
        await tryPushOrQueue(.pushQuitStateFull, payload: record) {
            _ = try await self.client.from("quit_state")
                .upsert(record, onConflict: "user_id")
                .execute()
        }
    }

    /// Partial update — caller picks the matching Kind so replay decodes correctly.
    func patchQuitState(_ patch: UrgesResistedPatch) async {
        await tryPushOrQueue(.pushQuitStateUrges, payload: patch) {
            _ = try await self.client.from("quit_state")
                .update(patch)
                .eq("user_id", value: try await self.currentUserId())
                .execute()
        }
    }

    func patchQuitState(_ patch: LastPledgePatch) async {
        await tryPushOrQueue(.pushQuitStateLastPledge, payload: patch) {
            _ = try await self.client.from("quit_state")
                .update(patch)
                .eq("user_id", value: try await self.currentUserId())
                .execute()
        }
    }

    func patchQuitState(_ patch: RelapsePatch) async {
        await tryPushOrQueue(.pushQuitStateRelapse, payload: patch) {
            _ = try await self.client.from("quit_state")
                .update(patch)
                .eq("user_id", value: try await self.currentUserId())
                .execute()
        }
    }

    func patchQuitState(_ patch: LineModeLimitPatch) async {
        await tryPushOrQueue(.pushQuitStateLineMode, payload: patch) {
            _ = try await self.client.from("quit_state")
                .update(patch)
                .eq("user_id", value: try await self.currentUserId())
                .execute()
        }
    }

    // MARK: - Onboarding answers

    func pushOnboarding(_ answers: OnboardingAnswers) async {
        let record = OnboardingAnswersRecord(from: answers)
        await tryPushOrQueue(.pushOnboarding, payload: record) {
            _ = try await self.client.from("onboarding_answers")
                .upsert(record, onConflict: "user_id")
                .execute()
        }

        // Also push plant_name + pledge_name + completion timestamp to profile.
        let profilePatch = _ProfileOnboardingPatch(
            plant_name: answers.plantName.isEmpty ? nil : answers.plantName,
            pledge_name: answers.pledgeName.isEmpty ? nil : answers.pledgeName,
            onboarding_completed_at: .now
        )
        await tryPushOrQueue(.pushProfileOnboardingPatch, payload: profilePatch) {
            _ = try await self.client.from("profiles")
                .update(profilePatch)
                .eq("id", value: try await self.currentUserId())
                .execute()
        }
    }

    // MARK: - Event logs (idempotent upsert with ignoreDuplicates)

    func logRelapseEvent(_ event: RelapseEvent) async {
        let record = RelapseEventRecord(from: event)
        await tryPushOrQueue(.logRelapseEvent, payload: record) {
            _ = try await self.client.from("relapse_events")
                .upsert(record, onConflict: "id", ignoreDuplicates: true)
                .execute()
        }
    }

    func logUrgeEvent(_ event: UrgeEvent) async {
        let record = UrgeEventRecord(from: event)
        await tryPushOrQueue(.logUrgeEvent, payload: record) {
            _ = try await self.client.from("urge_events")
                .upsert(record, onConflict: "id", ignoreDuplicates: true)
                .execute()
        }
    }

    func logMoodEvent(_ event: MoodEvent) async {
        let record = MoodEventRecord(from: event)
        await tryPushOrQueue(.logMoodEvent, payload: record) {
            _ = try await self.client.from("mood_events")
                .upsert(record, onConflict: "id", ignoreDuplicates: true)
                .execute()
        }
    }

    // MARK: - Hydration

    enum HydrateResult {
        case brandNew
        case existing(HydratedSnapshot)
    }

    struct HydratedSnapshot {
        let profile: ProfileRecord
        let quitState: QuitStateRecord
        let onboarding: OnboardingAnswersRecord
        let relapses: [RelapseEvent]
        let urges: [UrgeEvent]
        let moods: [MoodEvent]
    }

    func hydrate() async throws -> HydrateResult {
        let uid = try await currentUserId()

        // Drop any queued ops from a previous user before we mix data.
        await PendingSyncQueue.shared.dropOpsNotMatching(currentUserId: uid)

        async let profile = fetchProfile(uid: uid)
        async let quitState = fetchQuitState(uid: uid)
        async let onboarding = fetchOnboarding(uid: uid)
        async let relapses = fetchRelapses(uid: uid)
        async let urges = fetchUrges(uid: uid)
        async let moods = fetchMoods(uid: uid)

        let p = try await profile
        let q = try await quitState
        let o = try await onboarding

        guard let o else { return .brandNew }

        let qs = q ?? QuitStateRecord(
            quitStartDate: .now,
            lineMode: "hard",
            goal: nil,
            dailyLimitMinutes: nil,
            dailyScrollMinutes: nil,
            urgesResisted: 0,
            relapseCount: 0,
            lastRelapseDate: nil,
            lastRelapseStreakDays: nil,
            lastPledgeDate: nil,
            pledgeSignedDate: nil,
            pledgeStreakDays: 0,
            trialStartedAt: nil
        )

        let snap = HydratedSnapshot(
            profile: p ?? ProfileRecord(
                id: uid, appleEmail: nil, displayName: nil,
                pledgeName: nil, plantName: nil, plantSpecies: "tree",
                timezone: nil, onboardingCompletedAt: nil
            ),
            quitState: qs,
            onboarding: o,
            relapses: try await relapses,
            urges: try await urges,
            moods: try await moods
        )
        return .existing(snap)
    }

    // MARK: - Pending queue flush

    func flushPending() async {
        // Distinguish "no session at all" from "session momentarily
        // unreadable" (token refresh race). The first is a real signout
        // signal and should drop queued ops; the second should leave the
        // queue alone for the next foreground.
        let session = try? await client.auth.session
        guard let session else {
            // No session — could be signed out OR transient. If we can't
            // tell, leave the queue alone. A real signout already calls
            // PendingSyncQueue.wipe() explicitly via AuthState.signOut().
            return
        }
        let uid = session.user.id
        await PendingSyncQueue.shared.dropOpsNotMatching(currentUserId: uid)

        let ops = await PendingSyncQueue.shared.readyOps(currentUserId: uid)
        for op in ops {
            await replay(op)
        }
    }

    // MARK: - Account deletion

    func deleteMyAccount() async throws {
        try await client.rpc("delete_my_account").execute()
    }

    // MARK: - Fetch helpers

    private func fetchProfile(uid: UUID) async throws -> ProfileRecord? {
        let rows: [ProfileRecord] = try await client.from("profiles")
            .select()
            .eq("id", value: uid)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    private func fetchQuitState(uid: UUID) async throws -> QuitStateRecord? {
        let rows: [QuitStateRecord] = try await client.from("quit_state")
            .select()
            .eq("user_id", value: uid)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    private func fetchOnboarding(uid: UUID) async throws -> OnboardingAnswersRecord? {
        let rows: [OnboardingAnswersRecord] = try await client.from("onboarding_answers")
            .select()
            .eq("user_id", value: uid)
            .limit(1)
            .execute()
            .value
        return rows.first
    }

    private func fetchRelapses(uid: UUID) async throws -> [RelapseEvent] {
        let rows: [RelapseEventRecord] = try await client.from("relapse_events")
            .select()
            .eq("user_id", value: uid)
            .order("occurred_at", ascending: false)
            .limit(100)
            .execute()
            .value
        return rows.map { $0.toRelapseEvent() }
    }

    private func fetchUrges(uid: UUID) async throws -> [UrgeEvent] {
        let rows: [UrgeEventRecord] = try await client.from("urge_events")
            .select()
            .eq("user_id", value: uid)
            .order("logged_at", ascending: false)
            .limit(100)
            .execute()
            .value
        return rows.map { $0.toUrgeEvent() }
    }

    private func fetchMoods(uid: UUID) async throws -> [MoodEvent] {
        let rows: [MoodEventRecord] = try await client.from("mood_events")
            .select()
            .eq("user_id", value: uid)
            .order("logged_at", ascending: false)
            .limit(100)
            .execute()
            .value
        return rows.map { $0.toMoodEvent() }
    }

    // MARK: - Push or queue

    private func tryPushOrQueue<P: Encodable & Sendable>(
        _ kind: PendingSync.Kind,
        payload: P,
        push: () async throws -> Void
    ) async {
        guard let uid = try? await currentUserId() else {
            return
        }

        do {
            try await push()
        } catch {
            switch SyncErrorClassifier.classify(error) {
            case .drop:
                print("SyncService dropping op (\(kind.rawValue)): \(error)")
            case .requireAuth, .retry:
                if let data = try? JSONEncoder().encode(payload) {
                    let op = PendingSync(userId: uid, kind: kind, payload: data)
                    await PendingSyncQueue.shared.enqueue(op)
                }
            }
        }
    }

    /// Decode the queued payload back to its exact known type per Kind, then re-push.
    private func replay(_ op: PendingSync) async {
        do {
            switch op.kind {
            case .pushProfileFull:
                let body = try JSONDecoder().decode(ProfileRecord.self, from: op.payload)
                _ = try await client.from("profiles")
                    .update(body).eq("id", value: op.userId).execute()
            case .pushProfilePlantName:
                let body = try JSONDecoder().decode(_PlantNameUpdate.self, from: op.payload)
                _ = try await client.from("profiles")
                    .update(body).eq("id", value: op.userId).execute()
            case .pushProfileOnboardingPatch:
                let body = try JSONDecoder().decode(_ProfileOnboardingPatch.self, from: op.payload)
                _ = try await client.from("profiles")
                    .update(body).eq("id", value: op.userId).execute()
            case .pushQuitStateFull:
                let body = try JSONDecoder().decode(QuitStateRecord.self, from: op.payload)
                _ = try await client.from("quit_state")
                    .upsert(body, onConflict: "user_id").execute()
            case .pushQuitStateUrges:
                let body = try JSONDecoder().decode(UrgesResistedPatch.self, from: op.payload)
                _ = try await client.from("quit_state")
                    .update(body).eq("user_id", value: op.userId).execute()
            case .pushQuitStateLastPledge:
                let body = try JSONDecoder().decode(LastPledgePatch.self, from: op.payload)
                _ = try await client.from("quit_state")
                    .update(body).eq("user_id", value: op.userId).execute()
            case .pushQuitStateRelapse:
                let body = try JSONDecoder().decode(RelapsePatch.self, from: op.payload)
                _ = try await client.from("quit_state")
                    .update(body).eq("user_id", value: op.userId).execute()
            case .pushQuitStateLineMode:
                let body = try JSONDecoder().decode(LineModeLimitPatch.self, from: op.payload)
                _ = try await client.from("quit_state")
                    .update(body).eq("user_id", value: op.userId).execute()
            case .pushOnboarding:
                let body = try JSONDecoder().decode(OnboardingAnswersRecord.self, from: op.payload)
                _ = try await client.from("onboarding_answers")
                    .upsert(body, onConflict: "user_id").execute()
            case .logRelapseEvent:
                let body = try JSONDecoder().decode(RelapseEventRecord.self, from: op.payload)
                _ = try await client.from("relapse_events")
                    .upsert(body, onConflict: "id", ignoreDuplicates: true).execute()
            case .logUrgeEvent:
                let body = try JSONDecoder().decode(UrgeEventRecord.self, from: op.payload)
                _ = try await client.from("urge_events")
                    .upsert(body, onConflict: "id", ignoreDuplicates: true).execute()
            case .logMoodEvent:
                let body = try JSONDecoder().decode(MoodEventRecord.self, from: op.payload)
                _ = try await client.from("mood_events")
                    .upsert(body, onConflict: "id", ignoreDuplicates: true).execute()
            }
            await PendingSyncQueue.shared.remove(id: op.id)
        } catch {
            switch SyncErrorClassifier.classify(error) {
            case .drop:
                await PendingSyncQueue.shared.remove(id: op.id)
            case .requireAuth:
                // SDK may be mid-token-refresh — keep the op and let the
                // foreground/backoff machinery retry. markFailed bumps the
                // attempt counter so a permanently-revoked session still
                // drops the op after the cap (5 attempts).
                _ = await PendingSyncQueue.shared.markFailed(id: op.id)
            case .retry:
                _ = await PendingSyncQueue.shared.markFailed(id: op.id)
            }
        }
    }

    // MARK: - Auth helper

    private func currentUserId() async throws -> UUID {
        try await client.auth.user().id
    }
}

// MARK: - Patch payloads (file-private)

/// `_` prefix marks file-internal payload shapes. Snake-cased property names so
/// the default Codable synthesis produces the JSON column names directly.
private struct _PlantNameUpdate: Codable {
    let plant_name: String
}

private struct _ProfileOnboardingPatch: Codable {
    let plant_name: String?
    let pledge_name: String?
    let onboarding_completed_at: Date
}
