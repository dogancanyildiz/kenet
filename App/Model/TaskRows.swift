import VaultFormat
import VaultIndex

struct TaskRow: Identifiable, Sendable {
    let id: String
    let file: String
    let text: LinkedText
    let sourceLine: Int
    let sourceEnd: Int
    let sourceText: String
    let sourceIdentifier: String?
    let rawStatus: String
    let due: CalendarDate?
    let start: CalendarDate?
    let done: CalendarDate?
    let priority: TaskPriority?
    let project: String?
    let recurrenceSource: String?
    var recurrence: TaskRecurrence? { recurrenceSource.flatMap(TaskRecurrence.init) }
    let linkedFiles: Set<String>

    var createdDate: CalendarDate? {
        VaultLayout.day(ofDayPath: file)
    }

    var isClosed: Bool { rawStatus == "x" || rawStatus == "X" || rawStatus == "-" }

    init(row: IndexedBlock, links: [IndexedLink]) {
        file = row.file
        id =
            row.file
            + (row.ownsIdentifier && row.identifier != nil ? "^" + row.identifier! : "#" + String(row.firstLine))
        text = LinkedText(row: row, links: links)
        sourceLine = row.firstLine - 1
        sourceEnd = row.lastLine
        sourceText = row.text
        sourceIdentifier = row.identifier
        rawStatus = row.rawStatus ?? " "
        due = row.dueDate.flatMap { CalendarDate($0) }
        start = row.startDate.flatMap { CalendarDate($0) }
        done = row.doneDate.flatMap { CalendarDate($0) }
        switch row.priority {
        case "⏫": priority = .high
        case "🔼": priority = .medium
        case "🔽": priority = .low
        case .some(let token): priority = .other(token)
        case nil: priority = nil
        }
        project = row.project
        recurrenceSource = row.recurrence
        linkedFiles = Set(links.filter { $0.block == row.ordinal }.compactMap(\.resolvedFile))
    }
}

struct TaskGroups {
    var overdue: [TaskRow] = []
    var dated: [TaskRow] = []
    var created: [TaskRow] = []
    /// Without the ones written in the day's file but due later: their day is another one.
    var dueByDay: [TaskRow] { overdue + dated + created.filter { $0.due == nil } }
    var isEmpty: Bool { overdue.isEmpty && dated.isEmpty && created.isEmpty }

    init(rows: [TaskRow], on day: CalendarDate, isToday: Bool) {
        let eligible = rows.filter { !isToday || !$0.isClosed }
        if isToday {
            overdue = eligible.filter { $0.due.map { $0 < day } ?? false }.sorted(by: TasksModel.order)
        }
        dated = eligible.filter { $0.due == day }.sorted(by: TasksModel.order)
        // Written in the day's file: undated ones, and open ones due later (decision 82). Due on
        // the day they are `dated`, before it `overdue`: no row twice.
        created = eligible.filter { row in
            // The day's file, also under a folder not yet migrated (`LegacyVaultNames`).
            guard VaultLayout.day(ofDayPath: row.file) == day else { return false }
            guard let due = row.due else { return true }
            return due > day && !row.isClosed
        }.sorted(by: TasksModel.order)
    }
}
