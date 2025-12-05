//
//  String_Extension.swift
//  InfoNow
//
//  Created by Stefan kund on 16/10/2025.
//

import Foundation

extension String {
    
    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.timeZone = TimeZone(identifier: "FR")
        return f
    }()
    
    private static let displayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        f.locale = .current
        return f
    }()
    
    var timeFormater: String {
        
        guard let date = Self.isoFormatter.date(from: self) else {
            return ""
        }
        
        if date.isToday {
            
            let duration = abs(date.timeIntervalSinceNow)
            
            let hours = duration / 3600
            let minutes = duration / 60
            
            let isHour = hours >= 1
            let prefixKey = isHour ? "TX_0004" : "TX_0003"
            let prefix = NSLocalizedString(prefixKey, comment: "")
            let value = String(format: "%.0f", isHour ? hours : minutes)
            
            return String.localizedStringWithFormat(
                NSLocalizedString("TX_0002", comment: ""),
                value,
                prefix
            )
        }
        
        return Self.displayFormatter.string(from: date)
    }
}
