//
//  Double+Money.swift
//  AccountBook
//

import Foundation

extension Double {

    /// 金额展示：¥12.34
    func ab_moneyDisplayString(showPlusForIncome: Bool = false) -> String {
        let sign: String
        if showPlusForIncome && self > 0 {
            sign = "+"
        } else {
            sign = self < 0 ? "-" : ""
        }
        let value = abs(self)
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.minimumFractionDigits = 2
        nf.maximumFractionDigits = 2
        let num = nf.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
        return "\(sign)¥\(num)"
    }
}
