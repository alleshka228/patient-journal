import SwiftUI

struct CalendarScreen: View {
    @ObservedObject var store: PatientStore

    @State private var month: Date = DayKey.startOfMonth(Date())
    @State private var selectedDate: Date = DayKey.startOfDay(Date())
    @State private var path: [Date] = []
    @State private var didApplyLaunchOptions = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 16) {
                    MonthCalendarView(
                        month: $month,
                        selectedDate: $selectedDate,
                        hasVisits: { store.hasVisits(on: $0) },
                        onSelect: { date in
                            selectedDate = date
                            if store.hasVisits(on: date) {
                                path.append(date)
                            }
                        }
                    )

                    SelectedDayCard(store: store, date: selectedDate) {
                        path.append(selectedDate)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Календарь")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сегодня") {
                        let today = DayKey.startOfDay(Date())
                        selectedDate = today
                        withAnimation(.easeInOut(duration: 0.2)) {
                            month = DayKey.startOfMonth(today)
                        }
                    }
                    .font(.system(size: 15, weight: .medium))
                }
            }
            .navigationDestination(for: Date.self) { date in
                DayDetailView(store: store, date: date)
            }
            .onAppear { applyLaunchOptions() }
        }
    }

    /// Для скриншотов: -selectDay N выбирает день, -openDay N сразу открывает его список.
    private func applyLaunchOptions() {
        guard !didApplyLaunchOptions else { return }
        didApplyLaunchOptions = true

        let today = DayKey.startOfDay(Date())
        if let day = LaunchOptions.selectDay ?? LaunchOptions.openDay,
           let date = DayKey.date(day: day, inMonthOf: today) {
            selectedDate = date
            month = DayKey.startOfMonth(date)
            if LaunchOptions.openDay != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    path = [date]
                }
            }
        }
    }
}

/// Карточка под календарём: кто был в выбранный день.
struct SelectedDayCard: View {
    @ObservedObject var store: PatientStore
    let date: Date
    let onOpen: () -> Void

    private var visitors: [Patient] {
        store.patients(on: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: onOpen) {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(RussianDate.dayMonthWeekday(date))
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                        Text(subtitle)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.secondaryText)
                    }
                    Spacer(minLength: 8)
                    if !visitors.isEmpty {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if visitors.isEmpty {
                Text("В этот день посещений нет")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(visitors.enumerated()), id: \.element.id) { index, patient in
                        HStack(spacing: 12) {
                            AvatarView(name: patient.name, size: 38)
                            Text(patient.name)
                                .font(.system(size: 17))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Color.white.opacity(0.28))
                        }
                        .padding(.vertical, 9)
                        .contentShape(Rectangle())
                        .onTapGesture { onOpen() }

                        if index < visitors.count - 1 {
                            Divider()
                                .overlay(Theme.separator)
                                .padding(.leading, 50)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.card)
        )
    }

    private var subtitle: String {
        visitors.isEmpty ? "Свободный день" : RussianDate.patientsCount(visitors.count)
    }
}
