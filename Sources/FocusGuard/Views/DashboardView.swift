import SwiftUI

private enum FG {
    static let background = Color(red: 0.035, green: 0.047, blue: 0.043)
    static let sidebar = Color(red: 0.052, green: 0.067, blue: 0.060)
    static let panel = Color(red: 0.075, green: 0.091, blue: 0.082)
    static let green = Color(red: 0.35, green: 0.73, blue: 0.51)
    static let mint = Color(red: 0.72, green: 0.89, blue: 0.75)
    static let muted = Color.white.opacity(0.48)
    static let line = Color.white.opacity(0.075)
}

struct DashboardView: View {
    @Environment(FocusGuardStore.self) private var store
    @State private var loginItemManager = LoginItemManager()

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Rectangle().fill(FG.line).frame(width: 1)
            mainContent
        }
        .background(FG.background)
        .foregroundStyle(.white)
        .preferredColorScheme(.dark)
        .frame(minWidth: 980, minHeight: 680)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 30) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [FG.green.opacity(0.30), FG.green.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: "shield.lefthalf.filled").font(.system(size: 21, weight: .semibold)).foregroundStyle(FG.mint)
                }.frame(width: 43, height: 43)
                VStack(alignment: .leading, spacing: 3) {
                    Text("FocusGuard").font(.system(size: 16, weight: .bold, design: .rounded))
                    Text("YOUR ATTENTION, PROTECTED").font(.system(size: 8, weight: .bold)).tracking(1.1).foregroundStyle(FG.muted)
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("WORKSPACE").font(.system(size: 9, weight: .bold)).tracking(1.6).foregroundStyle(FG.muted).padding(.leading, 11).padding(.bottom, 5)
                ForEach(NavigationSection.allCases) { section in
                    Button { withAnimation(.easeInOut(duration: 0.18)) { store.selectedSection = section } } label: {
                        HStack(spacing: 12) {
                            Image(systemName: section.symbol).font(.system(size: 13, weight: .medium)).frame(width: 18)
                            Text(section.rawValue).font(.system(size: 12, weight: .medium))
                            Spacer()
                            if store.selectedSection == section {
                                Circle().fill(FG.green).frame(width: 5, height: 5)
                            }
                        }
                        .foregroundStyle(store.selectedSection == section ? .white : FG.muted)
                        .padding(.horizontal, 12).padding(.vertical, 11)
                        .background(store.selectedSection == section ? FG.green.opacity(0.15) : .clear, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(alignment: .leading) {
                            if store.selectedSection == section {
                                Capsule().fill(FG.green).frame(width: 2, height: 20).padding(.leading, 1)
                            }
                        }
                    }.buttonStyle(.plain)
                }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 7) {
                    Circle().fill(.orange).frame(width: 6, height: 6)
                    Text("PROTECTION NOT ACTIVE").font(.system(size: 8, weight: .bold)).tracking(0.8).foregroundStyle(.orange)
                }
                Text("Your preferences are saved, but macOS enforcement has not yet been verified on this Mac.")
                    .font(.system(size: 10)).foregroundStyle(FG.muted).fixedSize(horizontal: false, vertical: true)
            }
            .padding(13).background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 12))
            Text("FOCUSGUARD  ·  EARLY ACCESS").font(.system(size: 8, weight: .semibold)).tracking(1).foregroundStyle(.white.opacity(0.25)).padding(.leading, 3)
        }
        .padding(19)
        .frame(width: 225)
        .background(FG.sidebar)
    }

    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.selectedSection.rawValue).font(.system(size: 27, weight: .bold, design: .rounded))
                    Text(store.selectedSection.subtitle).font(.system(size: 12)).foregroundStyle(FG.muted)
                }
                Spacer()
                Button { store.refreshApplications() } label: {
                    Image(systemName: "arrow.clockwise").font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.75))
                        .frame(width: 36, height: 36).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                }.buttonStyle(.plain).help("Refresh installed applications")
            }
            .padding(.bottom, 25)

            ScrollView(showsIndicators: false) {
                Group {
                    switch store.selectedSection {
                    case .dashboard: overview
                    case .applications: applications
                    case .limits: limits
                    case .schedules: schedules
                    case .statistics: statistics
                    case .security: security
                    case .settings: settings
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 28)
            }
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 13) {
                metric("INSTALLED APPS", value: "\(store.applications.count)", note: "Found on this Mac", icon: "square.grid.2x2")
                metric("APPS SELECTED", value: "\(store.selectedAppIDs.count)", note: "Saved to your list", icon: "checkmark.shield")
                metric("COMPLETED SESSIONS", value: "\(store.completedSessions)", note: "This device", icon: "checkmark.circle")
            }
            HStack(spacing: 18) {
                sessionCard
                VStack(alignment: .leading, spacing: 13) {
                    sectionHeading("Your focus setup", eyebrow: "PERSONAL PLAN")
                    setupRow("Choose distracting apps", detail: "\(store.selectedAppIDs.count) selected", icon: "app.badge")
                    setupRow("Set daily app budgets", detail: "\(store.dailyLimits.count) limits configured", icon: "timer")
                    setupRow("Create a weekly routine", detail: "\(store.schedules.filter(\.isEnabled).count) active schedules", icon: "calendar")
                }
                .padding(20).frame(maxWidth: .infinity, alignment: .leading)
                .background(FG.panel, in: RoundedRectangle(cornerRadius: 17))
                .overlay(RoundedRectangle(cornerRadius: 17).stroke(FG.line))
            }
            enforcementNotice
        }
    }

    private var sessionCard: some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack {
                Label("FOCUS SESSION", systemImage: "timer").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(FG.mint)
                Spacer()
                Text(store.isSessionRunning ? "IN PROGRESS" : "READY").font(.system(size: 8, weight: .bold)).tracking(0.8).foregroundStyle(store.isSessionRunning ? FG.green : FG.muted)
            }
            Text(store.sessionName).font(.system(size: 20, weight: .semibold, design: .rounded))
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(store.formattedRemaining == "00:00" ? String(format: "%02d:00", store.sessionDuration) : store.formattedRemaining)
                    .font(.system(size: 43, weight: .light, design: .rounded)).monospacedDigit()
                Text("MIN").font(.system(size: 9, weight: .bold)).foregroundStyle(FG.muted)
            }
            HStack(spacing: 9) {
                Button {
                    if store.isSessionRunning { store.pauseSession() } else { store.startSession() }
                } label: {
                    Label(store.isSessionRunning ? "Pause" : "Start focus", systemImage: store.isSessionRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 11, weight: .semibold)).foregroundStyle(.black)
                        .padding(.horizontal, 15).padding(.vertical, 10).background(FG.mint, in: Capsule())
                }.buttonStyle(.plain)
                Button { store.resetSession() } label: {
                    Image(systemName: "arrow.counterclockwise").font(.system(size: 11, weight: .semibold))
                        .frame(width: 34, height: 34).background(.white.opacity(0.08), in: Circle())
                }.buttonStyle(.plain).help("Reset session")
                Spacer()
                Picker("Duration", selection: Binding(get: { store.sessionDuration }, set: { store.sessionDuration = $0 })) {
                    Text("15 min").tag(15)
                    Text("25 min").tag(25)
                    Text("45 min").tag(45)
                    Text("60 min").tag(60)
                }.labelsHidden().frame(width: 90).disabled(store.isSessionRunning)
            }
            Text("The timer runs locally. It does not yet block applications.")
                .font(.system(size: 9)).foregroundStyle(FG.muted)
        }
        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [Color(red: 0.10, green: 0.19, blue: 0.14), FG.panel], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(FG.green.opacity(0.18)))
    }

    private var applications: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your app list").font(.system(size: 16, weight: .semibold))
                    Text("Select apps you would like included in future focus policies.").font(.system(size: 11)).foregroundStyle(FG.muted)
                }
                Spacer()
                Text("\(store.selectedAppIDs.count) SELECTED").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(FG.mint)
            }
            searchField
            if store.filteredApplications.isEmpty {
                emptyState("No applications found", detail: "Try another search or refresh the app list.", icon: "app.dashed")
            } else {
                VStack(spacing: 7) {
                    ForEach(store.filteredApplications) { app in
                        HStack(spacing: 12) {
                            Image(nsImage: app.icon).resizable().frame(width: 34, height: 34).clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(app.name).font(.system(size: 12, weight: .semibold))
                                Text(app.bundleIdentifier ?? app.url.lastPathComponent).font(.system(size: 9)).foregroundStyle(FG.muted).lineLimit(1)
                            }
                            Spacer()
                            Text(store.selectedAppIDs.contains(app.id) ? "ON YOUR LIST" : "NOT SELECTED")
                                .font(.system(size: 8, weight: .bold)).tracking(0.6).foregroundStyle(store.selectedAppIDs.contains(app.id) ? FG.mint : FG.muted)
                            Toggle("", isOn: Binding(get: { store.selectedAppIDs.contains(app.id) }, set: { _ in store.toggleApp(app) })).labelsHidden().toggleStyle(.switch).scaleEffect(0.82)
                        }
                        .padding(11).background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
            }
            enforcementNotice
        }
    }

    private var limits: some View {
        VStack(alignment: .leading, spacing: 15) {
            sectionHeading("Daily app budgets", eyebrow: "TIME MANAGEMENT")
            Text("Choose a daily allowance for each selected application. FocusGuard measures foreground time locally while it is running. Reaching a budget can trigger an optional notification.")
                .font(.system(size: 11)).foregroundStyle(FG.muted).fixedSize(horizontal: false, vertical: true)
            if store.selectedApplications.isEmpty {
                emptyState("No apps selected yet", detail: "Go to App blocking and add applications to your list.", icon: "timer")
            } else {
                ForEach(store.selectedApplications) { app in
                    HStack(spacing: 12) {
                        Image(nsImage: app.icon).resizable().frame(width: 30, height: 30)
                        Text(app.name).font(.system(size: 12, weight: .semibold))
                        Spacer()
                        if let limit = store.dailyLimits[app.id] {
                            VStack(alignment: .trailing, spacing: 3) {
                                Text("\(limit) min/day").font(.system(size: 11, weight: .medium)).foregroundStyle(FG.mint)
                                Text("Used today: \(store.usageText(for: app))").font(.system(size: 9)).foregroundStyle(FG.muted)
                            }
                            Button("Remove") { store.removeLimit(for: app) }.buttonStyle(.plain).font(.system(size: 10)).foregroundStyle(FG.muted)
                        } else {
                            VStack(alignment: .trailing, spacing: 3) {
                                Text("Used today: \(store.usageText(for: app))").font(.system(size: 9)).foregroundStyle(FG.muted)
                                Button("Set 30 min") { store.setLimit(30, for: app) }.buttonStyle(.plain).font(.system(size: 10, weight: .semibold)).foregroundStyle(FG.mint)
                            }
                        }
                    }.padding(13).background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            enforcementNotice
        }
    }

    private var schedules: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                sectionHeading("Your weekly routine", eyebrow: "SCHEDULES")
                Spacer()
                Button { store.addSchedule(name: "Study time", start: Calendar.current.date(from: DateComponents(hour: 16, minute: 0)) ?? .now, end: Calendar.current.date(from: DateComponents(hour: 17, minute: 0)) ?? .now, weekdays: [2,3,4,5,6]) } label: {
                    Label("Add sample schedule", systemImage: "plus").font(.system(size: 10, weight: .semibold)).padding(9).background(FG.green.opacity(0.16), in: Capsule()).foregroundStyle(FG.mint)
                }.buttonStyle(.plain)
            }
            Text("Schedules are stored on this Mac. Automatic activation and app restrictions are not yet connected.")
                .font(.system(size: 11)).foregroundStyle(FG.muted)
            if store.schedules.isEmpty {
                emptyState("No schedules yet", detail: "Add a sample weekday study schedule to get started.", icon: "calendar")
            }
            ForEach(store.schedules) { item in
                HStack(spacing: 12) {
                    Image(systemName: "calendar").font(.system(size: 16)).foregroundStyle(FG.mint).frame(width: 38, height: 38).background(FG.green.opacity(0.13), in: RoundedRectangle(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.name).font(.system(size: 12, weight: .semibold))
                        Text("\(item.startTime.formatted(date: .omitted, time: .shortened)) to \(item.endTime.formatted(date: .omitted, time: .shortened))  ·  \(item.weekdays.count) days/week")
                            .font(.system(size: 10)).foregroundStyle(FG.muted)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(get: { item.isEnabled }, set: { _ in store.toggleSchedule(item) })).labelsHidden().toggleStyle(.switch).scaleEffect(0.8)
                    Button { store.deleteSchedule(item) } label: { Image(systemName: "trash").foregroundStyle(.white.opacity(0.4)) }.buttonStyle(.plain)
                }.padding(13).background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var statistics: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeading("Your progress", eyebrow: "INSIGHTS")
            HStack(spacing: 13) {
                metric("FOCUS MINUTES", value: "\(store.focusMinutesToday)", note: "Completed timer sessions", icon: "clock")
                metric("SESSIONS", value: "\(store.completedSessions)", note: "Completed on this device", icon: "checkmark.circle")
                metric("APPS IN PLAN", value: "\(store.selectedAppIDs.count)", note: "Your selected list", icon: "app.badge")
            }
            if !store.applications.contains(where: { store.usageSeconds(for: $0) > 0 }) {
                emptyState("No app usage recorded yet", detail: "Keep FocusGuard open while using your Mac. Foreground time will appear here as it is measured.", icon: "chart.xyaxis.line")
            } else {
                VStack(spacing: 8) {
                    ForEach(store.applications.filter { store.usageSeconds(for: $0) > 0 }.sorted { store.usageSeconds(for: $0) > store.usageSeconds(for: $1) }.prefix(8)) { app in
                        HStack(spacing: 11) {
                            Image(nsImage: app.icon).resizable().frame(width: 28, height: 28).clipShape(RoundedRectangle(cornerRadius: 7))
                            Text(app.name).font(.system(size: 11, weight: .medium))
                            Spacer()
                            Text(store.usageText(for: app)).font(.system(size: 11, weight: .semibold, design: .rounded)).monospacedDigit().foregroundStyle(FG.mint)
                        }.padding(11).background(FG.panel, in: RoundedRectangle(cornerRadius: 11))
                    }
                }
            }
        }
    }

    private var security: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeading("Security and privacy", eyebrow: "PROTECTION")
            infoCard("Local-first preferences", "Your selected apps, schedules and time budgets are saved locally using the current macOS user account.", icon: "lock")
            infoCard("Passcode protection", "A secure Keychain-backed passcode flow still needs implementation and testing. No passcode is currently protecting this app.", icon: "key.horizontal")
            infoCard("No administrator password", "The app is designed to run as a standard user without sudo or an administrator password. Any future macOS restriction mechanism must be user-authorised and verified before it is enabled.", icon: "person.crop.circle.badge.checkmark")
            enforcementNotice
        }
    }

    private var settings: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeading("Preferences", eyebrow: "SETTINGS")
            VStack(alignment: .leading, spacing: 9) {
                Toggle("Enable background monitoring", isOn: Binding(
                    get: { loginItemManager.isEnabled },
                    set: { loginItemManager.setEnabled($0) }
                ))
                .font(.system(size: 11, weight: .medium))
                .tint(FG.green)
                Text(loginItemManager.statusDescription)
                    .font(.system(size: 10))
                    .foregroundStyle(FG.muted)
                if loginItemManager.requiresApproval {
                    HStack(spacing: 14) {
                        Button("Open Login Items settings") {
                            loginItemManager.openLoginItemsSettings()
                        }
                        Button("Refresh status") {
                            loginItemManager.refreshStatus()
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(FG.mint)
                }
                if !loginItemManager.message.isEmpty {
                    Text(loginItemManager.message)
                        .font(.system(size: 10))
                        .foregroundStyle(.orange)
                }
            }
            .padding(13)
            .background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
            infoCard("Background monitoring", "The separate FocusGuard Monitor runs as a user-approved macOS background agent. It can record foreground app usage while the main FocusGuard window is closed or the app is quit. You can disable it here or in System Settings → General → Login Items.", icon: "moon.zzz")
            infoCard("Appearance", "FocusGuard currently uses its dark forest appearance. A complete light appearance selector is planned.", icon: "circle.lefthalf.filled")
            Toggle("Notify me when a daily app limit is reached", isOn: Binding(get: { store.limitNotificationsEnabled }, set: { enabled in Task { await store.setLimitNotificationsEnabled(enabled) } }))
                .font(.system(size: 11, weight: .medium)).tint(FG.green).padding(13).background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
            infoCard("Data storage", "Preferences are stored locally in this macOS user account. No cloud account is required.", icon: "internaldrive")
            infoCard("Application discovery", "FocusGuard scans the standard Applications folders for installed apps. It does not inspect private app data.", icon: "app")
            infoCard("Permissions", store.enforcement.explanation, icon: "checkmark.shield")
        }
    }

    private var enforcementNotice: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill").foregroundStyle(.orange)
            VStack(alignment: .leading, spacing: 4) {
                Text("Restrictions are not active").font(.system(size: 11, weight: .semibold))
                Text("App selections are saved, and foreground usage is measured locally while FocusGuard runs. Apple's documented Family Controls capability does not currently provide a verified native macOS route for this app. FocusGuard will not claim to block apps until a supported Mac mechanism is proven.")
                    .font(.system(size: 10)).foregroundStyle(FG.muted).fixedSize(horizontal: false, vertical: true)
            }
        }.padding(14).background(.orange.opacity(0.07), in: RoundedRectangle(cornerRadius: 12)).overlay(RoundedRectangle(cornerRadius: 12).stroke(.orange.opacity(0.16)))
    }

    private var searchField: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass").foregroundStyle(FG.muted)
            TextField("Search installed applications", text: Binding(get: { store.searchText }, set: { store.searchText = $0 })).textFieldStyle(.plain).font(.system(size: 11))
        }.padding(12).background(FG.panel, in: RoundedRectangle(cornerRadius: 10))
    }

    private func metric(_ title: String, value: String, note: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Text(title).font(.system(size: 8, weight: .bold)).tracking(0.9).foregroundStyle(FG.muted)
                Spacer()
                Image(systemName: icon).font(.system(size: 12)).foregroundStyle(FG.mint)
            }
            Text(value).font(.system(size: 27, weight: .semibold, design: .rounded)).monospacedDigit()
            Text(note).font(.system(size: 9)).foregroundStyle(FG.muted)
        }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(FG.panel, in: RoundedRectangle(cornerRadius: 14)).overlay(RoundedRectangle(cornerRadius: 14).stroke(FG.line))
    }

    private func sectionHeading(_ title: String, eyebrow: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(eyebrow).font(.system(size: 8, weight: .bold)).tracking(1.5).foregroundStyle(FG.green)
            Text(title).font(.system(size: 17, weight: .semibold, design: .rounded))
        }
    }

    private func setupRow(_ title: String, detail: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(FG.mint).frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 10, weight: .medium))
                Text(detail).font(.system(size: 9)).foregroundStyle(FG.muted)
            }
            Spacer()
        }
    }

    private func infoCard(_ title: String, _ detail: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).font(.system(size: 15)).foregroundStyle(FG.mint).frame(width: 34, height: 34).background(FG.green.opacity(0.13), in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 12, weight: .semibold))
                Text(detail).font(.system(size: 10)).foregroundStyle(FG.muted).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }.padding(15).background(FG.panel, in: RoundedRectangle(cornerRadius: 12))
    }

    private func emptyState(_ title: String, detail: String, icon: String) -> some View {
        VStack(spacing: 9) {
            Image(systemName: icon).font(.system(size: 24)).foregroundStyle(FG.mint.opacity(0.8))
            Text(title).font(.system(size: 13, weight: .semibold))
            Text(detail).font(.system(size: 10)).foregroundStyle(FG.muted).multilineTextAlignment(.center).frame(maxWidth: 340)
        }.frame(maxWidth: .infinity).padding(32).background(FG.panel, in: RoundedRectangle(cornerRadius: 14))
    }
}
