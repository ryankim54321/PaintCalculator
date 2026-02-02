import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showPaywall = false
    @State private var showSettings = false
    @State private var showProjects = false
    @State private var showSaveAlert = false
    @State private var projectName = ""
    @AppStorage("isPro") private var isPro = false

    // Loaded project state
    @State private var loadedProject: PaintProject?

    // Reference to current room for saving
    @State private var currentRoomForSave: PaintRoom?

    var body: some View {
        NavigationStack {
            CalculatorView(
                isPro: isPro,
                onUnlockPro: { showPaywall = true },
                loadedProject: $loadedProject,
                currentRoomForSave: $currentRoomForSave
            )
            .toolbar {
                // Left side: Settings + Folder (Pro)
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: Design.Spacing.sm) {
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(Design.Colors.textSecondary)
                        }

                        if isPro {
                            Button(action: { showProjects = true }) {
                                Image(systemName: "folder.fill")
                                    .foregroundStyle(Design.Colors.primary)
                            }
                        }
                    }
                }

                // Right side: Save (Pro) + Pro Badge - only show when Pro
                if isPro {
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack(spacing: Design.Spacing.sm) {
                            Button(action: { showSaveAlert = true }) {
                                Image(systemName: "square.and.arrow.down.fill")
                                    .foregroundStyle(Design.Colors.primary)
                            }

                            Text("PRO")
                                .font(Design.Typography.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, Design.Spacing.sm)
                                .padding(.vertical, Design.Spacing.xs)
                                .background(Capsule().fill(Design.Colors.proBadge))
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView(isPro: $isPro)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(isPro: $isPro)
        }
        .sheet(isPresented: $showProjects) {
            ProjectsListView { project in
                loadedProject = project
            }
        }
        .alert("Save Project", isPresented: $showSaveAlert) {
            TextField("Project Name", text: $projectName)
            Button("Cancel", role: .cancel) {
                projectName = ""
            }
            Button("Save") {
                saveProject()
            }
        } message: {
            Text("Enter a name for this project")
        }
    }

    private func saveProject() {
        guard let room = currentRoomForSave else { return }
        let name = projectName.isEmpty ? "Room \(Int(room.length))×\(Int(room.width))" : projectName
        let project = PaintProject(name: name)
        project.rooms = [room]
        modelContext.insert(project)
        HapticManager.shared.success()
        projectName = ""
    }
}

// MARK: - Calculator View
struct CalculatorView: View {
    let isPro: Bool
    let onUnlockPro: () -> Void
    @Binding var loadedProject: PaintProject?
    @Binding var currentRoomForSave: PaintRoom?

    // Room inputs
    @State private var roomLength: Double = 12
    @State private var roomWidth: Double = 10
    @State private var roomHeight: Double = 8
    @State private var doors: Int = 1
    @State private var windows: Int = 2
    @State private var coats: Int = 2
    @State private var surfaceType: SurfaceType = .smooth

    // Pro options
    @State private var includeCeiling: Bool = false
    @State private var includeBaseboard: Bool = false
    @State private var includePrimer: Bool = false

    // Pro door/window custom sizes (in sq ft)
    @State private var doorSize: Double = 20    // Standard 3' x 6'8" = 20 sq ft
    @State private var windowSize: Double = 15  // Standard 3' x 5' = 15 sq ft

    // Cost inputs (Pro)
    @State private var wallPaintCost: Double = 35.99
    @State private var ceilingPaintCost: Double = 32.99
    @State private var trimPaintCost: Double = 29.99
    @State private var primerCost: Double = 24.99

    // UI State
    @State private var showProOptions = false
    @State private var resultOpacity: Double = 1

    var currentRoom: PaintRoom {
        PaintRoom(
            length: roomLength,
            width: roomWidth,
            height: roomHeight,
            doors: doors,
            windows: windows,
            coats: coats,
            surfaceType: surfaceType,
            includeCeiling: includeCeiling,
            includeBaseboard: includeBaseboard,
            includePrimer: includePrimer,
            doorSize: isPro ? doorSize : nil,
            windowSize: isPro ? windowSize : nil
        )
    }

    var calculation: PaintCalculation {
        PaintCalculation.calculate(
            room: currentRoom,
            wallPaintCost: isPro ? wallPaintCost : nil,
            ceilingPaintCost: isPro && includeCeiling ? ceilingPaintCost : nil,
            trimPaintCost: isPro && includeBaseboard ? trimPaintCost : nil,
            primerCost: isPro && includePrimer ? primerCost : nil
        )
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Design.Spacing.lg) {
                // Header
                headerView

                // Main Inputs
                mainInputsSection

                // Options
                optionsSection

                // Pro Options (Collapsible)
                proOptionsSection

                // Results
                ResultCard(
                    calculation: calculation,
                    isPro: isPro,
                    showCeiling: includeCeiling,
                    showTrim: includeBaseboard,
                    showPrimer: includePrimer,
                    onUnlockPro: onUnlockPro
                )
                .opacity(resultOpacity)
                .onChange(of: roomLength) { animateResult() }
                .onChange(of: roomWidth) { animateResult() }
                .onChange(of: roomHeight) { animateResult() }
                .onChange(of: doors) { animateResult() }
                .onChange(of: windows) { animateResult() }

                // Room Visualization (Pro)
                if isPro {
                    RoomVisualization(
                        length: roomLength,
                        width: roomWidth,
                        doors: doors,
                        windows: windows
                    )
                }

                // Pro Cost Inputs
                if isPro {
                    costInputsSection
                }

                Spacer(minLength: Design.Spacing.xxl)
            }
            .padding(.horizontal, Design.Spacing.md)
        }
        .background(Design.Colors.background.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            updateCurrentRoomForSave()
        }
        .onChange(of: roomLength) { updateCurrentRoomForSave() }
        .onChange(of: roomWidth) { updateCurrentRoomForSave() }
        .onChange(of: roomHeight) { updateCurrentRoomForSave() }
        .onChange(of: doors) { updateCurrentRoomForSave() }
        .onChange(of: windows) { updateCurrentRoomForSave() }
        .onChange(of: coats) { updateCurrentRoomForSave() }
        .onChange(of: surfaceType) { updateCurrentRoomForSave() }
        .onChange(of: includeCeiling) { updateCurrentRoomForSave() }
        .onChange(of: includeBaseboard) { updateCurrentRoomForSave() }
        .onChange(of: includePrimer) { updateCurrentRoomForSave() }
        .onChange(of: doorSize) { updateCurrentRoomForSave() }
        .onChange(of: windowSize) { updateCurrentRoomForSave() }
        .onChange(of: loadedProject) { _, newProject in
            if let project = newProject {
                loadProject(project)
            }
        }
    }

    // MARK: - Update Room for Save
    private func updateCurrentRoomForSave() {
        currentRoomForSave = currentRoom
    }

    // MARK: - Load Project
    private func loadProject(_ project: PaintProject) {
        guard let room = project.rooms.first else { return }

        roomLength = room.length
        roomWidth = room.width
        roomHeight = room.height
        doors = room.doors
        windows = room.windows
        coats = room.coats
        surfaceType = room.surfaceType
        includeCeiling = room.includeCeiling
        includeBaseboard = room.includeBaseboard
        includePrimer = room.includePrimer

        if let ds = room.doorSize {
            doorSize = ds
        }
        if let ws = room.windowSize {
            windowSize = ws
        }

        HapticManager.shared.impact(.medium)
        loadedProject = nil
    }

    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: Design.Spacing.xs) {
            Image(systemName: "paintbrush.fill")
                .font(.system(size: 48))
                .foregroundStyle(Design.Colors.primary)
                .symbolEffect(.pulse, options: .repeating.speed(0.5))

            Text("Paint Calculator")
                .font(Design.Typography.largeTitle)
                .foregroundStyle(Design.Colors.textPrimary)

            Text("Calculate exactly what you need")
                .font(Design.Typography.callout)
                .foregroundStyle(Design.Colors.textSecondary)
        }
        .padding(.top, Design.Spacing.lg)
        .padding(.bottom, Design.Spacing.md)
    }

    // MARK: - Main Inputs
    private var mainInputsSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Room Dimensions - all stacked vertically for usable sliders
            InputCard(config: .roomLength, value: $roomLength)
            InputCard(config: .roomWidth, value: $roomWidth)
            InputCard(config: .roomHeight, value: $roomHeight)

            // Deductions
            IntegerInputCard(config: .doors, value: $doors)
            IntegerInputCard(config: .windows, value: $windows)

            // Door/Window Size Indicator (always shown)
            doorWindowSizingSection
        }
    }

    // MARK: - Door/Window Sizing Section
    private var doorWindowSizingSection: some View {
        VStack(alignment: .leading, spacing: Design.Spacing.sm) {
            // Header
            HStack {
                Image(systemName: "ruler")
                    .foregroundStyle(Design.Colors.primary)
                Text("Deduction Sizes")
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()

                if !isPro {
                    // Tappable Pro badge for non-Pro users
                    Button(action: onUnlockPro) {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 10))
                            Text("PRO")
                                .font(Design.Typography.caption)
                                .fontWeight(.bold)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, Design.Spacing.sm)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Design.Colors.proBadge))
                    }
                }
            }

            // Size display
            if isPro {
                // Editable for Pro users
                Text("Customize how much area each door/window deducts")
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)

                HStack {
                    Text("Door Size")
                        .font(Design.Typography.body)
                        .foregroundStyle(Design.Colors.textSecondary)
                    Spacer()
                    TextField("20", value: $doorSize, format: .number.precision(.fractionLength(0)))
                        .font(Design.Typography.body)
                        .foregroundStyle(Design.Colors.textPrimary)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 50)
                    Text("sq ft")
                        .font(Design.Typography.caption)
                        .foregroundStyle(Design.Colors.textSecondary)
                }

                HStack {
                    Text("Window Size")
                        .font(Design.Typography.body)
                        .foregroundStyle(Design.Colors.textSecondary)
                    Spacer()
                    TextField("15", value: $windowSize, format: .number.precision(.fractionLength(0)))
                        .font(Design.Typography.body)
                        .foregroundStyle(Design.Colors.textPrimary)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 50)
                    Text("sq ft")
                        .font(Design.Typography.caption)
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            } else {
                // Read-only indicator for non-Pro users
                VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                    HStack {
                        Text("Each door deducts")
                            .font(Design.Typography.body)
                            .foregroundStyle(Design.Colors.textSecondary)
                        Spacer()
                        Text("20 sq ft")
                            .font(Design.Typography.body)
                            .fontWeight(.medium)
                            .foregroundStyle(Design.Colors.textPrimary)
                    }

                    HStack {
                        Text("Each window deducts")
                            .font(Design.Typography.body)
                            .foregroundStyle(Design.Colors.textSecondary)
                        Spacer()
                        Text("15 sq ft")
                            .font(Design.Typography.body)
                            .fontWeight(.medium)
                            .foregroundStyle(Design.Colors.textPrimary)
                    }

                    // Upgrade prompt
                    Button(action: onUnlockPro) {
                        HStack(spacing: Design.Spacing.xs) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12))
                            Text("Upgrade to Pro to customize these values")
                                .font(Design.Typography.caption)
                        }
                        .foregroundStyle(Design.Colors.primary)
                    }
                    .padding(.top, Design.Spacing.xs)
                }
            }
        }
        .inputCardStyle()
    }

    // MARK: - Options Section
    private var optionsSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Coats Picker
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack {
                    Image(systemName: "paintbrush.pointed.fill")
                        .foregroundStyle(Design.Colors.primary)
                    Text("Number of Coats")
                        .font(Design.Typography.headline)
                        .foregroundStyle(Design.Colors.textPrimary)
                }

                Picker("Coats", selection: $coats) {
                    Text("1 Coat").tag(1)
                    Text("2 Coats").tag(2)
                    Text("3 Coats").tag(3)
                }
                .pickerStyle(.segmented)
            }
            .inputCardStyle()

            // Surface Type Picker
            VStack(alignment: .leading, spacing: Design.Spacing.sm) {
                HStack {
                    Image(systemName: surfaceType.icon)
                        .foregroundStyle(Design.Colors.primary)
                    Text("Surface Type")
                        .font(Design.Typography.headline)
                        .foregroundStyle(Design.Colors.textPrimary)
                }

                Picker("Surface", selection: $surfaceType) {
                    ForEach(SurfaceType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)

                if surfaceType != .smooth {
                    Text("+\(Int((surfaceType.multiplier - 1) * 100))% more paint needed")
                        .font(Design.Typography.caption)
                        .foregroundStyle(Design.Colors.textSecondary)
                }
            }
            .inputCardStyle()
        }
    }

    // MARK: - Pro Options (Collapsible)
    private var proOptionsSection: some View {
        VStack(spacing: Design.Spacing.md) {
            // Toggle Button
            Button(action: {
                if isPro {
                    withAnimation(Design.Animation.smooth) {
                        showProOptions.toggle()
                    }
                    HapticManager.shared.impact(.light)
                } else {
                    onUnlockPro()
                }
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Design.Colors.primary)

                    Text("Additional Options")
                        .font(Design.Typography.headline)
                        .foregroundStyle(Design.Colors.textSecondary)

                    if !isPro {
                        Text("PRO")
                            .font(Design.Typography.caption)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .padding(.horizontal, Design.Spacing.sm)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Design.Colors.proBadge))
                    }

                    Spacer()

                    if isPro {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Design.Colors.textSecondary)
                            .rotationEffect(.degrees(showProOptions ? 180 : 0))
                    }
                }
                .padding(Design.Spacing.md)
                .background(Design.Colors.card.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: Design.Radius.md))
            }
            .buttonStyle(.plain)

            // Collapsible Content
            if isPro && showProOptions {
                VStack(spacing: Design.Spacing.sm) {
                    Toggle(isOn: $includeCeiling) {
                        Label("Include Ceiling", systemImage: "rectangle.fill")
                    }

                    Toggle(isOn: $includeBaseboard) {
                        Label("Include Trim/Baseboard", systemImage: "rectangle.portrait.fill")
                    }

                    Toggle(isOn: $includePrimer) {
                        Label("Include Primer", systemImage: "drop.fill")
                    }
                }
                .tint(Design.Colors.primary)
                .inputCardStyle()
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .top)),
                    removal: .opacity
                ))
            }
        }
    }

    // MARK: - Cost Inputs (Pro)
    private var costInputsSection: some View {
        VStack(spacing: Design.Spacing.md) {
            HStack {
                Image(systemName: "dollarsign.circle.fill")
                    .foregroundStyle(Design.Colors.success)

                Text("Paint Costs")
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                Spacer()
            }
            .padding(.top, Design.Spacing.md)

            VStack(spacing: Design.Spacing.sm) {
                CostInputRow(label: "Wall Paint (per gallon)", value: $wallPaintCost)

                if includeCeiling {
                    CostInputRow(label: "Ceiling Paint (per gallon)", value: $ceilingPaintCost)
                }

                if includeBaseboard {
                    CostInputRow(label: "Trim Paint (per gallon)", value: $trimPaintCost)
                }

                if includePrimer {
                    CostInputRow(label: "Primer (per gallon)", value: $primerCost)
                }
            }
            .inputCardStyle()
        }
    }

    // MARK: - Helpers
    private func animateResult() {
        withAnimation(Design.Animation.quick) {
            resultOpacity = 0.5
        }
        withAnimation(Design.Animation.quick.delay(0.1)) {
            resultOpacity = 1
        }
    }
}

// MARK: - Cost Input Row
struct CostInputRow: View {
    let label: String
    @Binding var value: Double

    var body: some View {
        HStack {
            Text(label)
                .font(Design.Typography.body)
                .foregroundStyle(Design.Colors.textSecondary)

            Spacer()

            HStack(spacing: 2) {
                Text("$")
                    .font(Design.Typography.body)
                    .foregroundStyle(Design.Colors.textSecondary)

                TextField("0.00", value: $value, format: .number.precision(.fractionLength(2)))
                    .font(Design.Typography.body)
                    .foregroundStyle(Design.Colors.textPrimary)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 70)
            }
        }
        .padding(.vertical, Design.Spacing.xs)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
        .modelContainer(for: PaintProject.self, inMemory: true)
}
