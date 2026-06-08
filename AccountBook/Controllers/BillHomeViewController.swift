//
//  BillHomeViewController.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 账单首页：当月汇总 + 按日分组列表 + 悬浮新增
final class BillHomeViewController: UIViewController {

    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.register(BillTableViewCell.self, forCellReuseIdentifier: BillTableViewCell.reuseId)
        tv.dataSource = self
        tv.delegate = self
        tv.keyboardDismissMode = .onDrag
        return tv
    }()

    private lazy var summaryHeaderView: SummaryHeaderView = {
        let v = SummaryHeaderView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 92))
        return v
    }()

    private lazy var emptyLabel: UILabel = {
        let l = UILabel()
        l.text = "暂无账单，点击右下角「记一笔」开始记账"
        l.textColor = .secondaryLabel
        l.font = .systemFont(ofSize: 15, weight: .regular)
        l.textAlignment = .center
        l.numberOfLines = 0
        l.isHidden = true
        return l
    }()

    private lazy var fab: FloatingAddButton = {
        let b = FloatingAddButton()
        b.addTarget(self, action: #selector(onTapAdd), for: .touchUpInside)
        return b
    }()

    private var grouped: [(day: Date, bills: [Bill])] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        title = "账单"
        setupUI()
        setupConstraints()
        setupBindData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutTableHeaderIfNeeded()
    }

    private func setupUI() {
        view.addSubview(tableView)
        view.addSubview(emptyLabel)
        view.addSubview(fab)
        tableView.tableHeaderView = summaryHeaderView
    }

    private func setupConstraints() {
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        emptyLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(24)
            make.right.equalToSuperview().offset(-24)
            make.centerY.equalToSuperview().offset(-40)
        }
        fab.snp.makeConstraints { make in
            make.right.equalTo(view.safeAreaLayoutGuide).offset(-18)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
            make.height.equalTo(56)
        }
    }

    /// 绑定通知、刷新数据
    private func setupBindData() {
        NotificationCenter.default.addObserver(self, selector: #selector(onDataChanged), name: .accountBookDataDidChange, object: nil)
    }

    @objc private func onDataChanged() {
        reloadData()
    }

    private func reloadData() {
        let summary = BillRepository.shared.monthSummary(for: Date())
        summaryHeaderView.configure(expense: summary.expense, income: summary.income, balance: summary.balance)
        grouped = BillRepository.shared.groupedBillsByDayDescending()
        emptyLabel.isHidden = !grouped.isEmpty
        tableView.reloadData()
        layoutTableHeaderIfNeeded()
    }

    private func layoutTableHeaderIfNeeded() {
        guard let header = tableView.tableHeaderView else { return }
        let width = tableView.bounds.width
        guard width > 0 else { return }
        header.translatesAutoresizingMaskIntoConstraints = true
        header.frame.size.width = width
        header.setNeedsLayout()
        header.layoutIfNeeded()
        let target = CGSize(width: width, height: UIView.layoutFittingCompressedSize.height)
        let height = header.systemLayoutSizeFitting(
            target,
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        var frame = header.frame
        frame.size = CGSize(width: width, height: height)
        header.frame = frame
        tableView.tableHeaderView = header
    }

    @objc private func onTapAdd() {
        let vc = AddBillViewController()
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension BillHomeViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        grouped.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        grouped[section].bills.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        grouped[section].day.ab_groupTitleString()
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BillTableViewCell.reuseId, for: indexPath) as? BillTableViewCell else {
            return UITableViewCell()
        }
        let bill = grouped[indexPath.section].bills[indexPath.row]
        cell.configure(bill: bill)
        return cell
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let bill = grouped[indexPath.section].bills[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: "删除") { [weak self] _, _, done in
            BillRepository.shared.deleteBill(bill)
            self?.reloadData()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
