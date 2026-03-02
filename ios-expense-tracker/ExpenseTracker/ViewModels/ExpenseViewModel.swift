import Foundation
import Combine

class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var selectedMonth: Date = Date()

    private let storageKey = "expenses_data"

    init() {
        loadExpenses()
    }

    // MARK: - CRUD

    func addExpense(_ expense: Expense) {
        expenses.append(expense)
        saveExpenses()
    }

    func updateExpense(_ expense: Expense) {
        if let index = expenses.firstIndex(where: { $0.id == expense.id }) {
            expenses[index] = expense
            saveExpenses()
        }
    }

    func deleteExpense(at offsets: IndexSet, from list: [Expense]) {
        let idsToDelete = offsets.map { list[$0].id }
        expenses.removeAll { idsToDelete.contains($0.id) }
        saveExpenses()
    }

    func deleteExpense(id: UUID) {
        expenses.removeAll { $0.id == id }
        saveExpenses()
    }

    // MARK: - Filtering

    var expensesForSelectedMonth: [Expense] {
        expenses.filter { isSameMonth($0.date, as: selectedMonth) }
            .sorted { $0.date > $1.date }
    }

    func expenses(for category: ExpenseCategory) -> [Expense] {
        expensesForSelectedMonth.filter { $0.category == category }
    }

    // MARK: - Statistics

    var totalForSelectedMonth: Double {
        expensesForSelectedMonth.reduce(0) { $0 + $1.amount }
    }

    var totalByCategory: [(category: ExpenseCategory, amount: Double)] {
        ExpenseCategory.allCases.compactMap { category in
            let total = expensesForSelectedMonth
                .filter { $0.category == category }
                .reduce(0) { $0 + $1.amount }
            return total > 0 ? (category: category, amount: total) : nil
        }.sorted { $0.amount > $1.amount }
    }

    var dailyAverageForSelectedMonth: Double {
        let days = Calendar.current.range(of: .day, in: .month, for: selectedMonth)?.count ?? 30
        return totalForSelectedMonth / Double(days)
    }

    var monthlyExpensesByDay: [(date: Date, amount: Double)] {
        let grouped = Dictionary(grouping: expensesForSelectedMonth) { expense -> Date in
            Calendar.current.startOfDay(for: expense.date)
        }
        return grouped.map { (date: $0.key, amount: $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.date < $1.date }
    }

    // MARK: - Month Navigation

    func previousMonth() {
        selectedMonth = Calendar.current.date(byAdding: .month, value: -1, to: selectedMonth) ?? selectedMonth
    }

    func nextMonth() {
        let next = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) ?? selectedMonth
        if next <= Date() {
            selectedMonth = next
        }
    }

    var canGoToNextMonth: Bool {
        guard let next = Calendar.current.date(byAdding: .month, value: 1, to: selectedMonth) else { return false }
        return next <= Date()
    }

    var selectedMonthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"
        return formatter.string(from: selectedMonth)
    }

    // MARK: - Persistence

    private func saveExpenses() {
        if let encoded = try? JSONEncoder().encode(expenses) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }

    private func loadExpenses() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = decoded
        }
    }

    // MARK: - Helpers

    private func isSameMonth(_ date1: Date, as date2: Date) -> Bool {
        Calendar.current.isDate(date1, equalTo: date2, toGranularity: .month)
    }

    func formattedAmount(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.currencySymbol = "¥"
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: amount)) ?? "¥\(amount)"
    }
}
