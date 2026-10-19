import SwiftUI

/// Shows reported task activity and opens its existing source conversation.
@MainActor
struct TaskActivityView: View {
    @ObservedObject var activity: TaskActivityStore
    var uiScale: CGFloat
    @State private var hoveredTaskID: String?

    private let mint = Color(red: 0.28, green: 0.90, blue: 0.66)
    private let mintGlow = Color(red: 0.42, green: 0.98, blue: 0.82)
    private func s(_ base: CGFloat) -> CGFloat { base * uiScale }

    var body: some View {
        VStack(alignment: .leading, spacing: s(6)) {
            HStack(spacing: s(6)) {
                Text("进行中的任务")
                    .font(.system(size: s(12), weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.88))

                Text("\(activity.activeCount)")
                    .font(.system(size: s(10), weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(activity.activeCount > 0 ? mint : Color.white.opacity(0.50))
                    .padding(.horizontal, s(6))
                    .padding(.vertical, s(1.5))
                    .background(
                        Capsule()
                            .fill(activity.activeCount > 0 ? mint.opacity(0.12) : Color.white.opacity(0.06))
                            .overlay {
                                Capsule().stroke(activity.activeCount > 0 ? mint.opacity(0.25) : Color.white.opacity(0.08), lineWidth: s(0.8))
                            }
                    )

                Spacer(minLength: 0)

                if !activity.tasks.isEmpty {
                    HStack(spacing: s(5)) {
                        if activity.deadCount > 0 {
                            Button {
                                activity.dismissDeadTasks()
                            } label: {
                                HStack(spacing: s(3)) {
                                    Image(systemName: "trash")
                                        .font(.system(size: s(8), weight: .medium))
                                    Text("清理失效(\(activity.deadCount))")
                                        .font(.system(size: s(10), weight: .medium))
                                }
                                .foregroundStyle(Color.orange.opacity(0.92))
                                .padding(.horizontal, s(7))
                                .padding(.vertical, s(2.5))
                                .background(
                                    Capsule()
                                        .fill(Color.orange.opacity(0.12))
                                        .overlay {
                                            Capsule().stroke(Color.orange.opacity(0.24), lineWidth: s(0.8))
                                        }
                                )
                                .contentShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            .help("清理已结束与无法同步的死掉会话")
                        }

                        Button {
                            activity.dismissAllTasks()
                        } label: {
                            Text("全部清理")
                                .font(.system(size: s(10), weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.50))
                                .padding(.horizontal, s(6))
                                .padding(.vertical, s(2.5))
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.05))
                                        .overlay {
                                            Capsule().stroke(Color.white.opacity(0.08), lineWidth: s(0.8))
                                        }
                                )
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .help("清理列表中的所有会话记录")
                    }
                }
            }
            .frame(height: s(18))

            HStack(spacing: s(4)) {
                Circle()
                    .fill(connectionColor)
                    .frame(width: s(3.5), height: s(3.5))
                Text(connectionText)
                    .font(.system(size: s(10)))
                    .foregroundStyle(connectionColor)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .help(connectionText)
            .frame(height: s(14), alignment: .leading)

            Group {
                if activity.tasks.isEmpty {
                    emptyState
                } else {
                    ScrollView(.vertical, showsIndicators: true) {
                        LazyVStack(spacing: s(5)) {
                            ForEach(activity.tasks) { task in
                                taskRow(task)
                            }
                        }
                    }
                }
            }
            .frame(height: s(97))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }

    private var connectionText: String {
        if let message = activity.navigationMessage { return message }
        if activity.openingTaskID != nil { return "正在打开任务…" }
        return activity.connectionText
    }

    private var connectionColor: Color {
        if activity.openingTaskID != nil { return mint.opacity(0.85) }
        if activity.navigationMessage != nil { return Color.orange.opacity(0.85) }
        return activity.isConnected ? Color.white.opacity(0.42) : Color.orange.opacity(0.85)
    }

    private var emptyState: some View {
        VStack(spacing: s(7)) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: s(30), height: s(30))
                Image(systemName: activity.isConnected ? "tray" : "network")
                    .font(.system(size: s(14), weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.35))
            }
            Text(activity.isConnected ? "已加载会话中暂无进行中的任务"
                 : (activity.isRefreshing ? "正在连接任务来源…" : "暂时无法读取任务"))
                .font(.system(size: s(11), weight: .medium))
                .foregroundStyle(Color.white.opacity(0.46))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: s(9), style: .continuous)
                .fill(Color.white.opacity(0.02))
                .overlay {
                    RoundedRectangle(cornerRadius: s(9), style: .continuous)
                        .stroke(Color.white.opacity(0.04), lineWidth: s(1))
                }
        }
    }

    private func taskRow(_ task: TaskActivity) -> some View {
        let title = task.title.isEmpty ? "未命名任务" : task.title
        let device = task.deviceName.isEmpty ? "未知设备" : task.deviceName
        let detail = task.detail.isEmpty ? "暂无新的进展" : task.detail
        let opening = activity.openingTaskID == task.id
        let hovered = hoveredTaskID == task.id
        let isDead = task.status == .completed || task.status == .unknown

        return HStack(spacing: s(4)) {
            Button {
                activity.openTask(task)
            } label: {
                VStack(alignment: .leading, spacing: s(4)) {
                    HStack(spacing: s(6)) {
                        ZStack {
                            if task.status == .running {
                                Circle()
                                    .fill(mint.opacity(0.30))
                                    .frame(width: s(9), height: s(9))
                            }
                            Circle()
                                .fill(statusColor(task.status))
                                .frame(width: s(5), height: s(5))
                                .shadow(color: statusColor(task.status).opacity(task.status == .running ? 0.6 : 0.2), radius: s(2))
                        }
                        .frame(width: s(9), height: s(9))
                        .accessibilityHidden(true)

                        Text(title)
                            .font(.system(size: s(12), weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.90))
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Text(opening ? "正在打开…" : task.status.title)
                            .font(.system(size: s(9.5), weight: .semibold))
                            .foregroundStyle(statusColor(task.status))
                            .fixedSize()

                        Image(systemName: opening ? "hourglass" : "arrow.up.forward")
                            .font(.system(size: s(9.5), weight: .semibold))
                            .foregroundStyle(hovered || opening ? mint : Color.white.opacity(0.32))
                            .frame(width: s(12))
                            .accessibilityHidden(true)
                    }
                    .frame(height: s(18))

                    HStack(spacing: s(5)) {
                        HStack(spacing: s(3)) {
                            Image(systemName: "desktopcomputer")
                                .font(.system(size: s(7.5)))
                                .foregroundStyle(Color.white.opacity(0.38))
                            Text(device)
                                .font(.system(size: s(9.5), weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.58))
                                .lineLimit(1)
                                .truncationMode(.middle)
                        }
                        .padding(.horizontal, s(4.5))
                        .padding(.vertical, s(1))
                        .background(Capsule().fill(Color.white.opacity(0.055)))
                        .frame(maxWidth: s(96), alignment: .leading)

                        Text("·")
                            .font(.system(size: s(10)))
                            .foregroundStyle(Color.white.opacity(0.25))
                            .accessibilityHidden(true)

                        Text(detail)
                            .font(.system(size: s(9.5)))
                            .foregroundStyle(Color.white.opacity(0.44))
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: s(16))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(activity.openingTaskID != nil)

            Button {
                activity.dismissTask(task)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: s(8), weight: .bold))
                    .foregroundStyle(hovered ? Color.white.opacity(0.85) : Color.white.opacity(0.40))
                    .frame(width: s(18), height: s(18))
                    .background(
                        Circle()
                            .fill(Color.white.opacity(hovered ? 0.14 : 0.05))
                            .overlay {
                                Circle().stroke(Color.white.opacity(hovered ? 0.20 : 0.08), lineWidth: s(0.8))
                            }
                    )
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .help("清理此会话")
            .accessibilityLabel("清理此会话")
            .opacity(hovered || isDead ? 1 : 0)
            .allowsHitTesting(hovered || isDead)
        }
        .padding(.leading, s(8))
        .padding(.trailing, s(6))
        .padding(.vertical, s(4))
        .frame(maxWidth: .infinity)
        .frame(height: s(46))
        .background {
            RoundedRectangle(cornerRadius: s(8), style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(hovered ? 0.08 : 0.038),
                            Color.white.opacity(hovered ? 0.045 : 0.02)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: s(8), style: .continuous)
                        .stroke(
                            hovered ? mint.opacity(0.30) : Color.white.opacity(0.06),
                            lineWidth: s(1)
                        )
                }
        }
        .contentShape(RoundedRectangle(cornerRadius: s(8)))
        .onHover { hovering in
            if hovering { hoveredTaskID = task.id }
            else if hoveredTaskID == task.id { hoveredTaskID = nil }
        }
        .contextMenu {
            Button {
                activity.openTask(task)
            } label: {
                Label(task.openActionTitle, systemImage: "arrow.up.forward")
            }

            Divider()

            Button(role: .destructive) {
                activity.dismissTask(task)
            } label: {
                Label("清理此会话", systemImage: "xmark.circle")
            }

            if activity.deadCount > 0 {
                Button {
                    activity.dismissDeadTasks()
                } label: {
                    Label("清理所有失效会话 (\(activity.deadCount))", systemImage: "trash")
                }
            }

            Button {
                activity.dismissAllTasks()
            } label: {
                Label("清理全部会话", systemImage: "trash.slash")
            }
        }
        .help("\(title)\n\(device) · \(task.status.title)\n\(detail)\n\(task.openActionTitle)")
        .accessibilityElement(children: .contain)
    }

    private func statusColor(_ status: TaskActivityStatus) -> Color {
        switch status {
        case .running: return mint
        case .waiting: return Color(red: 1.0, green: 0.68, blue: 0.28)
        case .completed: return mint.opacity(0.68)
        case .unknown: return Color.white.opacity(0.42)
        }
    }
}