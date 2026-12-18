import SwiftUI

/// Вкладка «Пациенты»: фамилии, сгруппированные по месяцам, с числами посещений.
struct PatientsScreen: View {
    @ObservedObject var store: PatientStore

    @State private var editor: PatientEditorRoute? = LaunchOptions.showAddPatient ? PatientEditorRoute.add : nil

    var body: some View {
        NavigationStack {
            ScrollView {
                if store.monthSections.isEmpty {
                    emptyState
                } else {
                    LazyVStack(alignment: .leading, spacing: 22) {
                        ForEach(store.monthSections) { section in
                            monthSection(section)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    .padding(.bottom, 24)
                }
            }
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Пациенты")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        editor = .add
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .semibold))
                    }
                    .accessibilityLabel("Добавить пациента")
                }
            }
            .sheet(item: $editor) { route in
                switch route {
                case .add:
                    PatientEditorView(store: store, editing: nil)
                case .edit(let patient):
                    PatientEditorView(store: store, editing: patient)
                }
            }
        }
    }

    private func monthSection(_ section: PatientStore.MonthSection) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(section.title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(Array(section.entries.enumerated()), id: \.element.id) { index, entry in
                    PatientMonthRow(entry: entry) {
                        if let patient = store.patient(id: entry.id) {
                            editor = .edit(patient)
                        }
                    }
                    if index < section.entries.count - 1 {
                        Divider()
                            .overlay(Theme.separator)
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.card)
            )
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.2")
                .font(.system(size: 42))
                .foregroundStyle(Theme.secondaryText)
            Text("Пока нет пациентов")
                .font(.system(size: 19, weight: .semibold))
            Text("Нажмите «+» в правом верхнем углу, чтобы добавить первого.")
                .font(.system(size: 15))
                .foregroundStyle(Theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 32)
        .padding(.top, 120)
    }
}

/// Одна шторка на два сценария: добавить пациента или открыть существующего на редактирование.
private enum PatientEditorRoute: Identifiable {
    case add
    case edit(Patient)

    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let patient):
            return patient.id.uuidString
        }
    }
}

private struct PatientMonthRow: View {
    let entry: PatientStore.MonthEntry
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(entry.patient.name)
                        .font(.system(size: 17))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    FlowLayout(spacing: 6) {
                        ForEach(entry.days, id: \.self) { day in
                            Text("\(day)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(minWidth: 30, minHeight: 26)
                                .padding(.horizontal, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .fill(Theme.accent)
                                )
                        }
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 34)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.28))
                    .padding(.top, 17)
                    .padding(.trailing, 16)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
