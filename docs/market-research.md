# Paint Calculator Pro - Market Research & Product Specification

## Executive Summary

Paint Calculator Pro is a mobile app that helps DIY homeowners accurately calculate how much paint they need for their projects. It fills a gap in the market where existing apps have poor UX, calculation errors, and lack visualization features.

This app follows the same successful model as Deck Calculator and Fence Calculator - targeting DIY homeowners with a freemium model and Pro subscription.

---

## Market Analysis

### Target Audience

**Primary:** DIY Homeowners
- Paint 1-2 rooms at a time
- Want simple, accurate calculations
- Willing to pay $5-10 for a quality tool
- Higher frequency than deck/fence projects

**Secondary:** Landlords & Property Managers
- Multiple units to maintain
- Need cost estimation for budgeting
- Value saving projects for future reference

### Market Size

- Home improvement market continues to grow
- Painting is one of the most common DIY projects
- Higher frequency than construction projects (people repaint every 5-7 years)
- Lower barrier to entry = larger potential user base

---

## Competitive Analysis

### Current Apps on iOS App Store

| App | Rating | Price | Pros | Cons |
|-----|--------|-------|------|------|
| Paint Calculator Plus | Good | Free | Multiple surfaces, metric/imperial | Basic UI, no visualization |
| Paint Calc | OK | Free + Pro | Simple to use | Ads, limited features |
| Paint Estimator Pro | 2.0/5 | Free | Professional features | Poor reviews, buggy |
| Room Paint Estimator | Basic | Free | Privacy-focused | Very simple, limited |
| PaintPlanner | OK | Free | Clean design | Limited calculations |

### Key Competitor Weaknesses

1. **Calculation Errors**
   - "Length=1, width=0, height=1, app calcs area=2 sqft. WRONG!"
   - LiDAR conversion factors are "amazingly wrong"

2. **Confusing Interface**
   - "Totally can not work with this app - highly confusing"
   - "Only uses gallons which I'm not familiar with"

3. **Limited Input Options**
   - "The area calculator only lets you input two dimensions"
   - "You have to calculate area manually then feed it"

4. **Bugs & Instability**
   - "Can't save more than one project"
   - "So many glitches it shouldn't even be considered a beta"

5. **No Visualization**
   - No app offers a visual preview like Deck Calculator does

### Major Brand Apps (Color Focused)

- **Sherwin-Williams ColorSnap** - AR color visualization
- **Benjamin Moore Color Portfolio** - Photo color matching
- **Behr ColorSmart** - Gallery color testing

**Note:** These focus on COLOR selection, not paint QUANTITY calculation. They are not direct competitors.

---

## User Pain Points

### From App Store Reviews

> "Good concept, but you gotta get the math right."

> "The area calculator only lets you input two dimensions. For a whole room you have to do [(L x 2) + (W x 2)] × H manually. Ideally, the program should take the LxWxH measurement and return wall sq ft and ceiling sq ft separately."

> "Only uses gallons which I'm not familiar with. Include litres."

> "Only needs measurements in feet."

> "Can not save more than one project."

### From DIY Forums & Articles

> "No one wants to run to the store in the middle of a project while covered in paint."

> "If you bought paint that was custom mixed, you might have to wait for the same color to be mixed again and hope that it's close enough."

> "It's always better to have more than less, especially when you are in the middle of a project."

> "If you are buying paint from Home Depot or Lowe's, keep in mind that you can't return it – even the unopened cans."

### Common DIY Mistakes Related to Paint Quantity

1. **Running out of paint mid-project** - Most frustrating issue
2. **Buying too much paint** - Waste of money, can't return custom colors
3. **Not accounting for multiple coats** - Usually need 2 coats minimum
4. **Forgetting primer** - Different coverage rate than paint
5. **Not adjusting for texture** - Textured walls need 20% more paint
6. **Different colors for trim** - Separate calculation needed

---

## Feature Requirements

### Free Features (Core Calculator)

| Feature | Description | Priority |
|---------|-------------|----------|
| Room Dimensions | Enter length, width, height | Must Have |
| Wall Area Calculation | Auto-calculate total wall area | Must Have |
| Door Deductions | Subtract 20 sq ft per door | Must Have |
| Window Deductions | Subtract 15 sq ft per window | Must Have |
| Number of Coats | Select 1, 2, or 3 coats | Must Have |
| Gallons Needed | Display paint quantity result | Must Have |
| Coverage Rate | Default 400 sq ft/gallon, adjustable | Should Have |

### Pro Features ($4.99 Lifetime / $1.99 Monthly)

| Feature | Description | Priority |
|---------|-------------|----------|
| Ceiling Calculation | Separate ceiling paint estimate | Must Have |
| Trim/Baseboard Calculation | Linear feet to gallons for trim | Must Have |
| Multiple Rooms | Add multiple rooms, see total | Must Have |
| Cost Estimation | Enter price/gallon, see total cost | Must Have |
| Surface Texture | Smooth, textured, rough (+20%) | Should Have |
| Primer Calculator | Separate primer estimate (different coverage) | Should Have |
| Metric/Imperial Toggle | Switch between units | Should Have |
| Save Projects | Save and load calculations | Should Have |
| Share Material List | Export/share paint shopping list | Should Have |
| Room Visualization | 2D preview showing walls, doors, windows | Nice to Have |
| Paint Brand Presets | Coverage rates for major brands | Nice to Have |

### Calculation Logic

#### Wall Area
```
Total Wall Area = 2 × (Length × Height) + 2 × (Width × Height)
```

#### Deductions
```
Door: 20 sq ft each (standard 3' × 6'8")
Window: 15 sq ft each (standard 3' × 5')
```

#### Paint Needed
```
Net Area = Total Wall Area - Door Deductions - Window Deductions
Adjusted Area = Net Area × Texture Multiplier (1.0 smooth, 1.2 textured)
Paint Needed = (Adjusted Area × Number of Coats) / Coverage Rate
Final Amount = Paint Needed × 1.1 (10% buffer)
```

#### Coverage Rates
```
Wall Paint: 350-400 sq ft/gallon
Ceiling Paint: 350-400 sq ft/gallon
Trim Paint: 375-425 sq ft/gallon
Primer: 200-300 sq ft/gallon
```

#### Trim Calculation
```
Baseboard Linear Feet × 0.5 ft height = Baseboard Area
Door Trim: ~21 linear feet per door × 0.5 ft = 10.5 sq ft per door
Window Trim: ~17 linear feet per window × 0.5 ft = 8.5 sq ft per window
```

---

## User Interface Design

### Design System

Reuse Deck Calculator design system:
- Same color palette (slate blue theme with dark mode support)
- Same typography and spacing
- Same card-based layout
- Same input controls (sliders + tap for manual entry)

### Screen Flow

1. **Main Calculator**
   - Room name (optional)
   - Length, Width, Height inputs
   - Number of doors
   - Number of windows
   - Number of coats
   - Surface type selector

2. **Results Card**
   - Wall paint needed (gallons)
   - Ceiling paint needed (Pro)
   - Trim paint needed (Pro)
   - Primer needed (Pro)
   - Total cost estimate (Pro)

3. **Room Visualization (Pro)**
   - 2D top-down view of room
   - Walls shown with door/window cutouts
   - Color-coded legend

4. **Multiple Rooms (Pro)**
   - Add room button
   - Room list with individual totals
   - Grand total summary

5. **Projects (Pro)**
   - Save current project
   - Load saved projects
   - Delete projects

6. **Settings**
   - Unit preference (Imperial/Metric)
   - Default coverage rates
   - Privacy policy
   - Support

---

## Monetization Strategy

### Pricing

| Tier | Price | Features |
|------|-------|----------|
| Free | $0 | Basic wall calculator, single room |
| Pro Monthly | $1.99/mo | All features |
| Pro Lifetime | $4.99 | All features forever |

### Revenue Projections

Based on Deck Calculator model:
- Conversion rate: 5-10% of users upgrade to Pro
- Lifetime vs Monthly: 70% choose lifetime
- Average revenue per user: ~$0.35-0.50

---

## App Store Optimization (ASO)

### App Name Options
- Paint Calculator Pro
- Paint Estimator - Room Calculator
- Paint Calculator & Cost Estimator

### Keywords (100 characters)
```
paint,calculator,estimator,room,wall,gallon,coverage,primer,DIY,home,improvement,ceiling,trim,cost
```

### Subtitle Options
- "Room Paint & Cost Estimator"
- "How Much Paint Do I Need?"
- "Wall, Ceiling & Trim Calculator"

### Key Differentiators for Marketing
1. "Calculate walls, ceiling, AND trim in one app"
2. "Never run out of paint mid-project again"
3. "See exactly how much paint you need"
4. "Includes primer calculation"
5. "Save money - buy the right amount"

---

## Development Timeline

### Phase 1: MVP (Week 1)
- [ ] Project setup (SwiftUI + SwiftData)
- [ ] Design system integration
- [ ] Basic wall calculator
- [ ] Results display
- [ ] Unit conversion

### Phase 2: Core Features (Week 2)
- [ ] Ceiling calculation
- [ ] Trim calculation
- [ ] Door/window deductions
- [ ] Surface texture adjustment
- [ ] Number of coats

### Phase 3: Pro Features (Week 3)
- [ ] Multiple rooms
- [ ] Cost estimation
- [ ] Primer calculator
- [ ] Save/load projects
- [ ] Share functionality

### Phase 4: Polish (Week 4)
- [ ] Room visualization
- [ ] Settings screen
- [ ] Onboarding flow
- [ ] StoreKit integration
- [ ] App Store assets

---

## Technical Architecture

### Models

```swift
// Room model
struct PaintRoom {
    var name: String
    var length: Double  // feet
    var width: Double   // feet
    var height: Double  // feet
    var doors: Int
    var windows: Int
    var coats: Int
    var surfaceType: SurfaceType
    var includeCeiling: Bool
    var includeBaseboard: Bool
}

enum SurfaceType: String, CaseIterable {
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
}

// Calculation result
struct PaintCalculation {
    let wallGallons: Double
    let ceilingGallons: Double
    let trimGallons: Double
    let primerGallons: Double
    let totalGallons: Double
    let totalCost: Double?
}
```

### Persistence

- SwiftData for project storage
- @AppStorage for preferences
- Same pattern as Deck Calculator

---

## Cross-Promotion Strategy

### In-App Links

Add "More Apps" section in Settings:
- Deck Calculator
- Fence Calculator
- Paint Calculator

### App Store

- Use same developer account
- Similar app icon style (tool-themed)
- Consistent branding

### Future Suite

Potential future apps:
- Concrete Calculator
- Flooring Calculator
- Shed Calculator
- Retaining Wall Calculator

---

## Success Metrics

### Launch Goals (First 30 Days)
- 500+ downloads
- 4.5+ star rating
- 5% Pro conversion rate

### Growth Goals (First 90 Days)
- 2,000+ downloads
- 50+ Pro subscribers
- Featured in "Home Improvement" category

---

## Research Sources

- [Paint Talk Forum - Apps for Painters](https://www.painttalk.com/threads/apps-for-painters.97614/)
- [Common Painting Mistakes - DIY Playbook](https://thediyplaybook.com/rookie-mistakes-painting/)
- [Lowe's Paint Calculator](https://www.lowes.com/n/calculators/paint-calculator)
- [This Old House - How Much Paint Do I Need](https://www.thisoldhouse.com/painting/21097077/how-much-paint-do-i-need)
- [Benjamin Moore Paint Calculator](https://www.benjaminmoore.com/en-us/paint-calculator)
- [Family Handyman - Painting Mistakes](https://www.familyhandyman.com/list/house-painting-mistakes-almost-everyone-makes-and-how-to-avoid-them/)
- [Paint Calculator Plus - App Store](https://apps.apple.com/us/app/paint-calculator-plus/id1639463551)
- [Contractor Talk Forum](https://www.contractortalk.com/threads/my-review-of-paint-estimator-pro.6589/)

---

*Document created: January 2025*
*Last updated: January 2025*
