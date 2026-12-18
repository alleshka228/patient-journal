import SwiftUI

/// Экран выбранного дня: фамилии пациентов, которые были на приёме.
struct DayDetailView: View {
    @ObservedObject var store: PatientStore
    let date: Date

    @State private var editing: Patient?

    private var visitors: [Patient] {
        store.patients(on: date)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if visitors.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.system(size: 40, weight: .regular))
                            .foregroundStyle(Theme.secondaryText)
                        Text("В этот день посещений нет")
                            .font(.system(size: 17))
                            .foregroundStyle(Theme.secondaryText)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 90)
                } else {
                    Text(RussianDate.patientsCount(visitors.count))
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.secondaryText)
                        .padding(.horizontal, 4)

                    VStack(spacing: 0) {
                        ForEach(Array(visitors.enumerated()), id: \.element.id) { index, patient in
                            Button {
                                editing = patient
                            } label: {
                                HStack(spacing: 14) {
                                    AvatarView(name: patient.name, size: 44)
                                    Text(patient.name)
                                        .font(.system(size: 17))
                                        .foregroundStyle(.primary)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < visitors.count - 1 {
                                Divider()
                                    .overlay(Theme.separator)
                                    .padding(.leading, 74)
                                    .padding(.trailing, 16)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Theme.card)
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(RussianDate.dayMonth(date))
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $editing) { patient in
            PatientEditorView(store: store, editing: patient)
        }
    }
}
