import SwiftUI

struct AddExpenseView: View {
    @ObservedObject var viewModel: ExpenseViewModel
    var expenseToEdit: Expense?

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var amountText = ""
    @State private var category: ExpenseCategory = .food
    @State private var date = Date()
    @State private var note = ""

    @FocusState private var amountFocused: Bool

    private var isEditing: Bool { expenseToEdit != nil }

    var body: some View {
        NavigationStack {
            Form {
                // Amount
                Section {
                    HStack {
                        Text("¥")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.secondary)
                        TextField("0.00", text: $amountText)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .keyboardType(.decimalPad)
                            .focused($amountFocused)
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("金额")
                }

                // Title & Category
                Section {
                    TextField("消费名称（如：午餐、打车）", text: $title)

                    Picker("分类", selection: $category) {
                        ForEach(ExpenseCategory.allCases) { cat in
                            HStack {
                                Image(systemName: cat.icon)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }
                } header: {
                    Text("详情")
                }

                // Date
                Section {
                    DatePicker("日期", selection: $date, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
                } header: {
                    Text("时间")
                }

                // Note
                Section {
                    TextField("备注（可选）", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("备注")
                }
            }
            .navigationTitle(isEditing ? "编辑消费" : "添加消费")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEditing ? "保存" : "添加") {
                        saveExpense()
                    }
                    .fontWeight(.semibold)
                    .disabled(!isValid)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("完成") {
                        amountFocused = false
                    }
                }
            }
        }
        .onAppear {
            if let expense = expenseToEdit {
                title = expense.title
                amountText = String(format: "%.2f", expense.amount)
                category = expense.category
                date = expense.date
                note = expense.note
            } else {
                amountFocused = true
            }
        }
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        Double(amountText) != nil &&
        (Double(amountText) ?? 0) > 0
    }

    private func saveExpense() {
        guard let amount = Double(amountText), amount > 0 else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }

        if let existing = expenseToEdit {
            let updated = Expense(
                id: existing.id,
                title: trimmedTitle,
                amount: amount,
                category: category,
                date: date,
                note: note
            )
            viewModel.updateExpense(updated)
        } else {
            let expense = Expense(
                title: trimmedTitle,
                amount: amount,
                category: category,
                date: date,
                note: note
            )
            viewModel.addExpense(expense)
        }
        dismiss()
    }
}
