//
//  HomeModels.swift
//  Crest
//
//  Data models for Home dashboard: daily habit progress and leaderboard overtake nudges.
//  (PRD §F20 & Design System §8.1).
//

import Foundation

public struct TodayHabitProgressItem: Codable, Equatable {
    public let habitId: Int64
    public let key: String
    public let displayName: String
    public let unit: String
    public let dailyCPCap: Int
    public let currentQuantity: Double
    public let cpEarnedToday: Int

    enum CodingKeys: String, CodingKey {
        case habitId = "habit_id"
        case key
        case displayName = "display_name"
        case unit
        case dailyCPCap = "daily_kp_cap"
        case currentQuantity = "current_quantity"
        case cpEarnedToday = "kp_earned_today"
    }
}

public struct TodayHabitProgressResponse: Codable, Equatable {
    public let dayLocal: String
    public let todayCP: Int
    public let habits: [TodayHabitProgressItem]

    enum CodingKeys: String, CodingKey {
        case dayLocal = "day_local"
        case todayCP = "today_kp"
        case habits
    }

    public init(dayLocal: String = "", todayCP: Int = 0, habits: [TodayHabitProgressItem] = []) {
        self.dayLocal = dayLocal
        self.todayCP = todayCP
        self.habits = habits
    }
}

public struct DailyHabitProgress: Identifiable, Equatable {
    public let id: Int64
    public let key: String
    public let displayName: String
    public let iconName: String
    public let currentQuantity: Double
    public let targetQuantity: Double
    public let unit: String
    public let cpEarnedToday: Int
    public let dailyCPCap: Int

    public init(
        id: Int64,
        key: String,
        displayName: String,
        iconName: String,
        currentQuantity: Double,
        targetQuantity: Double,
        unit: String,
        cpEarnedToday: Int,
        dailyCPCap: Int
    ) {
        self.id = id
        self.key = key
        self.displayName = displayName
        self.iconName = iconName
        self.currentQuantity = currentQuantity
        self.targetQuantity = targetQuantity
        self.unit = unit
        self.cpEarnedToday = cpEarnedToday
        self.dailyCPCap = dailyCPCap
    }

    public var isCompleted: Bool {
        currentQuantity >= targetQuantity
    }

    public var progress: Double {
        guard targetQuantity > 0 else { return 0 }
        return min(1.0, currentQuantity / targetQuantity)
    }

    public var formattedCurrentQuantity: String {
        if unit == "count" {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: Int(currentQuantity))) ?? "\(Int(currentQuantity))"
        } else if unit == "ml" {
            return "\(Int(currentQuantity)) ml"
        } else if unit == "minutes" {
            return "\(Int(currentQuantity)) min"
        } else if unit == "hours" {
            return String(format: "%.1fh", currentQuantity)
        } else {
            return String(format: "%.1f %@", currentQuantity, unit)
        }
    }

    public var formattedTargetQuantity: String {
        if unit == "count" {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.string(from: NSNumber(value: Int(targetQuantity))) ?? "\(Int(targetQuantity))"
        } else if unit == "ml" {
            return "\(Int(targetQuantity)) ml"
        } else if unit == "minutes" {
            return "\(Int(targetQuantity)) min"
        } else if unit == "hours" {
            return String(format: "%.0fh", targetQuantity)
        } else {
            return String(format: "%.1f %@", targetQuantity, unit)
        }
    }
}

public struct LeaderboardOvertakeNudge: Equatable {
    public let cityName: String
    public let currentRank: Int
    public let rankChange: Int // e.g. +3 or -1
    public let targetRivalUsername: String
    public let cpNeededToOvertake: Int

    public init(
        cityName: String,
        currentRank: Int,
        rankChange: Int,
        targetRivalUsername: String,
        cpNeededToOvertake: Int
    ) {
        self.cityName = cityName
        self.currentRank = currentRank
        self.rankChange = rankChange
        self.targetRivalUsername = targetRivalUsername
        self.cpNeededToOvertake = cpNeededToOvertake
    }
}
