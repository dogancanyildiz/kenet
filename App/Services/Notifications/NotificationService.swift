import Foundation
import Observation
import VaultFormat
import VaultIndex

/// A single scheduling writer: canceled debounce tasks never cancel an in-flight center operation.
@MainActor @Observable
final class NotificationService {
    private(set) var authorization = NotificationAuthorization.notDetermined
    private(set) var pending: [NotificationRequest] = []
    private(set) var isRequesting = false
    private(set) var isPlanning = false
    private(set) var errorText: String?
    private(set) var navigationRequest: NotificationNavigationRequest?
    var preferences: NotificationPreferences {
        didSet {
            guard preferences != oldValue else { return }
            preferences.persist(in: defaults)
            if preferences.hideContent && !oldValue.hideContent {
                Task { await center.removeAllDeliveredNotifications() }
            }
            queueReplan(after: .zero)
        }
    }
    @ObservationIgnored var canLeavePage: () -> Bool = { true }
    @ObservationIgnored private let center: any NotificationScheduling
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let timeZone: () -> TimeZone
    @ObservationIgnored private let debounce: Duration
    @ObservationIgnored private var cadencePeople: (CalendarDate) async -> [CadenceReminderPerson]? = { _ in [] }
    /// Tasks and written days of the planned week; nil stands for a failed read. Without a store
    /// the week is empty, as an empty vault's.
    @ObservationIgnored private var vaultDays: (CalendarDate, CalendarDate) async -> NotificationVaultDays? = { _, _ in
        NotificationVaultDays()
    }
    /// Daily goals and their logs on the planned days; nil stands for a failed read. Without a
    /// store there are none, as in an empty vault.
    @ObservationIgnored private var vaultGoals: (CalendarDate, CalendarDate) async -> NotificationGoals? = { _, _ in
        NotificationGoals()
    }
    @ObservationIgnored private var debounceTask: Task<Void, Never>?
    @ObservationIgnored private var source = PlanSource.loading
    @ObservationIgnored private var vaultID: String?
    /// Last vault that was open; an unreadable vault reopening as itself is not a switch.
    @ObservationIgnored private var lastOpenVaultID: String?
    /// Delivered notifications name the previous vault's tasks and people; the next plan clears them.
    @ObservationIgnored private var clearsDelivered = false
    @ObservationIgnored private var revision = 0
    @ObservationIgnored private var needsReplan = false
    @ObservationIgnored private var active = false

    init(
        center: any NotificationScheduling = SystemNotificationScheduler(), defaults: UserDefaults = .standard,
        now: @escaping () -> Date = { Date() }, timeZone: @escaping () -> TimeZone = { .current },
        debounce: Duration = .seconds(2)
    ) {
        self.center = center
        self.defaults = defaults
        self.now = now
        self.timeZone = timeZone
        self.debounce = debounce
        preferences = NotificationPreferences.read(from: defaults)
    }

    /// Attach before opening the vault, including menu-bar-only startup.
    func attach(to store: IndexStore) {
        cadencePeople = { [weak store] today in
            guard let store else { return nil }
            // A plan already under way finishes: queries answer a cancelled caller with
            // `CancellationError`, which would read as a failed read and drop people reminders.
            // Only the query is shielded, still on the main actor; the plan stays the one writer.
            return try? await Task { try await store.cadenceReminderPeople(today: today) }.value
        }
        vaultDays = { [weak store] first, last in
            guard let store else { return nil }
            // Shielded like the people read: a cancelled plan would read as a failed read.
            return try? await Task { try await store.computeNotificationDays(from: first, through: last) }.value
        }
        vaultGoals = { [weak store] first, last in
            guard let store else { return nil }
            // Shielded like the people read: a cancelled plan would read as a failed read.
            return try? await Task { try await store.computeNotificationGoals(from: first, through: last) }.value
        }
        store.onSnapshotChange = { [weak self] content, root in
            self?.update(isOpen: content != nil, vaultID: root?.path)
        }
        // A store that has not started yet reports no vault; that is not a lost one.
        guard store.vaultURL != nil || store.isVaultInaccessible else { return }
        update(isOpen: store.lastUpdated != nil, vaultID: store.vaultURL?.path)
    }

    /// Tests inject people without an open vault; nil stands for a failed read. A later `attach` replaces this.
    func useCadencePeople(_ people: [CadenceReminderPerson]?) {
        cadencePeople = { _ in people }
    }

    /// Tests inject the planned week without an open vault; nil stands for a failed read.
    func useVaultDays(_ days: NotificationVaultDays?) {
        vaultDays = { _, _ in days }
    }

    /// Tests inject the daily goals of the planned week without an open vault; nil stands for a failed read.
    func useNotificationGoals(_ goals: NotificationGoals?) {
        vaultGoals = { _, _ in goals }
    }
    func activateAutomatically(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) {
        guard AppLaunchPolicy.allowsAutomaticStart(environment: environment, arguments: arguments) else { return }
        activate()
        queueReplan(after: .zero)
    }
    private func activate() {
        guard !active else { return }
        active = true
        center.activate { [weak self] destination in self?.open(destination) }
    }
    /// `isOpen`: the vault is open and published (``IndexStore/lastUpdated`` is set). Not open with
    /// a vault means that vault is loading; a nil vault means there is none, as when access is lost.
    func update(isOpen: Bool, vaultID: String?) {
        let changedVault = self.vaultID != vaultID
        var switched = false
        if let vaultID {
            if let lastOpenVaultID, lastOpenVaultID != vaultID { switched = true }
            lastOpenVaultID = vaultID
        }
        if switched { clearsDelivered = true }
        if isOpen {
            source = .open
        } else if vaultID == nil || switched {
            source = .closed
        } else if case .open = source {
            // The same vault reopens: its plan stays until the reopened vault publishes.
            source = .loading
        }
        self.vaultID = vaultID
        queueReplan(after: changedVault ? .zero : debounce)
    }
    func clearNavigationRequest() { navigationRequest = nil }
    /// A tapped notification; dropped while an editor is open (``IntentNavigation/canLeavePage()``).
    func open(_ destination: NotificationDestination) {
        guard canLeavePage() else { return }
        navigationRequest = NotificationNavigationRequest(destination: destination)
    }

    func foreground() async { await replanNow() }
    /// Asks once when the vault is open and the system has never been asked. Reminder toggles
    /// default on; without this call a new user never gets a prompt outside Settings.
    func requestAccessAfterOnboarding() async {
        guard AppLaunchPolicy.allowsAutomaticStart() else { return }
        authorization = await center.authorization()
        guard authorization.canRequest else { return }
        await requestAccess()
    }
    func requestAccess() async {
        guard authorization.canRequest, !isRequesting else { return }
        activate()
        isRequesting = true
        defer { isRequesting = false }
        do {
            _ = try await center.requestAuthorization()
            await replanNow()
        } catch {
            authorization = await center.authorization()
            errorText = String(localized: "Bildirim izni alınamadı. Yeniden deneyebilirsin.")
        }
    }
    private func queueReplan(after delay: Duration) {
        revision += 1
        if isPlanning { needsReplan = true }
        guard active else { return }
        debounceTask?.cancel()
        debounceTask = Task { [weak self] in
            do { try await Task.sleep(for: delay) } catch { return }
            guard let self, !Task.isCancelled else { return }
            self.debounceTask = nil
            await self.replanNow()
        }
    }
    func replanNow() async {
        debounceTask?.cancel()
        debounceTask = nil
        revision += 1
        if isPlanning {
            needsReplan = true
            return
        }
        isPlanning = true
        defer { isPlanning = false }
        repeat {
            needsReplan = false
            if clearsDelivered {
                clearsDelivered = false
                await center.removeAllDeliveredNotifications()
            }
            let current = revision
            let instant = now()
            let zone = timeZone()
            authorization = await center.authorization()
            let existing = await center.pendingRequests()
            let own = existing.filter { NotificationDestination.from(identifier: $0.id) != nil }
            if case .loading = source {
                // A loading vault leaves the center alone: its last plan stays until the first publish
                // replaces it, so a launch suspended before that publish keeps its reminders.
                pending = own.sorted { $0.date == $1.date ? $0.id < $1.id : $0.date < $1.date }
                continue
            }
            let anchor = LocalDay.today(at: instant, timeZone: zone)
            let vault = vaultID
            var history = CadenceReminderHistory(from: defaults)
            history.settle(at: instant)
            // Nil when the people could not be read: no reminder is planned and no record is dropped.
            var people: [CadenceReminderPerson]?
            var schedule = NotificationSchedule(requests: [], assignments: [])
            if authorization.canSchedule, case .open = source {
                if preferences.peopleEnabled { people = await cadencePeople(anchor) }
                // Nil when the week could not be read: no task or diary reminder is planned.
                var days: NotificationVaultDays? = NotificationVaultDays()
                if preferences.tasksEnabled || preferences.diaryEnabled {
                    days = await vaultDays(anchor, anchor.addingDays(6) ?? anchor)
                }
                // Nil when the goals could not be read: no goal reminder is planned.
                var goals: NotificationGoals? = NotificationGoals()
                if preferences.goalsEnabled { goals = await vaultGoals(anchor, anchor.addingDays(6) ?? anchor) }
                schedule = NotificationPlanner.schedule(
                    goals: goals, days: days, preferences: preferences, now: instant, timeZone: zone,
                    people: people ?? [], lastNotified: history.memory(vaultID: vault).fired)
            }
            let plan = schedule.requests
            let identifiers = Set(
                own.map(\.id) + NotificationPlanner.identifiers(on: anchor)
                    + NotificationPlanner.peopleIdentifiers(on: anchor))
            history.persist(in: defaults)
            guard current == revision else {
                needsReplan = true
                continue
            }
            errorText = nil
            // Adding replaces the pending request with the same identifier, so the last plan stays
            // scheduled until the new one is in place. Requests a stale pass did not reach stay too:
            // the next pass replaces them.
            var kept = Set<String>()
            var addedPeople = Set<String>()
            // A request already pending with the same time and text is not added again.
            let scheduled = Dictionary(own.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            for (offset, request) in plan.enumerated() {
                guard current == revision else {
                    needsReplan = true
                    kept.formUnion(plan[offset...].map(\.id))
                    break
                }
                do {
                    if let existing = scheduled[request.id], existing.isSameSchedule(as: request) {
                        // Still scheduled as planned; nothing to send.
                    } else {
                        try await center.add(request)
                    }
                    kept.insert(request.id)
                    if request.destination == .people { addedPeople.insert(request.id) }
                } catch {
                    errorText = String(localized: "Bazı bildirimler planlanamadı. Yeniden planlayabilirsin.")
                }
            }
            await center.remove(identifiers: identifiers.subtracting(kept).sorted())
            history.record(
                schedule.assignments.filter { addedPeople.contains("people-\($0.day)") },
                known: people.map { Set($0.filter { $0.cadence.days != nil }.map(\.id)) }, vaultID: vault)
            history.persist(in: defaults)
            pending = await center.pendingRequests().filter { NotificationDestination.from(identifier: $0.id) != nil }
                .sorted { $0.date == $1.date ? $0.id < $1.id : $0.date < $1.date }
            if current != revision { needsReplan = true }
        } while needsReplan
    }
}

/// What the plan is built from. Only a vault switch or a lost vault withdraws the last plan; a vault
/// that is loading, including at launch, keeps it.
private enum PlanSource {
    case loading
    case closed
    /// The vault is open and published; the plan reads its week and goals from the store.
    case open
}
