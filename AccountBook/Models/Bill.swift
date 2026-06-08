//
//  Bill.swift
//  AccountBook
//

import Foundation
import CoreData

@objc(Bill)
public class Bill: NSManagedObject {}

extension Bill {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Bill> {
        NSFetchRequest<Bill>(entityName: "Bill")
    }

    @NSManaged public var amount: Double
    @NSManaged public var categoryName: String?
    @NSManaged public var date: Date?
    @NSManaged public var id: String?
    @NSManaged public var remark: String?
    @NSManaged public var type: Int16
}

enum BillType: Int16 {
    case expense = 0
    case income = 1
}
