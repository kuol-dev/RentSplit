# 🏠 RentSplit

**Smart utility & shared-house expense tracker for roommates.**

RentSplit helps university students and young professionals sharing an apartment track who paid for what — electricity tokens, Wi-Fi, water, rent — and calculates exactly who owes who at the end of the month. No more messy WhatsApp math.

---

## ✨ Features

- **Add housemates** with custom names and colors
- **Log expenses** by category — Electricity, Wi-Fi, Water, Rent, Groceries, Other
- **Equal bill splitting** between selected housemates
- **Live balance tracker** — see who's owed money and who owes
- **Smart settle-up algorithm** — calculates the minimum number of payments needed to clear all debts
- **Monthly history** — browse past months with a simple filter bar
- **Category breakdown** — visual progress bars showing where the money goes
- **Share payment requests** — generate a WhatsApp/SMS-ready message
- **Local profile** — simple name + color setup, no account or login required
- **Fully offline** — all data stored on-device with Hive, no internet needed
- **Dark mode** — follows your system theme

---

## 📱 Screenshots

*(Add screenshots here once available — see [Adding Screenshots](#adding-screenshots) below)*

---

## 🛠️ Tech Stack

| Tool | Purpose |
|---|---|
| [Flutter](https://flutter.dev) | Cross-platform UI framework (Android, iOS, Web) |
| [Dart](https://dart.dev) | Programming language |
| [Provider](https://pub.dev/packages/provider) | State management |
| [Hive](https://pub.dev/packages/hive) | Local on-device database |
| [intl](https://pub.dev/packages/intl) | Currency and date formatting |
| [uuid](https://pub.dev/packages/uuid) | Unique ID generation for records |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed
- Android Studio (for emulator) or a physical Android device
- VS Code with the Flutter extension (recommended)

### Installation

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/rent_split.git
cd rent_split

# Install dependencies
flutter pub get

# Generate Hive model adapters
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Running on Web

```bash
flutter config --enable-web
flutter run -d chrome
```

---

## 📂 Project Structure

```
lib/
├── main.dart                  # App entry point
├── models/
│   ├── housemate.dart         # Housemate data model (Hive)
│   ├── expense.dart           # Expense data model (Hive)
│   └── category.dart          # Expense category enum
├── providers/
│   └── house_provider.dart    # App state, balance & settle-up logic
├── screens/
│   ├── welcome_screen.dart    # First-launch profile setup
│   ├── setup_screen.dart      # Add/manage housemates
│   ├── add_expense_screen.dart
│   ├── dashboard_screen.dart  # Home screen — totals, balances, history
│   ├── settle_screen.dart     # Who-pays-who breakdown
│   └── profile_screen.dart    # Edit your local profile
└── widgets/
    ├── expense_card.dart      # Reusable expense list item
    └── month_picker.dart      # Horizontal month filter bar
```

---

## 🧮 How the Settle-Up Algorithm Works

1. Every expense is split equally among the selected housemates.
2. Each person's balance = total they paid − their fair share of all expenses.
3. The app repeatedly matches the person owed the most with the person who owes the most, creating a payment between them, until every balance reaches zero.

This produces the **minimum number of transactions** needed to settle the house, rather than everyone paying everyone individually.

---

## 🗺️ Roadmap

- [ ] Cloud sync across multiple devices (Firebase)
- [ ] Custom (non-equal) bill splitting by percentage
- [ ] Push notifications for new expenses
- [ ] Export monthly reports to PDF
- [ ] Recurring bills (auto-add rent every month)

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome. Feel free to check the [issues page](../../issues) or open a pull request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

## 🙋 Author

Built by [Your Name] — a first Flutter project tackling a real problem faced in shared housing.

---

## Adding Screenshots

Once you have the app running, take screenshots of:
1. Welcome/profile screen
2. Dashboard with expenses
3. Add expense screen
4. Settle up screen

Save them in a `screenshots/` folder in your repo and reference them like:

```markdown
![Dashboard](screenshots/dashboard.png)
```
