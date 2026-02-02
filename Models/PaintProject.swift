import SwiftUI
import SwiftData

// MARK: - Paint Project Model
@Model
final class PaintProject {
    var id: UUID
    var name: String
    var createdAt: Date
    var updatedAt: Date

    // Stored as JSON data for rooms
    var roomsData: Data?

    init(name: String = "New Project") {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.updatedAt = Date()
        self.roomsData = nil
    }

    var rooms: [PaintRoom] {
        get {
            guard let data = roomsData else { return [] }
            return (try? JSONDecoder().decode([PaintRoom].self, from: data)) ?? []
        }
        set {
            roomsData = try? JSONEncoder().encode(newValue)
            updatedAt = Date()
        }
    }
}

// MARK: - Paint Room Model
struct PaintRoom: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var length: Double          // feet
    var width: Double           // feet
    var height: Double          // feet
    var doors: Int
    var windows: Int
    var coats: Int              // 1, 2, or 3
    var surfaceType: SurfaceType
    var includeCeiling: Bool
    var includeBaseboard: Bool
    var includePrimer: Bool

    // Pro: Custom door/window sizes (nil = use standard)
    var doorSize: Double?       // sq ft per door (standard: 20)
    var windowSize: Double?     // sq ft per window (standard: 15)

    init(
        name: String = "Room",
        length: Double = 12,
        width: Double = 10,
        height: Double = 8,
        doors: Int = 1,
        windows: Int = 2,
        coats: Int = 2,
        surfaceType: SurfaceType = .smooth,
        includeCeiling: Bool = false,
        includeBaseboard: Bool = false,
        includePrimer: Bool = false,
        doorSize: Double? = nil,
        windowSize: Double? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.length = length
        self.width = width
        self.height = height
        self.doors = doors
        self.windows = windows
        self.coats = coats
        self.surfaceType = surfaceType
        self.includeCeiling = includeCeiling
        self.includeBaseboard = includeBaseboard
        self.includePrimer = includePrimer
        self.doorSize = doorSize
        self.windowSize = windowSize
    }
}

// MARK: - Surface Type
enum SurfaceType: String, Codable, CaseIterable {
    case smooth = "Smooth"
    case textured = "Textured"
    case rough = "Rough"

    var multiplier: Double {
        switch self {
        case .smooth: return 1.0
        case .textured: return 1.2
        case .rough: return 1.3
        }
    }

    var icon: String {
        switch self {
        case .smooth: return "rectangle.fill"
        case .textured: return "rectangle.pattern.checkered"
        case .rough: return "square.grid.3x3.fill"
        }
    }
}

// MARK: - Paint Calculation Result
struct PaintCalculation {
    let wallArea: Double           // sq ft
    let wallGallons: Double
    let ceilingArea: Double        // sq ft
    let ceilingGallons: Double
    let trimArea: Double           // sq ft
    let trimGallons: Double
    let primerArea: Double         // sq ft
    let primerGallons: Double
    let totalGallons: Double

    // Rounded recommendations
    var wallGallonsRounded: Int { max(1, Int(ceil(wallGallons))) }
    var ceilingGallonsRounded: Int { ceilingGallons > 0 ? max(1, Int(ceil(ceilingGallons))) : 0 }
    var trimGallonsRounded: Int { trimGallons > 0 ? max(1, Int(ceil(trimGallons))) : 0 }
    var primerGallonsRounded: Int { primerGallons > 0 ? max(1, Int(ceil(primerGallons))) : 0 }

    // Cost calculation (Pro)
    var wallCost: Double?
    var ceilingCost: Double?
    var trimCost: Double?
    var primerCost: Double?
    var totalCost: Double?

    // MARK: - Coverage Rates (sq ft per gallon)
    static let wallCoverage: Double = 400
    static let ceilingCoverage: Double = 400
    static let trimCoverage: Double = 400
    static let primerCoverage: Double = 250

    // MARK: - Deductions (sq ft)
    static let doorDeduction: Double = 20   // Standard 3' x 6'8"
    static let windowDeduction: Double = 15 // Standard 3' x 5'

    // MARK: - Trim Calculations
    static let baseboardHeight: Double = 0.5 // feet (6 inches)
    static let doorTrimArea: Double = 10.5   // sq ft per door
    static let windowTrimArea: Double = 8.5  // sq ft per window

    // MARK: - Buffer
    static let buffer: Double = 1.1 // 10% extra

    // MARK: - Calculate for Single Room
    static func calculate(
        room: PaintRoom,
        wallPaintCost: Double? = nil,
        ceilingPaintCost: Double? = nil,
        trimPaintCost: Double? = nil,
        primerCost: Double? = nil
    ) -> PaintCalculation {
        // Wall area calculation
        let grossWallArea = 2 * (room.length * room.height) + 2 * (room.width * room.height)
        // Use custom sizes if provided (Pro), otherwise use standard deductions
        let doorSqFt = room.doorSize ?? doorDeduction
        let windowSqFt = room.windowSize ?? windowDeduction
        let deductions = Double(room.doors) * doorSqFt + Double(room.windows) * windowSqFt
        let netWallArea = max(0, grossWallArea - deductions)
        let adjustedWallArea = netWallArea * room.surfaceType.multiplier

        // Wall paint needed
        let wallPaintNeeded = (adjustedWallArea * Double(room.coats)) / wallCoverage * buffer
        let wallGallons = wallPaintNeeded

        // Ceiling calculation (Pro)
        var ceilingArea: Double = 0
        var ceilingGallons: Double = 0
        if room.includeCeiling {
            ceilingArea = room.length * room.width
            let adjustedCeilingArea = ceilingArea * room.surfaceType.multiplier
            ceilingGallons = (adjustedCeilingArea * Double(room.coats)) / ceilingCoverage * buffer
        }

        // Trim/baseboard calculation (Pro)
        var trimArea: Double = 0
        var trimGallons: Double = 0
        if room.includeBaseboard {
            // Baseboard: perimeter * height
            let perimeter = 2 * (room.length + room.width)
            let baseboardArea = perimeter * baseboardHeight

            // Door trim
            let doorTrimTotal = Double(room.doors) * doorTrimArea

            // Window trim
            let windowTrimTotal = Double(room.windows) * windowTrimArea

            trimArea = baseboardArea + doorTrimTotal + windowTrimTotal
            let adjustedTrimArea = trimArea * room.surfaceType.multiplier
            trimGallons = (adjustedTrimArea * Double(room.coats)) / trimCoverage * buffer
        }

        // Primer calculation (Pro)
        var primerArea: Double = 0
        var primerGallonsCalc: Double = 0
        if room.includePrimer {
            // Primer covers walls + ceiling if included
            primerArea = netWallArea
            if room.includeCeiling {
                primerArea += ceilingArea
            }
            let adjustedPrimerArea = primerArea * room.surfaceType.multiplier
            primerGallonsCalc = adjustedPrimerArea / primerCoverage * buffer
        }

        // Total
        let totalGallons = wallGallons + ceilingGallons + trimGallons + primerGallonsCalc

        // Cost calculations
        var wallCostTotal: Double? = nil
        var ceilingCostTotal: Double? = nil
        var trimCostTotal: Double? = nil
        var primerCostTotal: Double? = nil
        var totalCost: Double? = nil

        if let wpc = wallPaintCost {
            wallCostTotal = ceil(wallGallons) * wpc
        }
        if let cpc = ceilingPaintCost, room.includeCeiling {
            ceilingCostTotal = ceil(ceilingGallons) * cpc
        }
        if let tpc = trimPaintCost, room.includeBaseboard {
            trimCostTotal = ceil(trimGallons) * tpc
        }
        if let pc = primerCost, room.includePrimer {
            primerCostTotal = ceil(primerGallonsCalc) * pc
        }

        if wallCostTotal != nil || ceilingCostTotal != nil || trimCostTotal != nil || primerCostTotal != nil {
            let w: Double = wallCostTotal ?? 0
            let c: Double = ceilingCostTotal ?? 0
            let t: Double = trimCostTotal ?? 0
            let p: Double = primerCostTotal ?? 0
            totalCost = w + c + t + p
        }

        return PaintCalculation(
            wallArea: netWallArea,
            wallGallons: wallGallons,
            ceilingArea: ceilingArea,
            ceilingGallons: ceilingGallons,
            trimArea: trimArea,
            trimGallons: trimGallons,
            primerArea: primerArea,
            primerGallons: primerGallonsCalc,
            totalGallons: totalGallons,
            wallCost: wallCostTotal,
            ceilingCost: ceilingCostTotal,
            trimCost: trimCostTotal,
            primerCost: primerCostTotal,
            totalCost: totalCost
        )
    }

    // MARK: - Calculate for Multiple Rooms
    static func calculateTotal(
        rooms: [PaintRoom],
        wallPaintCost: Double? = nil,
        ceilingPaintCost: Double? = nil,
        trimPaintCost: Double? = nil,
        primerCost: Double? = nil
    ) -> PaintCalculation {
        var totalWallArea: Double = 0
        var totalWallGallons: Double = 0
        var totalCeilingArea: Double = 0
        var totalCeilingGallons: Double = 0
        var totalTrimArea: Double = 0
        var totalTrimGallons: Double = 0
        var totalPrimerArea: Double = 0
        var totalPrimerGallons: Double = 0

        for room in rooms {
            let calc = calculate(room: room)
            totalWallArea += calc.wallArea
            totalWallGallons += calc.wallGallons
            totalCeilingArea += calc.ceilingArea
            totalCeilingGallons += calc.ceilingGallons
            totalTrimArea += calc.trimArea
            totalTrimGallons += calc.trimGallons
            totalPrimerArea += calc.primerArea
            totalPrimerGallons += calc.primerGallons
        }

        let totalGallons = totalWallGallons + totalCeilingGallons + totalTrimGallons + totalPrimerGallons

        // Cost calculations
        var wallCostTotal: Double? = nil
        var ceilingCostTotal: Double? = nil
        var trimCostTotal: Double? = nil
        var primerCostTotal: Double? = nil
        var totalCost: Double? = nil

        if let wpc = wallPaintCost {
            wallCostTotal = ceil(totalWallGallons) * wpc
        }
        if let cpc = ceilingPaintCost, totalCeilingGallons > 0 {
            ceilingCostTotal = ceil(totalCeilingGallons) * cpc
        }
        if let tpc = trimPaintCost, totalTrimGallons > 0 {
            trimCostTotal = ceil(totalTrimGallons) * tpc
        }
        if let pc = primerCost, totalPrimerGallons > 0 {
            primerCostTotal = ceil(totalPrimerGallons) * pc
        }

        if wallCostTotal != nil || ceilingCostTotal != nil || trimCostTotal != nil || primerCostTotal != nil {
            let w: Double = wallCostTotal ?? 0
            let c: Double = ceilingCostTotal ?? 0
            let t: Double = trimCostTotal ?? 0
            let p: Double = primerCostTotal ?? 0
            totalCost = w + c + t + p
        }

        return PaintCalculation(
            wallArea: totalWallArea,
            wallGallons: totalWallGallons,
            ceilingArea: totalCeilingArea,
            ceilingGallons: totalCeilingGallons,
            trimArea: totalTrimArea,
            trimGallons: totalTrimGallons,
            primerArea: totalPrimerArea,
            primerGallons: totalPrimerGallons,
            totalGallons: totalGallons,
            wallCost: wallCostTotal,
            ceilingCost: ceilingCostTotal,
            trimCost: trimCostTotal,
            primerCost: primerCostTotal,
            totalCost: totalCost
        )
    }
}

// MARK: - Input Configuration
struct InputConfig: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let unit: String
    let range: ClosedRange<Double>
    let step: Double

    static let roomLength = InputConfig(
        title: "Length",
        icon: "arrow.left.and.right",
        unit: "feet",
        range: 1...100,
        step: 1
    )

    static let roomWidth = InputConfig(
        title: "Width",
        icon: "arrow.up.and.down.and.arrow.left.and.right",
        unit: "feet",
        range: 1...100,
        step: 1
    )

    static let roomHeight = InputConfig(
        title: "Height",
        icon: "arrow.up.and.down",
        unit: "feet",
        range: 6...20,
        step: 0.5
    )

    static let doors = InputConfig(
        title: "Doors",
        icon: "door.left.hand.closed",
        unit: "",
        range: 0...10,
        step: 1
    )

    static let windows = InputConfig(
        title: "Windows",
        icon: "window.vertical.closed",
        unit: "",
        range: 0...20,
        step: 1
    )
}
