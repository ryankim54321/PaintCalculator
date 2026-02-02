import SwiftUI
import SwiftData

// MARK: - Projects List View
struct ProjectsListView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PaintProject.updatedAt, order: .reverse) private var projects: [PaintProject]

    let onProjectSelected: (PaintProject) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if projects.isEmpty {
                    emptyStateView
                } else {
                    projectsList
                }
            }
            .navigationTitle("Saved Projects")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Design.Colors.primary)
                }
            }
            .background(Design.Colors.background.ignoresSafeArea())
        }
    }

    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: Design.Spacing.lg) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 64))
                .foregroundStyle(Design.Colors.textTertiary)

            Text("No Saved Projects")
                .font(Design.Typography.title2)
                .foregroundStyle(Design.Colors.textPrimary)

            Text("Calculate paint for a room and tap\n\"Save Project\" to save it here.")
                .font(Design.Typography.body)
                .foregroundStyle(Design.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(Design.Spacing.xl)
    }

    // MARK: - Projects List
    private var projectsList: some View {
        List {
            ForEach(projects) { project in
                ProjectRow(project: project)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        HapticManager.shared.light()
                        onProjectSelected(project)
                        dismiss()
                    }
            }
            .onDelete(perform: deleteProjects)
            .listRowBackground(Design.Colors.card)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    // MARK: - Delete Projects
    private func deleteProjects(at offsets: IndexSet) {
        HapticManager.shared.medium()
        for index in offsets {
            modelContext.delete(projects[index])
        }
    }
}

// MARK: - Project Row
struct ProjectRow: View {
    let project: PaintProject

    private var roomCount: Int {
        project.rooms.count
    }

    private var firstRoom: PaintRoom? {
        project.rooms.first
    }

    var body: some View {
        HStack(spacing: Design.Spacing.md) {
            // Icon
            Image(systemName: "paintbrush.fill")
                .font(.system(size: 24))
                .foregroundStyle(Design.Colors.primary)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Design.Colors.primary.opacity(0.1))
                )

            // Details
            VStack(alignment: .leading, spacing: Design.Spacing.xs) {
                Text(project.name)
                    .font(Design.Typography.headline)
                    .foregroundStyle(Design.Colors.textPrimary)

                if let room = firstRoom {
                    Text("\(Int(room.length))' × \(Int(room.width))' × \(Int(room.height))'")
                        .font(Design.Typography.caption)
                        .foregroundStyle(Design.Colors.textSecondary)
                }

                Text(relativeDate(project.updatedAt))
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textTertiary)
            }

            Spacer()

            // Room count badge
            if roomCount > 1 {
                Text("\(roomCount) rooms")
                    .font(Design.Typography.caption)
                    .foregroundStyle(Design.Colors.textSecondary)
                    .padding(.horizontal, Design.Spacing.sm)
                    .padding(.vertical, Design.Spacing.xs)
                    .background(
                        Capsule()
                            .fill(Design.Colors.primary.opacity(0.1))
                    )
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Design.Colors.textTertiary)
        }
        .padding(.vertical, Design.Spacing.xs)
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Preview
#Preview {
    ProjectsListView { _ in }
        .modelContainer(for: PaintProject.self, inMemory: true)
}
