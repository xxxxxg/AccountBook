//
//  StatisticsViewController.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 统计页：按月份查看汇总与分类占比
final class StatisticsViewController: UIViewController {

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.register(StatCategoryCell.self, forCellReuseIdentifier: StatCategoryCell.reuseId)
        tv.dataSource = self
        tv.delegate = self
        return tv
    }()

    /// 当前统计锚点月份（取当月任意一天即可，Repository 用整月区间）
    private var monthAnchor: Date = Date()

    private var summary: (income: Double, expense: Double, balance: Double) = (0, 0, 0)
    private var expenseBreakdown: [(name: String, total: Double)] = []
    private var incomeBreakdown: [(name: String, total: Double)] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "统计"
        setupUI()
        setupConstraints()
        setupBindData()
        configureMonthNavigation()
        reloadAll()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadAll()
    }

    private func setupUI() {
        view.addSubview(tableView)
    }

    private func setupConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }

    /// 绑定数据刷新：通知 + 导航月份切换
    private func setupBindData() {
        NotificationCenter.default.addObserver(self, selector: #selector(onDataChanged), name: .accountBookDataDidChange, object: nil)
    }

    private func configureMonthNavigation() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"), style: .plain, target: self, action: #selector(prevMonth))
    }

    private func updateTitle() {
        navigationItem.title = monthAnchor.ab_monthTitleString()
    }

    /// 仅在看「今天所在月份」之前的月份时显示「下一月」，回到当月后隐藏，避免无意义的右箭头
    private func updateMonthNavigationButtons() {
        if Self.isSameMonth(asToday: monthAnchor) {
            navigationItem.rightBarButtonItem = nil
        } else {
            navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.right"), style: .plain, target: self, action: #selector(nextMonth))
        }
    }

    @objc private func onDataChanged() {
        reloadAll()
    }

    @objc private func prevMonth() {
        guard let d = Calendar.current.date(byAdding: .month, value: -1, to: monthAnchor) else { return }
        monthAnchor = d
        reloadAll()
    }

    @objc private func nextMonth() {
        guard let d = Calendar.current.date(byAdding: .month, value: 1, to: monthAnchor) else { return }
        if Self.isMonthAfterCurrentMonth(d) { return }
        monthAnchor = d
        reloadAll()
    }

    private static func isSameMonth(asToday anchor: Date) -> Bool {
        let cal = Calendar.current
        let t = cal.dateComponents([.year, .month], from: Date())
        let a = cal.dateComponents([.year, .month], from: anchor)
        return (t.year == a.year) && (t.month == a.month)
    }

    /// 禁止切换到「今天所在月份」之后的月份
    private static func isMonthAfterCurrentMonth(_ date: Date) -> Bool {
        let cal = Calendar.current
        let t = cal.dateComponents([.year, .month], from: Date())
        let d = cal.dateComponents([.year, .month], from: date)
        if (d.year ?? 0) > (t.year ?? 0) { return true }
        if (d.year ?? 0) < (t.year ?? 0) { return false }
        return (d.month ?? 0) > (t.month ?? 0)
    }

    private func reloadAll() {
        updateTitle()
        summary = BillRepository.shared.monthSummary(for: monthAnchor)
        expenseBreakdown = BillRepository.shared.categoryTotals(for: monthAnchor, type: .expense)
        incomeBreakdown = BillRepository.shared.categoryTotals(for: monthAnchor, type: .income)
        tableView.reloadData()
        updateMonthNavigationButtons()
    }
}

extension StatisticsViewController: UITableViewDataSource, UITableViewDelegate {

    private enum Section: Int, CaseIterable {
        case summary = 0
        case expense = 1
        case income = 2
    }

    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section)! {
        case .summary:
            return 3
        case .expense:
            return max(expenseBreakdown.count, 1)
        case .income:
            return max(incomeBreakdown.count, 1)
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch Section(rawValue: section)! {
        case .summary:
            return "当月汇总"
        case .expense:
            return "支出分类"
        case .income:
            return "收入分类"
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch Section(rawValue: indexPath.section)! {
        case .summary:
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.selectionStyle = .none
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = "总收入"
                cell.detailTextLabel?.text = summary.income.ab_moneyDisplayString(showPlusForIncome: false)
                cell.detailTextLabel?.textColor = .systemGreen
            case 1:
                cell.textLabel?.text = "总支出"
                cell.detailTextLabel?.text = summary.expense.ab_moneyDisplayString()
                cell.detailTextLabel?.textColor = .systemRed
            default:
                cell.textLabel?.text = "收支结余"
                cell.detailTextLabel?.text = summary.balance.ab_moneyDisplayString()
                cell.detailTextLabel?.textColor = summary.balance >= 0 ? .systemGreen : .systemRed
            }
            return cell

        case .expense:
            if expenseBreakdown.isEmpty {
                let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
                cell.selectionStyle = .none
                cell.textLabel?.text = "暂无支出记录"
                cell.textLabel?.textColor = .secondaryLabel
                return cell
            }
            guard let cell = tableView.dequeueReusableCell(withIdentifier: StatCategoryCell.reuseId, for: indexPath) as? StatCategoryCell else {
                return UITableViewCell()
            }
            let row = expenseBreakdown[indexPath.row]
            cell.configure(name: row.name, total: row.total, isIncome: false)
            return cell

        case .income:
            if incomeBreakdown.isEmpty {
                let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
                cell.selectionStyle = .none
                cell.textLabel?.text = "暂无收入记录"
                cell.textLabel?.textColor = .secondaryLabel
                return cell
            }
            guard let cell = tableView.dequeueReusableCell(withIdentifier: StatCategoryCell.reuseId, for: indexPath) as? StatCategoryCell else {
                return UITableViewCell()
            }
            let row = incomeBreakdown[indexPath.row]
            cell.configure(name: row.name, total: row.total, isIncome: true)
            return cell
        }
    }
}
