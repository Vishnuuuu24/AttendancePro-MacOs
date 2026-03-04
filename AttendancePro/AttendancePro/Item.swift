//
//  Item.swift
//  AttendancePro
//
//  Created by Vishnu Vardhan on 28/2/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
