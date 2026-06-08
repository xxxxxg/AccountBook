//
//  BillTableViewCell.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 账单列表行：分类图标/名称、金额、时间、备注
final class BillTableViewCell: UITableViewCell {

    static let reuseId = "BillTableViewCell"

    private lazy var iconView: UIImageView = {
        let v = UIImageView()
        v.contentMode = .scaleAspectFit
        v.tintColor = .secondaryLabel
        return v
    }()

    private lazy var categoryLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 16, weight: .semibold)
        l.textColor = .label
        return l
    }()

    private lazy var timeLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = .secondaryLabel
        return l
    }()

    private lazy var remarkLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 13, weight: .regular)
        l.textColor = .tertiaryLabel
        l.numberOfLines = 2
        return l
    }()

    private lazy var amountLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 17, weight: .semibold)
        l.textAlignment = .right
        return l
    }()

    private lazy var textStack: UIStackView = {
        let s = UIStackView(arrangedSubviews: [categoryLabel, timeLabel, remarkLabel])
        s.axis = .vertical
        s.spacing = 4
        s.alignment = .leading
        return s
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        contentView.addSubview(iconView)
        contentView.addSubview(textStack)
        contentView.addSubview(amountLabel)

        iconView.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }
        textStack.snp.makeConstraints { make in
            make.left.equalTo(iconView.snp.right).offset(12)
            make.top.equalToSuperview().offset(12)
            make.bottom.equalToSuperview().offset(-12)
        }
        amountLabel.snp.makeConstraints { make in
            make.left.greaterThanOrEqualTo(textStack.snp.right).offset(12)
            make.right.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(bill: Bill) {
        let name = bill.categoryName ?? "未分类"
        categoryLabel.text = name
        iconView.image = CategoryIconMapper.image(for: name, pointSize: 20)
        if let d = bill.date {
            timeLabel.text = d.ab_timeString()
        } else {
            timeLabel.text = ""
        }
        let remark = (bill.remark ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        remarkLabel.text = remark.isEmpty ? " " : remark
        remarkLabel.textColor = remark.isEmpty ? .clear : .tertiaryLabel

        let isIncome = bill.type == BillType.income.rawValue
        amountLabel.textColor = isIncome ? .systemGreen : .systemRed
        amountLabel.text = bill.amount.ab_moneyDisplayString(showPlusForIncome: isIncome)
    }
}
