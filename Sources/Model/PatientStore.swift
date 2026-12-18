import Foundation
import Combine

/// Хранилище пациентов и их посещений. Данные лежат в UserDefaults в виде JSON.
final class PatientStore: ObservableObject {
    @Published var patients: [Patient] = [] {
        didSet { if isReady { save() } }
    }

    private var isReady = false
    private let storageKey = "patient.journal.v1"

    init() {
        load()
        // Демо-данные только для скриншотов из симулятора и не сохраняются на диск.
        if LaunchOptions.demoData {
            patients = Self.demoPatients()
        }
        isReady = true
    }

    // MARK: - Запросы

    func patient(id: UUID) -> Patient? {
        patients.first { $0.id == id }
    }

    func hasVisits(on date: Date) -> Bool {
        let key = DayKey.key(for: date)
        return patients.contains { $0.visits.contains(key) }
    }

    func patients(on date: Date) -> [Patient] {
        let key = DayKey.key(for: date)
        return patients
            .filter { $0.visits.contains(key) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    // MARK: - Изменения

    func add(name: String, dates: Set<Date>) {
        let trimmed = clean(name)
        guard !trimmed.isEmpty, !dates.isEmpty else { return }
        patients.append(Patient(name: trimmed, visits: keys(from: dates)))
    }

    func update(id: UUID, name: String, dates: Set<Date>) {
        guard let index = patients.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = clean(name)
        guard !trimmed.isEmpty, !dates.isEmpty else { return }
        patients[index].name = trimmed
        patients[index].visits = keys(from: dates)
    }

    func delete(id: UUID) {
        patients.removeAll { $0.id == id }
    }

    private func clean(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func keys(from dates: Set<Date>) -> [String] {
        dates.map { DayKey.key(for: DayKey.startOfDay($0)) }.sorted()
    }

    // MARK: - Группировка по месяцам

    struct MonthEntry: Identifiable {
        let id: UUID
        let patient: Patient
        /// Номера дней месяца, в которые был приём.
        let days: [Int]
    }

    struct MonthSection: Identifiable {
        let id: String
        let title: String
        let entries: [MonthEntry]
    }

    /// Месяцы, в которых есть посещения: новые сверху.
    var monthSections: [MonthSection] {
        var monthKeys = Set<String>()
        for patient in patients {
            for key in patient.visits {
                monthKeys.insert(String(key.prefix(7)))
            }
        }

        return monthKeys.sorted(by: >).compactMap { monthKey -> MonthSection? in
            guard let anyDate = DayKey.date(from: monthKey + "-01") else { return nil }

            let entries: [MonthEntry] = patients.compactMap { patient in
                let days = patient.visits
                    .compactMap { DayKey.date(from: $0) }
                    .filter { DayKey.monthKey(for: $0) == monthKey }
                    .map { DayKey.calendar.component(.day, from: $0) }
                guard !days.isEmpty else { return nil }
                return MonthEntry(id: patient.id, patient: patient, days: Array(Set(days)).sorted())
            }
            .sorted { lhs, rhs in
                let left = lhs.days.first ?? 0
                let right = rhs.days.first ?? 0
                if left != right { return left < right }
                return lhs.patient.name.localizedCaseInsensitiveCompare(rhs.patient.name) == .orderedAscending
            }

            guard !entries.isEmpty else { return nil }
            return MonthSection(id: monthKey, title: RussianDate.monthTitle(anyDate), entries: entries)
        }
    }

    // MARK: - Сохранение

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([Patient].self, from: data) else { return }
        patients = saved
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(patients) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    // MARK: - Демо-данные для скриншотов

    static func demoPatients() -> [Patient] {
        let month = DayKey.startOfMonth(Date())
        let previous = DayKey.addMonths(-1, to: month)
        let beforePrevious = DayKey.addMonths(-2, to: month)

        func visits(_ days: [Int], _ base: Date) -> [String] {
            days.compactMap { DayKey.date(day: $0, inMonthOf: base) }
                .map { DayKey.key(for: $0) }
                .sorted()
        }

        return [
            Patient(name: "Иванов Иван Иванович", visits: visits([3, 7, 12, 17, 21, 28], month)),
            Patient(name: "Петров Сергей Сергеевич", visits: visits([5, 14, 19, 26, 28], month)),
            Patient(name: "Сидорова Анна Викторовна", visits: visits([10, 14, 21, 28], month)),
            Patient(name: "Кузнецов Алексей Петрович", visits: visits([2, 8, 15, 23, 30], previous)),
            Patient(name: "Попова Мария Сергеевна", visits: visits([4, 11, 18, 25], previous)),
            Patient(name: "Смирнов Дмитрий Иванович", visits: visits([1, 9, 16, 22, 29], beforePrevious)),
            Patient(name: "Васильева Ольга Николаевна", visits: visits([6, 13, 20, 27], beforePrevious))
        ]
    }
}
