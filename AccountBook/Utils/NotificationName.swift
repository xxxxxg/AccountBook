//
//  NotificationName.swift
//  AccountBook
//

import Foundation

extension Notification.Name {
    /// 账单或分类数据发生变更，用于跨页面刷新 UI
    static let accountBookDataDidChange = Notification.Name("AccountBookDataDidChange")
}
