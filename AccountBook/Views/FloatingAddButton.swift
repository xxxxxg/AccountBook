//
//  FloatingAddButton.swift
//  AccountBook
//

import UIKit
import SnapKit

/// 右下角「记一笔」圆形悬浮按钮
final class FloatingAddButton: UIButton {

    override init(frame: CGRect) {
        super.init(frame: frame)
        setTitle("记一笔", for: .normal)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        backgroundColor = .systemBlue
        layer.cornerRadius = 28
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.18
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 4)
        contentEdgeInsets = UIEdgeInsets(top: 0, left: 18, bottom: 0, right: 18)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
    }
}
