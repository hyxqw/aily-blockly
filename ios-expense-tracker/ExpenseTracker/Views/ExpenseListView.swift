import SwiftUI

struct ExpenseListView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    @Binding var showingAddExpense: Bool
    @State private var expenseToEdit: Expense?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Month Selector
                MonthSelectorView(viewModel: viewModel)

                // Total Card
                TotalCardView(viewModel: viewModel)
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Expense List
                if viewModel.expensesForSelectedMonth.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "tray")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("本月暂无消费记录")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(groupedExpenses, id: \.key) { group in
                            Section(header: Text(group.key)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            ) {
                                ForEach(group.value) { expense in
                                    ExpenseRowView(expense: expense, viewModel: viewModel)
                                        .contentShape(Rectangle())
                                        .onTapGesture {
                                            expenseToEdit = expense
                                        }
                                }
                                .onDelete { offsets in
                                    viewModel.deleteExpense(at: offsets, from: group.value)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("消费记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(item: $expenseToEdit) { expense in
                AddExpenseView(viewModel: viewModel, expenseToEdit: expense)
            }
        }
    }

    private var groupedExpenses: [(key: String, value: [Expense])] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        let grouped = Dictionary(grouping: viewModel.expensesForSelectedMonth) { expense in
            formatter.string(from: expense.date)
        }
        return grouped.sorted { lhs, rhs in
            // Sort by date descending
            guard
                let lhsDate = lhs.value.first?.date,
                let rhsDate = rhs.value.first?.date
            else { return false }
            return lhsDate > rhsDate
        }
    }
}

// MARK: - Month Selector

struct MonthSelectorView: View {
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        HStack {
            Button {
                viewModel.previousMonth()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(.primary)
            }

            Spacer()

            Text(viewModel.selectedMonthTitle)
                .font(.headline)

            Spacer()

            Button {
                viewModel.nextMonth()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundStyle(viewModel.canGoToNextMonth ? .primary : .tertiary)
            }
            .disabled(!viewModel.canGoToNextMonth)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - Total Card

struct TotalCardView: View {
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("本月总支出")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(viewModel.formattedAmount(viewModel.totalForSelectedMonth))
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("日均支出")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(viewModel.formattedAmount(viewModel.dailyAverageForSelectedMonth))
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Expense Row

struct ExpenseRowView: View {
    let expense: Expense
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        HStack(spacing: 12) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: expense.category.icon)
                    .foregroundStyle(categoryColor)
                    .font(.system(size: 16))
            }

            // Title & Note
            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(.body)
                if !expense.note.isEmpty {
                    Text(expense.note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // Amount
            Text(viewModel.formattedAmount(expense.amount))
                .font(.body.weight(.semibold))
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 2)
    }

    private var categoryColor: Color {
        switch expense.category {
        case .food: return .orange
        case .transport: return .blue
        case .shopping: return .pink
        case .entertainment: return .purple
        case .health: return .red
        case .housing: return .green
        case .education: return .yellow
        case .travel: return .cyan
        case .other: return .gray
        }
    }
}
