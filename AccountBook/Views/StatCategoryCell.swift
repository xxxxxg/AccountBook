//
//  StatCategoryCell.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 统计页：分类名称 + 汇总金额
final class StatCategoryCell: UITableViewCell {

    static let reuseId = "StatCategoryCell"

    private lazy var nameLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .regular)
        l.textColor = .label
        return l
    }()

    private lazy var amountLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .semibold)
        l.textAlignment = .right
        return l
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        contentView.addSubview(nameLabel)
        contentView.addSubview(amountLabel)
        nameLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
        }
        amountLabel.snp.makeConstraints { make in
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.left.greaterThanOrEqualTo(nameLabel.snp.right).offset(12)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(name: String, total: Double, isIncome: Bool) {
        nameLabel.text = name
        amountLabel.text = total.ab_moneyDisplayString(showPlusForIncome: isIncome)
        amountLabel.textColor = isIncome ? .systemGreen : .systemRed
    }
}
