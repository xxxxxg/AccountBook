//
//  SummaryHeaderView.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 账单首页顶部：当月总支出 / 总收入 / 结余
final class SummaryHeaderView: UIView {

    private lazy var expenseTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "当月总支出"
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = .secondaryLabel
        return l
    }()

    private lazy var expenseValueLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var incomeTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "当月总收入"
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = .secondaryLabel
        return l
    }()

    private lazy var incomeValueLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 18, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var balanceTitleLabel: UILabel = {
        let l = UILabel()
        l.text = "结余"
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = .secondaryLabel
        return l
    }()

    private lazy var balanceValueLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 20, weight: .bold)
        l.textColor = .label
        return l
    }()

    private lazy var stack: UIStackView = {
        let left = UIStackView(arrangedSubviews: [expenseTitleLabel, expenseValueLabel])
        left.axis = .vertical
        left.spacing = 6
        left.alignment = .leading

        let mid = UIStackView(arrangedSubviews: [incomeTitleLabel, incomeValueLabel])
        mid.axis = .vertical
        mid.spacing = 6
        mid.alignment = .center

        let right = UIStackView(arrangedSubviews: [balanceTitleLabel, balanceValueLabel])
        right.axis = .vertical
        right.spacing = 6
        right.alignment = .trailing

        let row = UIStackView(arrangedSubviews: [left, mid, right])
        row.axis = .horizontal
        row.distribution = .equalSpacing
        row.alignment = .top
        return row
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 12
        clipsToBounds = true
        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 14, left: 16, bottom: 14, right: 16))
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(expense: Double, income: Double, balance: Double) {
        expenseValueLabel.text = expense.ab_moneyDisplayString()
        expenseValueLabel.textColor = .systemRed
        incomeValueLabel.text = income.ab_moneyDisplayString()
        incomeValueLabel.textColor = .systemGreen
        balanceValueLabel.text = balance.ab_moneyDisplayString()
        balanceValueLabel.textColor = balance >= 0 ? .systemGreen : .systemRed
    }
}
