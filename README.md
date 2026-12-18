# Пациенты — журнал посещений

iPhone-приложение в системной тёмной теме: календарь приёмов и список пациентов по месяцам.

## Что умеет

- **Вкладка «Календарь»** — месяц с переключением стрелками. Дни, в которые были приёмы, подсвечены синим кругом.
  Под календарём — выбранный день: дата, количество пациентов и их фамилии. Тап по дню с приёмами открывает экран дня
  (`28 ноября`) со списком пациентов. Кнопка «Сегодня» возвращает к текущей дате.
- **Вкладка «Пациенты»** — фамилии сгруппированы по месяцам (новые сверху). Под фамилией — синие плашки с числами
  месяцев, в которые пациент был. Тап по пациенту открывает редактирование.
- **«+» в правом верхнем углу** — добавить пациента: поле «Фамилия пациента» и календарь с выбором нескольких дат.
  Кнопка «Сохранить» активна, когда указана фамилия и выбрана хотя бы одна дата.
- В форме редактирования можно изменить фамилию, даты или **удалить пациента** (с подтверждением).
- Тёмная тема iOS, крупные элементы, без интернета: всё хранится в `UserDefaults` (JSON).

## Структура

```
PatientJournal/
├── project.yml                  # проект для XcodeGen (iOS 16.0)
├── Info.plist                   # имя «Пациенты», тёмная тема
├── Sources/
│   ├── App/PatientJournalApp.swift
│   ├── Model/Patient.swift       # пациент: id, имя, даты "yyyy-MM-dd"
│   ├── Model/PatientStore.swift  # хранилище, выборки по дню, группировка по месяцам, демо-данные
│   ├── Support/DateHelpers.swift # календарь, русские месяцы, аргументы запуска
│   ├── Support/Theme.swift       # цвета тёмной темы
│   └── Views/                    # RootView, CalendarScreen, MonthCalendarView, DayDetailView,
│                                 # PatientsScreen, MultiSelectCalendar, PatientEditorView, Components
├── Resources/Assets.xcassets     # иконка
├── scripts/make_icon.py          # перегенерация иконки
└── .github/workflows/build-ipa.yml, screenshots.yml
```

## Сборка .ipa (без Mac, через GitHub Actions)

```bash
git init && git add . && git commit -m "init"
gh repo create patient-journal --public --source=. --push
gh run watch
gh run download -n PatientJournal-unsigned-ipa -D artifacts
```

Получится **неподписанный** `PatientJournal-unsigned.ipa` (Bundle ID `com.example.patientjournal`).
Подписать своим сертификатом:

```powershell
zsign.exe -k cert.p12 -p <пароль> -m profile.mobileprovision -o PatientJournal-signed.ipa PatientJournal-unsigned.ipa
python -m pymobiledevice3 apps install PatientJournal-signed.ipa
```

Другой Bundle ID — `gh workflow run build-ipa.yml -f bundle_id=<id>`.

## Скриншоты из симулятора (без телефона)

```bash
gh workflow run screenshots.yml
gh run watch
gh run download -n simulator-screenshots -D screenshots
```

Аргументы запуска для симулятора: `-demoData`, `-selectDay N`, `-openDay N`, `-tabPatients`, `-demoAdd`, `-showAdd`.
В обычном запуске с иконки они не используются.

## Как считаются месяцы

Даты посещений хранятся как строки `yyyy-MM-dd`. Месяц определяется по первым семи символам (`yyyy-MM`),
поэтому группировка не зависит от локали. Дни недели и названия месяцев зашиты по-русски в `DateHelpers.swift`.
