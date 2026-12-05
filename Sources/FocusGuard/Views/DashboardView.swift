import SwiftUI

struct DashboardView: View {
    @Environment(FocusGuardStore.self) private var store

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Rectangle().fill(.white.opacity(0.07)).frame(width: 1)
            content
        }
        .background(Color(red: 0.055, green: 0.067, blue: 0.064))
        .foregroundStyle(.white)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 27) {
            HStack(spacing: 11) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color(red: 0.78, green: 0.88, blue: 0.79))
                    .frame(width: 42, height: 42)
                    .background(Color(red: 0.12, green: 0.34, blue: 0.25), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 2) {
                    Text("FocusGuard").font(.system(size: 16, weight: .bold))
                    Text("STAY IN CONTROL").font(.system(size: 9, weight: .semibold)).tracking(1.4).foregroundStyle(.white.opacity(0.4))
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                Text("WORKSPACE").font(.system(size: 9, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.35)).padding(.leading, 10).padding(.bottom, 5)
                ForEach(NavigationSection.allCases) { section in
                    Button { store.selectedSection = section } label: {
                        HStack(spacing: 12) {
                            Image(systemName: section.symbol).frame(width: 18)
                            Text(section.rawValue)
                            Spacer()
                        }
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(store.selectedSection == section ? .white : .white.opacity(0.58))
                        .padding(.horizontal, 11).padding(.vertical, 10)
                        .background {
                            if store.selectedSection == section {
                                RoundedRectangle(cornerRadius: 9).fill(Color(red: 0.13, green: 0.27, blue: 0.21))
                            }
                        }
                    }.buttonStyle(.plain)
                }
            }
            Spacer()
            Label("Enforcement not configured", systemImage: "exclamationmark.shield")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.orange)
                .padding(11)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
        }
        .padding(20)
        .frame(width: 225)
        .background(.white.opacity(0.018))
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text(store.selectedSection.rawValue).font(.system(size: 27, weight: .bold, design: .rounded))
                    Text("A clearer view of where your attention goes.").font(.system(size: 12)).foregroundStyle(.white.opacity(0.48))
                }
                Spacer()
                Button { store.refreshApplications() } label: {
                    Label("Refresh apps", systemImage: "arrow.clockwise")
                        .font(.system(size: 11, weight: .semibold))
                        .padding(.horizontal, 13).padding(.vertical, 9)
                        .background(.white.opacity(0.07), in: Capsule())
                }.buttonStyle(.plain)
            }

            if store.selectedSection == .applications {
                applicationList
            } else {
                overview
            }
            Spacer()
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack(spacing: 13) {
                metric("INSTALLED APPS", value: "\(store.applications.count)", note: "Discovered on this Mac", icon: "square.grid.2x2")
                metric("ACTIVE RESTRICTIONS", value: "0", note: "No policies enforced", icon: "shield.slash")
                metric("FOCUS TIME", value: "—", note: "Usage tracking not configured", icon: "timer")
            }
            VStack(alignment: .leading, spacing: 10) {
                Label("Enforcement status", systemImage: "lock.shield").font(.system(size: 14, weight: .semibold))
                Text(store.enforcement.explanation).font(.system(size: 12)).foregroundStyle(.white.opacity(0.58))
                Text("A restriction is only active when macOS confirms enforcement.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(red: 0.78, green: 0.68, blue: 0.43))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
        }
    }

    private var applicationList: some View {
        VStack(spacing: 13) {
            TextField("Search installed applications", text: Bindable(store).searchText)
                .textFieldStyle(.plain).padding(12)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
            ScrollView {
                LazyVStack(spacing: 7) {
                    ForEach(store.filteredApplications) { app in
                        HStack(spacing: 12) {
                            Image(nsImage: app.icon).resizable().frame(width: 34, height: 34)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(app.name).font(.system(size: 12, weight: .semibold))
                                Text(app.bundleIdentifier ?? app.url.path).font(.system(size: 10)).foregroundStyle(.white.opacity(0.4)).lineLimit(1)
                            }
                            Spacer()
                            Text("Not restricted").font(.system(size: 10)).foregroundStyle(.white.opacity(0.4))
                        }
                        .padding(11)
                        .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 11))
                    }
                }
            }
        }
    }

    private func metric(_ title: String, value: String, note: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title).font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(.white.opacity(0.43))
                Spacer()
                Image(systemName: icon).foregroundStyle(Color(red: 0.63, green: 0.79, blue: 0.65))
            }
            Text(value).font(.system(size: 28, weight: .bold, design: .rounded))
            Text(note).font(.system(size: 10)).foregroundStyle(.white.opacity(0.42))
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
    }
}
