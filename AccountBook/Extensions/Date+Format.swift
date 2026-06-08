//
//  Date+Format.swift
//  AccountBook
//

import Foundation

extension Date {

    private static let calendarDayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月d日"
        return f
    }()

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let monthTitleFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月"
        return f
    }()

    /// 账单列表分组标题：yyyy年M月d日
    func ab_groupTitleString() -> String {
        Date.calendarDayFormatter.string(from: self)
    }

    /// 列表行时间展示
    func ab_timeString() -> String {
        Date.timeFormatter.string(from: self)
    }

    /// 统计页月份标题
    func ab_monthTitleString() -> String {
        Date.monthTitleFormatter.string(from: self)
    }

    /// 当天开始（用于分组）
    func ab_startOfDay(in calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: self)
    }

    /// 当月区间
    func ab_monthInterval(in calendar: Calendar = .current) -> (start: Date, end: Date)? {
        guard let interval = calendar.dateInterval(of: .month, for: self) else { return nil }
        return (interval.start, interval.end)
    }
}
