//
//  AddBillCategoryCollectionCell.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 新增记账页：分类宫格单元
final class AddBillCategoryCollectionCell: UICollectionViewCell {

    static let reuseId = "AddBillCategoryCollectionCell"

    private lazy var container: UIView = {
        let v = UIView()
        v.backgroundColor = .secondarySystemGroupedBackground
        v.layer.cornerRadius = 10
        v.clipsToBounds = true
        return v
    }()

    private lazy var titleLabel: UILabel = {
        let l = UILabel()
        l.font = .systemFont(ofSize: 14, weight: .medium)
        l.textColor = .label
        l.textAlignment = .center
        l.numberOfLines = 2
        return l
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(container)
        container.addSubview(titleLabel)
        container.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        titleLabel.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(6)
            make.right.equalToSuperview().offset(-6)
            make.centerY.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(name: String, selected: Bool) {
        titleLabel.text = name
        container.layer.borderWidth = selected ? 2 : 0
        container.layer.borderColor = selected ? UIColor.systemBlue.cgColor : nil
        container.backgroundColor = selected ? UIColor.systemBlue.withAlphaComponent(0.10) : .secondarySystemGroupedBackground
    }
}
