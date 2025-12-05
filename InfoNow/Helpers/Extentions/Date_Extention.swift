//
//  Date_Extention.swift
//  InfoNow
//
//  Created by Stefan kund on 16/10/2025.
//

import Foundation

extension Date {
    
    private static let calendar = Calendar.current
    
    var isToday: Bool {
        return Self.calendar.isDateInToday(self)
    }
}
