import SwiftUI

/// Форма добавления нового пациента или редактирования существующего.
struct PatientEditorView: View {
    @ObservedObject var store: PatientStore
    let editing: Patient?

    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var month: Date = DayKey.startOfMonth(Date())
    @State private var selected: Set<Date> = []
    @State private var didLoad = false
    @State private var showsDeleteConfirm = false
    @FocusState private var nameFocused: Bool

    private var isEditing: Bool { editing != nil }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSave: Bool { !trimmedName.isEmpty && !selected.isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    nameField

                    Text("Выберите даты посещений")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)

                    MultiSelectCalendar(month: $month, selected: $selected)

                    Text(selectedSummary)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if isEditing {
                        deleteButton
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) {
                saveBar
            }
            .navigationTitle(isEditing ? "Изменить пациента" : "Добавить пациента")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Отмена") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .disabled(!canSave)
                }
            }
            .alert("Удалить пациента?", isPresented: $showsDeleteConfirm) {
                Button("Отмена", role: .cancel) {}
                Button("Удалить", role: .destructive) {
                    if let editing = editing {
                        store.delete(id: editing.id)
                    }
                    dismiss()
                }
            } message: {
                Text("Все даты посещений этого пациента тоже будут удалены.")
            }
            .onAppear {
                loadIfNeeded()
            }
        }
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Фамилия пациента")
                .font(.system(size: 14))
                .foregroundStyle(Theme.secondaryText)

            TextField("Фамилия пациента", text: $name)
                .font(.system(size: 18))
                .foregroundStyle(.primary)
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.card)
                )
                .autocorrectionDisabled()
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .focused($nameFocused)
                .onSubmit {
                    nameFocused = false
                }
        }
    }

    private var saveBar: some View {
        Button(action: save) {
            Text("Сохранить")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(canSave ? Theme.accent : Theme.accent.opacity(0.35))
                )
        }
        .disabled(!canSave)
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Theme.background.ignoresSafeArea())
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showsDeleteConfirm = true
        } label: {
            Label("Удалить пациента", systemImage: "trash")
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity, minHeight: 48)
        }
        .padding(.top, 4)
    }

    private var selectedSummary: String {
        if selected.isEmpty {
            return "Даты не выбраны"
        }
        let word = RussianDate.plural(selected.count, "дата", "даты", "дат")
        return "Выбрано: \(selected.count) \(word)"
    }

    private func loadIfNeeded() {
        guard !didLoad else { return }
        didLoad = true

        if let editing = editing {
            name = editing.name
            let dates = editing.visits
                .compactMap { DayKey.date(from: $0) }
                .map { DayKey.startOfDay($0) }
            selected = Set(dates)
            if let earliest = dates.min() {
                month = DayKey.startOfMonth(earliest)
            }
        } else if LaunchOptions.demoAdd {
            // Заполненная форма для скриншота из симулятора.
            name = "Кузнецов"
            let base = DayKey.startOfMonth(Date())
            let days = [4, 8, 15, 23, 30].compactMap { DayKey.date(day: $0, inMonthOf: base) }
            selected = Set(days)
            month = base
        }
    }

    private func save() {
        guard canSave else { return }
        if let editing = editing {
            store.update(id: editing.id, name: name, dates: selected)
        } else {
            store.add(name: name, dates: selected)
        }
        dismiss()
    }
}
