import SwiftUI

/// Календарь для формы пациента: можно отметить сразу несколько дат посещений.
struct MultiSelectCalendar: View {
    @Binding var month: Date
    @Binding var selected: Set<Date>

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
                    MultiSelectDayCell(
                        date: cell.date,
                        inMonth: cell.inMonth,
                        isSelected: selected.contains(cell.date)
                    ) {
                        toggle(cell.date)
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

    private func toggle(_ date: Date) {
        let day = DayKey.startOfDay(date)
        if selected.contains(day) {
            selected.remove(day)
        } else {
            selected.insert(day)
        }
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

private struct MultiSelectDayCell: View {
    let date: Date
    let inMonth: Bool
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(DayKey.calendar.component(.day, from: date))")
                .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(Color.white.opacity(inMonth ? 1.0 : 0.22))
                .frame(width: 40, height: 40)
                .background(
                    Group {
                        if isSelected && inMonth {
                            Circle().fill(Theme.accent)
                        }
                    }
                )
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!inMonth)
    }
}
