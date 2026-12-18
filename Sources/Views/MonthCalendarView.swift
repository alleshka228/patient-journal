import SwiftUI

/// Календарь месяца для вкладки «Календарь»: посещения подсвечены синим кругом.
struct MonthCalendarView: View {
    @Binding var month: Date
    @Binding var selectedDate: Date
    let hasVisits: (Date) -> Bool
    let onSelect: (Date) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: 14) {
            header

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(RussianDate.weekdaysShort, id: \.self) { weekday in
                    Text(weekday)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.secondaryText)
                        .frame(maxWidth: .infinity)
                }

                ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                    CalendarDayCell(
                        date: cell.date,
                        inMonth: cell.inMonth,
                        hasVisits: cell.inMonth && hasVisits(cell.date),
                        isSelected: DayKey.startOfDay(selectedDate) == cell.date,
                        isToday: DayKey.calendar.isDateInToday(cell.date)
                    ) {
                        onSelect(cell.date)
                    }
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.card)
        )
    }

    private var header: some View {
        HStack(spacing: 4) {
            monthButton(systemName: "chevron.left") {
                month = DayKey.addMonths(-1, to: month)
            }

            Spacer(minLength: 0)

            Text(RussianDate.monthTitle(month))
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            monthButton(systemName: "chevron.right") {
                month = DayKey.addMonths(1, to: month)
            }
        }
        .padding(.horizontal, 4)
    }

    private func monthButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) {
                action()
            }
        } label: {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 44, height: 40)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private struct CalendarCell {
        let date: Date
        let inMonth: Bool
    }

    private var cells: [CalendarCell] {
        let first = DayKey.startOfMonth(month)
        let leading = DayKey.firstWeekdayIndex(first)
        let days = DayKey.daysInMonth(first)
        let total = Int(ceil(Double(leading + days) / 7.0)) * 7
        return (0..<total).map { index in
            let offset = index - leading
            return CalendarCell(
                date: DayKey.addDays(offset, to: first),
                inMonth: offset >= 0 && offset < days
            )
        }
    }
}

private struct CalendarDayCell: View {
    let date: Date
    let inMonth: Bool
    let hasVisits: Bool
    let isSelected: Bool
    let isToday: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(DayKey.calendar.component(.day, from: date))")
                .font(.system(size: 17, weight: hasVisits ? .semibold : .regular))
                .foregroundStyle(Color.white.opacity(inMonth ? 1.0 : 0.22))
                .frame(width: 40, height: 40)
                .background(circleBackground)
                .overlay(selectionRing)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!inMonth)
    }

    @ViewBuilder
    private var circleBackground: some View {
        if hasVisits {
            Circle().fill(Theme.accent)
        } else if isToday && inMonth {
            Circle().stroke(Theme.accent.opacity(0.9), lineWidth: 1.5)
        } else if isSelected && inMonth {
            Circle().fill(Color.white.opacity(0.14))
        }
    }

    @ViewBuilder
    private var selectionRing: some View {
        if isSelected && inMonth {
            Circle().stroke(Color.white, lineWidth: 2)
        }
    }
}
