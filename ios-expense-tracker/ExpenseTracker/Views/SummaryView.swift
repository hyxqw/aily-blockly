import SwiftUI
import Charts

struct SummaryView: View {
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Month Selector
                    MonthSelectorView(viewModel: viewModel)

                    // Total Card
                    TotalCardView(viewModel: viewModel)
                        .padding(.horizontal)

                    // Category Pie Chart
                    if !viewModel.totalByCategory.isEmpty {
                        CategoryChartView(viewModel: viewModel)
                            .padding(.horizontal)

                        CategoryListView(viewModel: viewModel)
                            .padding(.horizontal)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "chart.pie")
                                .font(.system(size: 48))
                                .foregroundStyle(.secondary)
                            Text("本月暂无消费数据")
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    }

                    Spacer(minLength: 32)
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("消费统计")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Category Pie Chart

struct CategoryChartView: View {
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("分类占比")
                .font(.headline)

            Chart(viewModel.totalByCategory, id: \.category.id) { item in
                SectorMark(
                    angle: .value("金额", item.amount),
                    innerRadius: .ratio(0.55),
                    angularInset: 2
                )
                .foregroundStyle(by: .value("分类", item.category.rawValue))
                .cornerRadius(4)
            }
            .frame(height: 220)
            .chartLegend(.hidden)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Category List

struct CategoryListView: View {
    @ObservedObject var viewModel: ExpenseViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("分类明细")
                .font(.headline)
                .padding(.horizontal)
                .padding(.top)

            ForEach(viewModel.totalByCategory, id: \.category.id) { item in
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(categoryColor(item.category).opacity(0.15))
                            .frame(width: 40, height: 40)
                        Image(systemName: item.category.icon)
                            .foregroundStyle(categoryColor(item.category))
                            .font(.system(size: 16))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.category.rawValue)
                                .font(.body)
                            Spacer()
                            Text(viewModel.formattedAmount(item.amount))
                                .font(.body.weight(.semibold))
                        }
                        // Progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(.systemFill))
                                    .frame(height: 6)
                                Capsule()
                                    .fill(categoryColor(item.category))
                                    .frame(
                                        width: geo.size.width * CGFloat(item.amount / max(viewModel.totalForSelectedMonth, 1)),
                                        height: 6
                                    )
                            }
                        }
                        .frame(height: 6)

                        Text(String(format: "占比 %.1f%%", item.amount / max(viewModel.totalForSelectedMonth, 1) * 100))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 6)

                if item.category != viewModel.totalByCategory.last?.category {
                    Divider().padding(.leading, 64)
                }
            }

            Spacer(minLength: 12)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func categoryColor(_ category: ExpenseCategory) -> Color {
        switch category {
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
