//
//  ProcessStatus.swift
//  Assignment4
//
//  Created by Syed on 2025-11-28.
//

import SwiftUI

enum ProcessStatus: String, CaseIterable, Identifiable {
    case awaited = "AWAITED"
    case failedToReach = "FAILEDTOREACH"
    case onboarded = "ONBOARDED"
    case inProcess = "INPROCESS"
    case completed = "COMPLETED"
    case denied = "DENIED"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .awaited: return "Awaited"
        case .failedToReach: return "Failed To Reach"
        case .onboarded: return "Onboarded"
        case .inProcess: return "In Process"
        case .completed: return "Completed"
        case .denied: return "Denied"
        }
    }
    
    var color: Color {
        switch self {
        case .awaited: return Color.yellow.opacity(0.4)
        case .failedToReach: return Color.red.opacity(0.2)
        case .onboarded: return Color.green.opacity(0.3)
        case .inProcess: return Color.green.opacity(0.5)
        case .completed: return Color.green.opacity(0.8)
        case .denied: return Color.red
        }
    }
}

