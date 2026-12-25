import SwiftUI

public enum SpideySuitType: String, CaseIterable, Identifiable {
    case natural = "natural"
    case ironSpider = "iron_spider"
    case milesMorales = "miles_morales"
    case classic = "classic"
    case symbiote = "symbiote"
    case spider2099 = "spider_2099"
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .natural:
            return "Natural"
        case .ironSpider:
            return "Iron Spider"
        case .milesMorales:
            return "Miles Morales"
        case .classic:
            return "Classic 1962"
        case .symbiote:
            return "Symbiote"
        case .spider2099:
            return "Spider-Man 2099"
        }
    }
    
    public var shortBadge: String {
        switch self {
        case .natural:
            return "MIRROR"
        case .ironSpider:
            return "NANOTECH"
        case .milesMorales:
            return "SPIDER-VERSE"
        case .classic:
            return "ORIGINAL"
        case .symbiote:
            return "ALIEN"
        case .spider2099:
            return "CYBER"
        }
    }
    
    public var iconName: String {
        switch self {
        case .natural:
            return "person.fill"
        case .ironSpider:
            return "hexagon.fill"
        case .milesMorales:
            return "bolt.fill"
        case .classic:
            return "shield.fill"
        case .symbiote:
            return "drop.fill"
        case .spider2099:
            return "antenna.radiowaves.left.and.right"
        }
    }
    
    public var primaryColor: Color {
        switch self {
        case .natural:
            return Color.white
        case .ironSpider:
            return Color(red: 0.85, green: 0.12, blue: 0.16) // Iron Red
        case .milesMorales:
            return Color(red: 0.10, green: 0.10, blue: 0.12) // Matte Black
        case .classic:
            return Color(red: 0.90, green: 0.15, blue: 0.15) // Classic Crimson
        case .symbiote:
            return Color(red: 0.05, green: 0.05, blue: 0.07) // Deep Onyx
        case .spider2099:
            return Color(red: 0.08, green: 0.15, blue: 0.40) // Midnight Blue
        }
    }
    
    public var accentColor: Color {
        switch self {
        case .natural:
            return Color.cyan
        case .ironSpider:
            return Color(red: 1.0, green: 0.80, blue: 0.20) // Gold
        case .milesMorales:
            return Color(red: 1.0, green: 0.10, blue: 0.25) // Spraypaint Crimson
        case .classic:
            return Color(red: 0.15, green: 0.35, blue: 0.85) // Classic Blue
        case .symbiote:
            return Color.white // White Alien Spider
        case .spider2099:
            return Color(red: 1.0, green: 0.10, blue: 0.25) // Neon Red Cyber
        }
    }
    
    public var lensGlowColor: Color {
        switch self {
        case .natural:
            return Color.clear
        case .ironSpider:
            return Color(red: 0.30, green: 0.85, blue: 1.0) // Arc Reactor Cyan
        case .milesMorales:
            return Color.white
        case .classic:
            return Color.white
        case .symbiote:
            return Color.white
        case .spider2099:
            return Color(red: 1.0, green: 0.20, blue: 0.30) // Laser Red
        }
    }
}
