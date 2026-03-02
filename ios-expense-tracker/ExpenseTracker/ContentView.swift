import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ExpenseViewModel()
    @State private var showingAddExpense = false
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ExpenseListView(viewModel: viewModel, showingAddExpense: $showingAddExpense)
                .tabItem {
                    Label("记录", systemImage: "list.bullet.rectangle")
                }
                .tag(0)

            SummaryView(viewModel: viewModel)
                .tabItem {
                    Label("统计", systemImage: "chart.pie.fill")
                }
                .tag(1)
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(viewModel: viewModel)
        }
    }
}
