//
//  BillRepository.swift
//  AccountBook
//

import CoreData
import Foundation

/// 账单与分类的统一仓储：封装 CoreData 增删改查
final class BillRepository {

    static let shared = BillRepository()

    private let stack = CoreDataStack.shared

    private init() {}

    // MARK: - Seed

    /// 首次启动写入内置默认分类（餐饮、购物、交通、工资、红包等）
    func seedDefaultCategoriesIfNeeded() {
        let ctx = stack.viewContext
        let count = (try? ctx.count(for: CategoryEntity.fetchRequest())) ?? 0
        guard count == 0 else { return }

        let expenseNames = ["餐饮", "购物", "交通", "娱乐", "医疗", "住房", "其他"]
        let incomeNames = ["工资", "红包", "投资", "兼职", "其他"]

        for name in expenseNames {
            let obj = CategoryEntity(context: ctx)
            obj.categoryName = name
            obj.type = BillType.expense.rawValue
        }
        for name in incomeNames {
            let obj = CategoryEntity(context: ctx)
            obj.categoryName = name
            obj.type = BillType.income.rawValue
        }
        stack.saveIfNeeded()
    }

    // MARK: - Category

    func fetchCategories(type: BillType) -> [CategoryEntity] {
        let req = CategoryEntity.fetchRequest()
        req.predicate = NSPredicate(format: "type == %d", type.rawValue)
        req.sortDescriptors = [NSSortDescriptor(key: "categoryName", ascending: true)]
        return (try? stack.viewContext.fetch(req)) ?? []
    }

    // MARK: - Bill

    func fetchAllBillsSorted() -> [Bill] {
        let req = Bill.fetchRequest()
        req.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: false),
            NSSortDescriptor(key: "id", ascending: false)
        ]
        return (try? stack.viewContext.fetch(req)) ?? []
    }

    /// 按「自然日」分组，组内按时间倒序
    func groupedBillsByDayDescending() -> [(day: Date, bills: [Bill])] {
        let bills = fetchAllBillsSorted()
        let calendar = Calendar.current
        var map: [Date: [Bill]] = [:]
        for bill in bills {
            guard let d = bill.date else { continue }
            let day = d.ab_startOfDay(in: calendar)
            map[day, default: []].append(bill)
        }
        let days = map.keys.sorted(by: >)
        return days.map { day in
            let rows = (map[day] ?? []).sorted {
                ($0.date ?? .distantPast) > ($1.date ?? .distantPast)
            }
            return (day, rows)
        }
    }

    func monthSummary(for monthAnchor: Date) -> (income: Double, expense: Double, balance: Double) {
        guard let interval = monthAnchor.ab_monthInterval() else { return (0, 0, 0) }
        let start = interval.start
        let end = interval.end
        let req = Bill.fetchRequest()
        req.predicate = NSPredicate(format: "date >= %@ AND date < %@", start as NSDate, end as NSDate)
        let bills = (try? stack.viewContext.fetch(req)) ?? []
        var income: Double = 0
        var expense: Double = 0
        for b in bills {
            if b.type == BillType.income.rawValue {
                income += b.amount
            } else {
                expense += b.amount
            }
        }
        return (income, expense, income - expense)
    }

    func categoryTotals(for monthAnchor: Date, type: BillType) -> [(name: String, total: Double)] {
        guard let interval = monthAnchor.ab_monthInterval() else { return [] }
        let start = interval.start
        let end = interval.end
        let req = Bill.fetchRequest()
        req.predicate = NSPredicate(format: "date >= %@ AND date < %@ AND type == %d", start as NSDate, end as NSDate, type.rawValue)
        let bills = (try? stack.viewContext.fetch(req)) ?? []
        var dict: [String: Double] = [:]
        for b in bills {
            let key = b.categoryName ?? "未分类"
            dict[key, default: 0] += b.amount
        }
        return dict.map { ($0.key, $0.value) }.sorted { $0.total > $1.total }
    }

    func createBill(type: BillType, categoryName: String, amount: Double, date: Date, remark: String?) {
        let ctx = stack.viewContext
        let bill = Bill(context: ctx)
        bill.id = UUID().uuidString
        bill.type = type.rawValue
        bill.categoryName = categoryName
        bill.amount = amount
        bill.date = date
        bill.remark = remark
        stack.saveIfNeeded()
        NotificationCenter.default.post(name: .accountBookDataDidChange, object: nil)
    }

    func deleteBill(_ bill: Bill) {
        stack.viewContext.delete(bill)
        stack.saveIfNeeded()
        NotificationCenter.default.post(name: .accountBookDataDidChange, object: nil)
    }
}
