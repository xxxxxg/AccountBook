//
//  CategoryIconMapper.swift
//  AccountBook
//

import UIKit

enum CategoryIconMapper {

    static func symbolName(for categoryName: String?) -> String {
        guard let name = categoryName, !name.isEmpty else { return "questionmark.circle" }
        switch name {
        case "餐饮": return "fork.knife"
        case "购物": return "bag"
        case "交通": return "car"
        case "娱乐": return "gamecontroller"
        case "医疗": return "cross.case"
        case "住房": return "house"
        case "工资": return "dollarsign.circle"
        case "红包": return "gift"
        case "投资": return "chart.line.uptrend.xyaxis"
        case "兼职": return "briefcase"
        case "其他": return "ellipsis.circle"
        default: return "tag"
        }
    }

    static func image(for categoryName: String?, pointSize: CGFloat = 22) -> UIImage? {
        UIImage(systemName: symbolName(for: categoryName), withConfiguration: UIImage.SymbolConfiguration(pointSize: pointSize, weight: .medium))
    }
}
