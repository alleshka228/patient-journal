import Foundation

/// Работа с датами: ключи вида "2026-12-18", месяцы, сдвиги.
enum DayKey {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.timeZone = .current
        calendar.firstWeekday = 2
        return calendar
    }()

    private static let keyFormatter: DateFormatter = makeFormatter("yyyy-MM-dd")
    private static let monthFormatter: DateFormatter = makeFormatter("yyyy-MM")

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = format
        return formatter
    }

    static func key(for date: Date) -> String {
        keyFormatter.string(from: date)
    }

    static func monthKey(for date: Date) -> String {
        monthFormatter.string(from: date)
    }

    static func date(from key: String) -> Date? {
        keyFormatter.date(from: key)
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func startOfMonth(_ date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? startOfDay(date)
    }

    static func addMonths(_ value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: value, to: startOfMonth(date)) ?? date
    }

    static func addDays(_ value: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: value, to: startOfDay(date)) ?? date
    }

    static func daysInMonth(_ date: Date) -> Int {
        calendar.range(of: .day, in: .month, for: startOfMonth(date))?.count ?? 30
    }

    /// Индекс первого дня месяца, где 0 — понедельник.
    static func firstWeekdayIndex(_ date: Date) -> Int {
        let weekday = calendar.component(.weekday, from: startOfMonth(date))
        return (weekday + 5) % 7
    }

    static func date(day: Int, inMonthOf date: Date) -> Date? {
        let month = startOfMonth(date)
        guard day >= 1, day <= daysInMonth(month) else { return nil }
        var components = calendar.dateComponents([.year, .month], from: month)
        components.day = day
        return calendar.date(from: components).map { startOfDay($0) }
    }
}

/// Русские названия месяцев и дней недели без зависимости от локали устройства.
enum RussianDate {
    static let monthsNominative = [
        "Январь", "Февраль", "Март", "Апрель", "Май", "Июнь",
        "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"
    ]
    static let monthsGenitive = [
        "января", "февраля", "марта", "апреля", "мая", "июня",
        "июля", "августа", "сентября", "октября", "ноября", "декабря"
    ]
    static let weekdaysShort = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
    static let weekdaysFull = [
        "понедельник", "вторник", "среда", "четверг", "пятница", "суббота", "воскресенье"
    ]

    private static func monthIndex(_ date: Date) -> Int {
        let month = DayKey.calendar.component(.month, from: date)
        return max(0, min(11, month - 1))
    }

    static func monthTitle(_ date: Date) -> String {
        let year = DayKey.calendar.component(.year, from: date)
        return "\(monthsNominative[monthIndex(date)]) \(year)"
    }

    static func dayMonth(_ date: Date) -> String {
        let day = DayKey.calendar.component(.day, from: date)
        return "\(day) \(monthsGenitive[monthIndex(date)])"
    }

    static func dayMonthWeekday(_ date: Date) -> String {
        let day = DayKey.calendar.component(.day, from: date)
        let weekday = (DayKey.calendar.component(.weekday, from: date) + 5) % 7
        return "\(day) \(monthsGenitive[monthIndex(date)]), \(weekdaysFull[weekday])"
    }

    static func plural(_ count: Int, _ one: String, _ few: String, _ many: String) -> String {
        let mod10 = count % 10
        let mod100 = count % 100
        if mod10 == 1 && mod100 != 11 { return one }
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return few }
        return many
    }

    static func patientsCount(_ count: Int) -> String {
        "\(count) \(plural(count, "пациент", "пациента", "пациентов"))"
    }
}

/// Аргументы запуска — нужны только для автоматических скриншотов из симулятора.
enum LaunchOptions {
    private static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static var demoData: Bool { arguments.contains("-demoData") }
    static var demoAdd: Bool { arguments.contains("-demoAdd") }
    static var showAddPatient: Bool { arguments.contains("-showAdd") || demoAdd }
    static var tab: Int { arguments.contains("-tabPatients") || showAddPatient ? 1 : 0 }
    static var selectDay: Int? { intValue(after: "-selectDay") }
    static var openDay: Int? { intValue(after: "-openDay") }

    private static func intValue(after flag: String) -> Int? {
        guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
        return Int(arguments[index + 1])
    }
}
