//
//  CarProgressModel.swift
//  Trendsetterz
//
//  Created by Ramone Hayes on 2/5/26.
//

import Foundation
import SwiftData

@Model
class CarProgress {
    var id: UUID
    var createdAt: Date
    var modificationTitle: String
    var note: String
    var beforeImage: String  // Filename
    var afterImage: String   // Filename
    
    // Car details
    var carMake: String
    var carModel: String
    var carYear: String
    
    // 🆕 Track who posted this car build progress
    var userID: String = ""  // Apple User ID of the person who posted
    
    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        modificationTitle: String,
        note: String,
        beforeImage: String,
        afterImage: String,
        carMake: String = "",
        carModel: String = "",
        carYear: String = "",
        userID: String = ""
    ) {
        self.id = id
        self.createdAt = createdAt
        self.modificationTitle = modificationTitle
        self.note = note
        self.beforeImage = beforeImage
        self.afterImage = afterImage
        self.carMake = carMake
        self.carModel = carModel
        self.carYear = carYear
        self.userID = userID
    }
}
