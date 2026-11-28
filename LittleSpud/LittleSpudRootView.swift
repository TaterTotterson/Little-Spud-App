import AVKit
import PhotosUI
import SwiftUI
import UIKit

struct LittleSpudRootView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        ZStack {
            palette.background.ignoresSafeArea()
            if model.session == nil {
                PairingView()
            } else {
                ChatView()
            }
        }
        .foregroundStyle(palette.text)
        .font(AppTheme.font(12))
    }
}

private struct PairingView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .center, spacing: 6) {
                    Image(palette.isLight ? "TaterLogoLight" : "TaterLogoPrimary")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 152, height: 88)
                        .accessibilityLabel("Tater")
                    Text("Your Tater, wherever you are.")
                        .font(AppTheme.font(11))
                        .foregroundStyle(palette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 28)

                VStack(alignment: .leading, spacing: 15) {
                    if model.syncCode.isEmpty {
                        welcomeActions
                    } else {
                        setupForm
                    }
                }
                .padding(16)
                .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))

                Label {
                    Text("Your pairing token stays in secure device storage. The app connects directly to your Tater.")
                } icon: {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(palette.accent2)
                }
                .font(AppTheme.font(10))
                .foregroundStyle(palette.muted)
                .padding(14)
                .background(palette.panel.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))

                if !model.statusText.isEmpty {
                    StatusLine(text: model.statusText, kind: model.statusKind)
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .sheet(isPresented: $model.showScanner) {
            QRCodeScannerSheet { result in
                model.showScanner = false
                switch result {
                case .success(let value):
                    model.applyScannedCode(value)
                case .cancelled:
                    model.statusText = "QR scan cancelled."
                    model.statusKind = ""
                case .failure(let message):
                    model.statusText = message
                    model.statusKind = "error"
                }
            }
            .ignoresSafeArea()
        }
    }

    @ViewBuilder private var welcomeActions: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Pair with your Tater").font(AppTheme.font(15))
            Text("Open Spud Link in Tater, then scan the Tater App pairing code.")
                .font(AppTheme.font(11))
                .foregroundStyle(palette.muted)
        }
        Button {
            model.showScanner = true
        } label: {
            Label("Scan pairing code", systemImage: "qrcode.viewfinder").frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        HStack(spacing: 10) {
            Rectangle().fill(palette.line).frame(height: 1)
            Text("or").font(AppTheme.font(10)).foregroundStyle(palette.muted)
            Rectangle().fill(palette.line).frame(height: 1)
        }
        Button {
            model.startDemoMode()
        } label: {
            Label("Try Demo", systemImage: "sparkles").frame(maxWidth: .infinity)
        }
        .buttonStyle(SecondaryButtonStyle())
    }

    @ViewBuilder private var setupForm: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Finish pairing").font(AppTheme.font(15))
            Text("Add your name so Tater knows who’s chatting.")
                .font(AppTheme.font(11))
                .foregroundStyle(palette.muted)
        }
        FieldRow(title: "Your name", text: $model.userName, placeholder: "Your name")
            .disabled(model.isPairing)
        VStack(alignment: .leading, spacing: 6) {
            Text("Link to a person (optional)")
            pairingPersonPicker
        }
        Button {
            model.pair()
        } label: {
            HStack(spacing: 8) {
                if model.isPairing { ProgressView().controlSize(.small).tint(palette.onAccent) }
                Text(model.isPairing ? "Connecting…" : "Connect")
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PrimaryButtonStyle())
        .disabled(model.isPairing || model.userName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        Button("Use a different QR code") { model.cancelPairingSetup() }
            .buttonStyle(SecondaryButtonStyle())
            .frame(maxWidth: .infinity)
            .disabled(model.isPairing)
    }

    @ViewBuilder private var pairingPersonPicker: some View {
        if model.pairingPeopleLoading {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Loading Tater People…")
            }
            .font(AppTheme.font(11))
            .foregroundStyle(palette.muted)
        } else if model.pairingPeopleUnavailable || model.pairingPeople.isEmpty {
            Text(model.pairingPeopleUnavailable
                ? "People couldn’t be loaded. You can link a person later in Settings."
                : "No people are set up on this Tater yet.")
                .font(AppTheme.font(11))
                .foregroundStyle(palette.muted)
        } else {
            Menu {
                Button("Skip for now") { model.pairingPersonID = "" }
                ForEach(model.pairingPeople) { person in
                    Button(person.name) { model.pairingPersonID = person.id }
                }
            } label: {
                HStack {
                    Text(model.pairingPeople.first { $0.id == model.pairingPersonID }?.name ?? "Skip for now")
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                }
                .padding(11)
                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 9))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(palette.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(model.isPairing)
        }
    }
}

private struct ChatView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @FocusState private var composerFocused: Bool
    @State private var navigationOpen = false

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RadialGradient(
                    colors: [palette.accent.opacity(0.08), Color.clear],
                    center: .topTrailing,
                    startRadius: 0,
                    endRadius: 230
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    ChatHeader {
                        openNavigation()
                    }
                    Rectangle()
                        .fill(palette.line)
                        .frame(height: 1)
                    laneContent
                }
                .disabled(navigationOpen)
                .contentShape(Rectangle())
                .simultaneousGesture(openNavigationGesture)

                if navigationOpen {
                    Color.black.opacity(0.52)
                        .ignoresSafeArea()
                        .contentShape(Rectangle())
                        .onTapGesture {
                            closeNavigation()
                        }
                        .transition(.opacity)
                        .zIndex(1)

                    AppNavigationDrawer(
                        bottomSafeArea: proxy.safeAreaInsets.bottom,
                        onSelect: { lane in
                            model.activeLane = lane
                            closeNavigation()
                        }
                    )
                    .frame(width: min(264, proxy.size.width * 0.80))
                    .frame(maxHeight: .infinity)
                    .ignoresSafeArea()
                    .transition(.move(edge: .leading))
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 12, coordinateSpace: .global)
                            .onEnded { value in
                                if value.translation.width < -44,
                                   abs(value.translation.width) > abs(value.translation.height) {
                                    closeNavigation()
                                }
                            }
                    )
                    .zIndex(2)
                }
            }
        }
        .safeAreaInset(edge: .top) {
            Color.clear.frame(height: 1)
        }
        .onChange(of: model.activeLane) { lane in
            if lane != .chat {
                composerFocused = false
            }
        }
    }

    @ViewBuilder
    private var laneContent: some View {
        switch model.activeLane {
        case .notifications:
            NotificationList()
        case .chat:
            MessageList(composerFocused: composerFocused)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Composer(focused: $composerFocused)
                }
        case .home:
            HomeRoomsView()
        case .music:
            MusicPlayerView()
        case .satChat:
            SatChatView()
        case .cameras:
            CamerasView()
        case .settings:
            LittleSpudSettingsView(embedded: true)
        }
    }

    private func closeNavigation() {
        withAnimation(.easeOut(duration: 0.22)) {
            navigationOpen = false
        }
    }

    private func openNavigation() {
        withAnimation(.easeOut(duration: 0.22)) {
            navigationOpen = true
        }
    }

    private var openNavigationGesture: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .onEnded { value in
                guard !navigationOpen,
                      value.startLocation.x <= 64,
                      value.translation.width > 44,
                      abs(value.translation.width) > abs(value.translation.height) else {
                    return
                }
                openNavigation()
            }
    }
}

private struct ChatHeader: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let onOpenNavigation: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onOpenNavigation) {
                Image(systemName: "line.3.horizontal")
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(SecondaryIconButtonStyle())
            .accessibilityLabel("Open navigation menu")

            HeaderStatus()
            Button {
                model.activeLane = .settings
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(SecondaryIconButtonStyle())
            .accessibilityLabel("Settings")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(palette.background)
    }
}

private struct AppNavigationDrawer: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    let bottomSafeArea: CGFloat
    let onSelect: (LittleSpudLane) -> Void
    private let lanes: [LittleSpudLane] = [.home, .chat, .music, .satChat, .cameras, .notifications]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                Text(model.assistantDisplayName)
                    .font(.custom("Marker Felt", size: 21))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                Text("Your assistant")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 18)

            HStack(spacing: 9) {
                Circle()
                    .fill(model.hubConnected ? palette.green : palette.muted)
                    .frame(width: 7, height: 7)
                    .shadow(color: (model.hubConnected ? palette.green : palette.muted).opacity(0.35), radius: 4)
                Text(drawerConnectionText)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
            .background(palette.panel, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.line, lineWidth: 1))
            .padding(.horizontal, 6)
            .padding(.bottom, 16)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 5) {
                    ForEach(lanes, id: \.rawValue) { lane in
                        drawerButton(for: lane)
                    }
                }
            }
            .padding(.bottom, 12)

            drawerButton(for: .settings)
                .padding(.bottom, 6)

            Text("Home connection is preferred automatically. Tater Tunnel takes over when you are away.")
                .font(AppTheme.font(9))
                .foregroundStyle(palette.muted)
                .lineSpacing(3)
                .padding(.horizontal, 8)
                .padding(.top, 15)
                .overlay(alignment: .top) {
                    Rectangle().fill(palette.line).frame(height: 1)
                }

            NavigationBrandFooter()
                .padding(.top, 10)
        }
        .padding(.horizontal, 14)
        .padding(.top, 54)
        .padding(.bottom, max(20, bottomSafeArea + 8))
        .background {
            ZStack(alignment: .topLeading) {
                palette.backgroundSoft
                RadialGradient(
                    colors: [palette.accent.opacity(0.14), Color.clear],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 190
                )
            }
        }
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(palette.line)
                .frame(width: 1)
        }
    }

    private var drawerConnectionText: String {
        if model.isDemoMode { return "Demo mode" }
        guard model.hubConnected else { return "Not connected" }
        switch model.connectionRoute {
        case .home: return "Connected to Home"
        case .away: return "Connected through Tater Tunnel"
        case .unknown: return "Connected to Tater"
        }
    }

    private func drawerButton(for lane: LittleSpudLane) -> some View {
        let selected = model.activeLane == lane

        return Button {
            onSelect(lane)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: laneIcon(lane))
                    .font(AppTheme.font(17))
                    .frame(width: 24)
                Text(laneTitle(lane))
                    .font(AppTheme.font(12))
                Spacer()
                if lane == .notifications, model.notificationUnreadCount > 0 {
                    Text(String(min(model.notificationUnreadCount, 99)))
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.onAccent)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(palette.accent2, in: RoundedRectangle(cornerRadius: 6))
                }
            }
            .foregroundStyle(selected ? palette.accent2 : palette.muted)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 45, alignment: .leading)
            .background(selected ? palette.accent.opacity(0.10) : Color.clear, in: RoundedRectangle(cornerRadius: 11))
            .overlay(
                RoundedRectangle(cornerRadius: 11)
                    .stroke(selected ? palette.accent.opacity(0.45) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .foregroundStyle(selected ? palette.accent2 : palette.muted)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func laneTitle(_ lane: LittleSpudLane) -> String {
        switch lane {
        case .notifications:
            return "Notifications"
        case .chat:
            return "Chat"
        case .home:
            return "Home"
        case .music:
            return "Music"
        case .satChat:
            return "Sat Chat"
        case .cameras:
            return "Cameras"
        case .settings:
            return "Settings"
        }
    }

    private func laneIcon(_ lane: LittleSpudLane) -> String {
        switch lane {
        case .notifications:
            return "bell"
        case .chat:
            return "bubble.left"
        case .home:
            return "house"
        case .music:
            return "music.note"
        case .satChat:
            return "mic.and.signal.meter.fill"
        case .cameras:
            return "video.fill"
        case .settings:
            return "slider.horizontal.3"
        }
    }
}

private struct NavigationBrandFooter: View {
    @Environment(\.taterPalette) private var palette
    private var versionLabel: String {
        let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return version.isEmpty ? "Tater" : "Tater v\(version)"
    }

    var body: some View {
        VStack(spacing: 5) {
            Image(palette.isLight ? "TaterLogoLight" : "TaterLogoPrimary")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 60)
                .accessibilityLabel("Tater")

            Text(versionLabel)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct LittleSpudSettingsView: View {
    @Environment(\.taterPalette) private var palette
    @Environment(\.dismiss) private var dismiss
    var embedded = false

    var body: some View {
        Group {
            if embedded {
                NavigationStack {
                    settingsContent
                        .toolbar(.hidden, for: .navigationBar)
                }
            } else {
                NavigationStack {
                    settingsContent
                        .navigationTitle("Settings")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbarBackground(palette.background, for: .navigationBar)
                        .toolbarBackground(.visible, for: .navigationBar)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") { dismiss() }
                                    .foregroundStyle(palette.accent2)
                            }
                        }
                }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
    }

    private var settingsContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("TATER")
                        .font(AppTheme.font(9))
                        .tracking(1.1)
                        .foregroundStyle(palette.accent2)
                    Text("Settings")
                        .font(AppTheme.font(20))
                }

                ServerSettingsDirectory()

                VStack(alignment: .leading, spacing: 9) {
                    Text("THIS PHONE")
                        .font(AppTheme.font(10).weight(.semibold))
                        .foregroundStyle(palette.accent2)
                    NavigationLink {
                        PhoneSettingsView()
                    } label: {
                        SettingsRow(symbol: "iphone", title: "Phone preferences", subtitle: "Notifications, voice, units and pairing") {
                            Image(systemName: "chevron.right")
                                .font(AppTheme.font(11))
                                .foregroundStyle(palette.muted)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
                }
            }
            .padding(16)
        }
        .background(palette.background)
    }
}

private struct PhoneSettingsView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    private var personSelection: Binding<String> {
        Binding(
            get: { model.personSettings.linkedPersonID },
            set: { personID in
                guard !personID.isEmpty, personID != model.personSettings.linkedPersonID else { return }
                model.saveLinkedPerson(personID)
            }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(spacing: 0) {
                    SettingsRow(symbol: "link", title: "Paired Tater", subtitle: pairedTaterSubtitle) {
                        Text(model.hubConnected ? "Online" : "Offline")
                            .font(AppTheme.font(9))
                            .foregroundStyle(model.hubConnected ? palette.green : palette.muted)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background((model.hubConnected ? palette.green : palette.muted).opacity(0.11), in: Capsule())
                    }
                    SettingsDivider()
                    SettingsRow(symbol: "person.crop.circle", title: "Linked person", subtitle: "Identity used by chat and personal features") {
                        if model.personSettings.people.isEmpty {
                            Text("None").font(AppTheme.font(10)).foregroundStyle(palette.muted)
                        } else {
                            Picker("Person", selection: personSelection) {
                                if model.personSettings.linkedPersonID.isEmpty { Text("Choose").tag("") }
                                ForEach(model.personSettings.people) { person in
                                    Text(person.name).tag(person.id)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(palette.accent2)
                            .disabled(model.personLinkLoading)
                        }
                    }
                    SettingsDivider()
                    SettingsRow(symbol: "bell", title: "Notifications", subtitle: "Alerts, snapshots, and video clips") {
                        Toggle("Notifications", isOn: Binding(
                            get: { model.notificationsEnabled },
                            set: { value in if value != model.notificationsEnabled { model.toggleNotifications() } }
                        ))
                        .labelsHidden()
                        .tint(palette.accent2)
                        .toggleStyle(CompactSettingsToggleStyle())
                    }
                    SettingsDivider()
                    SettingsRow(symbol: "speaker.wave.2", title: "Read replies aloud", subtitle: "Tater voice responses") {
                        Toggle("Read replies aloud", isOn: Binding(
                            get: { model.ttsEnabled },
                            set: { value in if value != model.ttsEnabled { model.toggleTTS() } }
                        ))
                        .labelsHidden()
                        .tint(palette.accent2)
                        .toggleStyle(CompactSettingsToggleStyle())
                    }
                    SettingsDivider()
                    SettingsRow(symbol: "thermometer.medium", title: "Temperature", subtitle: "Used throughout Home") {
                        HStack(spacing: 2) {
                            ForEach(LittleSpudTemperatureUnitPreference.allCases) { preference in
                                Button { model.setTemperatureUnitPreference(preference) } label: {
                                    Text(preference.title).font(AppTheme.font(10))
                                        .frame(minWidth: 29, minHeight: 27)
                                        .foregroundStyle(model.temperatureUnitPreference == preference ? palette.background : palette.muted)
                                        .background(model.temperatureUnitPreference == preference ? palette.accent2 : .clear, in: RoundedRectangle(cornerRadius: 5))
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Temperature unit \(preference.title)")
                            }
                        }
                        .padding(2)
                        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 7))
                    }
                    SettingsDivider()
                    NavigationLink {
                        TemperatureRoomLocationsView()
                    } label: {
                        SettingsRow(symbol: "house.and.flag", title: "Temperature rooms", subtitle: "Choose inside and outside rooms") {
                            Image(systemName: "chevron.right")
                                .font(AppTheme.font(10))
                                .foregroundStyle(palette.muted)
                        }
                    }
                    .buttonStyle(.plain)
                }
                .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))

                if !model.personLinkError.isEmpty {
                    Text(model.personLinkError)
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.danger)
                }

                Button(role: .destructive) { model.disconnect() } label: {
                    Text("Forget pairing")
                        .font(AppTheme.font(12))
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .foregroundStyle(palette.danger)
                        .background(palette.danger.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.danger.opacity(0.3), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .background(palette.background)
        .navigationTitle("This Phone")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(palette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .task { model.refreshPersonSettings() }
    }

    private var pairedTaterSubtitle: String {
        guard let session = model.session else { return "Not paired" }
        return "\(session.hubName) · \(session.displayNodeName)"
    }
}

private struct SettingsRow<Trailing: View>: View {
    @Environment(\.taterPalette) private var palette
    let symbol: String
    let title: String
    let subtitle: String
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(AppTheme.font(17))
                .foregroundStyle(palette.accent2)
                .frame(width: 34, height: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(AppTheme.font(12)).foregroundStyle(palette.text)
                Text(subtitle).font(AppTheme.font(9)).foregroundStyle(palette.muted).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing()
        }
        .padding(.horizontal, 13)
        .frame(minHeight: 58)
        .contentShape(Rectangle())
    }
}

private struct CompactSettingsToggleStyle: ToggleStyle {
    @Environment(\.taterPalette) private var palette
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Capsule().fill(configuration.isOn ? palette.accent2 : palette.panelStrong)
                .frame(width: 34, height: 20)
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle().fill(palette.text).frame(width: 16, height: 16).padding(2)
                }
                .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

private struct SettingsDivider: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        Rectangle().fill(palette.line).frame(height: 1).padding(.leading, 59)
    }
}

private struct TemperatureRoomLocationsView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 11) {
                Text("Tater suggests a location from each room name. Tap either choice to remember your preference.")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .padding(.bottom, 3)

                if model.temperatureRooms.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "thermometer.medium.slash")
                            .font(AppTheme.font(30))
                            .foregroundStyle(palette.muted)
                        Text("No temperature rooms are available yet.")
                            .font(AppTheme.font(12))
                        Text("Refresh Home after Tater reports its rooms and sensors.")
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(24)
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                } else {
                    ForEach(model.temperatureRooms) { room in
                        TemperatureRoomLocationRow(room: room)
                    }

                    if !model.temperatureRoomLocationOverrides.isEmpty {
                        Button {
                            model.resetTemperatureRoomLocations()
                        } label: {
                            Label("Reset to suggested locations", systemImage: "arrow.counterclockwise")
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.accent2)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(18)
        }
        .background(palette.background)
        .navigationTitle("Temperature Rooms")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(palette.background, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .task { model.refreshHome() }
    }
}

private struct TemperatureRoomLocationRow: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let room: LittleSpudHomeRoom

    private var location: Binding<LittleSpudTemperatureRoomLocation> {
        Binding(
            get: { model.temperatureRoomLocation(for: room) },
            set: { model.setTemperatureRoomLocation($0, roomID: room.id) }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "thermometer.medium")
                    .foregroundStyle(palette.green)
                Text(room.name)
                    .font(AppTheme.font(12))
                    .lineLimit(1)
                Spacer()
                if !model.hasTemperatureRoomLocationOverride(roomID: room.id) {
                    Text("Suggested")
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                }
            }

            Picker("Room location", selection: location) {
                ForEach(LittleSpudTemperatureRoomLocation.allCases) { location in
                    Text(location.title)
                        .tag(location)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(13)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(palette.line, lineWidth: 1)
        )
    }
}

private struct HeaderStatus: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        VStack(alignment: .center, spacing: 3) {
            Text(laneTitle)
                .font(AppTheme.font(17))
                .foregroundStyle(palette.text)
                .lineLimit(1)
            HStack(spacing: 6) {
                Circle()
                    .fill(connectionColor)
                    .frame(width: 7, height: 7)
                Text("\(model.connectionStatusText) · \(model.assistantDisplayName)")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var laneTitle: String {
        switch model.activeLane {
        case .notifications:
            return "Notifications"
        case .home:
            return "Home"
        case .music:
            return "Music"
        case .satChat:
            return "Sat Chat"
        case .cameras:
            return "Cameras"
        case .chat:
            return model.assistantDisplayName
        case .settings:
            return "Settings"
        }
    }

    private var connectionColor: Color {
        model.hubConnected ? palette.green : palette.muted
    }
}

private struct SatChatView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SATELLITE NETWORK")
                        .font(AppTheme.font(9))
                        .tracking(1.1)
                        .foregroundStyle(palette.accent2)
                    Text(model.satChatSnapshot.call == nil ? "Connected displays" : "Live connection")
                        .font(AppTheme.font(24))
                    Text(model.satChatSnapshot.call == nil
                         ? "Choose a satellite for an immediate private connection."
                         : "Audio and video stay on your Tater network.")
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.muted)
                }

                if let call = model.satChatSnapshot.call {
                    VStack(spacing: 14) {
                        if call.mode.lowercased() == "video" {
                            if let image = model.satChatRemoteVideoFrame {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, minHeight: 210, maxHeight: 330)
                                    .clipShape(RoundedRectangle(cornerRadius: 13))
                            } else {
                                VStack(spacing: 12) {
                                    Image(systemName: "video.fill").font(AppTheme.font(44))
                                    Text("Waiting for camera").font(AppTheme.font(15))
                                }
                                .foregroundStyle(palette.muted)
                                .frame(minHeight: 210)
                            }
                        } else {
                            Image(systemName: "waveform.circle.fill")
                                .font(AppTheme.font(58))
                                .foregroundStyle(palette.green)
                        }
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(call.targetName.isEmpty ? call.callerName : call.targetName)
                                    .font(AppTheme.font(15))
                                Text(call.mode.lowercased() == "video" ? "Video + audio connected" : "Audio connected")
                                    .font(AppTheme.font(10))
                                    .foregroundStyle(palette.muted)
                            }
                            Spacer()
                            Label("Live", systemImage: "circle.fill")
                                .font(AppTheme.font(9))
                                .foregroundStyle(palette.green)
                        }
                        Button(role: .destructive) { model.endSatChat() } label: {
                            Label("End Sat Chat", systemImage: "phone.down.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity)
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
                } else {
                    if model.satChatSnapshot.participants.isEmpty && !model.satChatLoading {
                        Text("No Sat Chat satellites are available.")
                            .foregroundStyle(palette.muted)
                            .padding(.vertical, 28)
                            .frame(maxWidth: .infinity)
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(model.satChatSnapshot.participants.enumerated()), id: \.element.id) { index, participant in
                            Button { model.startSatChat(with: participant) } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: participant.video ? "video.fill" : "speaker.wave.2.fill")
                                        .font(AppTheme.font(16))
                                        .foregroundStyle(participant.busy ? palette.muted : palette.accent2)
                                        .frame(width: 40, height: 40)
                                        .background(palette.accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(participant.name).font(AppTheme.font(12))
                                        Text(participant.busy ? "Busy" : (participant.video ? "Video + audio available" : "Audio available"))
                                            .font(AppTheme.font(10)).foregroundStyle(palette.muted)
                                    }
                                    Spacer()
                                    Text(participant.busy ? "Busy" : "Connect")
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(participant.busy ? palette.muted : palette.accent2)
                                    Image(systemName: "chevron.right")
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(palette.muted)
                                }
                                .padding(.horizontal, 12)
                                .frame(minHeight: 66)
                            }
                            .buttonStyle(.plain)
                            .disabled(participant.busy || model.satChatLoading)
                            if index < model.satChatSnapshot.participants.count - 1 {
                                Rectangle().fill(palette.line).frame(height: 1).padding(.leading, 64)
                            }
                        }
                    }
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                if !model.satChatError.isEmpty {
                    StatusLine(text: model.satChatError, kind: "error")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 18)
        }
        .refreshable { model.refreshSatChat() }
    }
}

private struct LittleSpudCameraFeed: Identifiable, Equatable {
    let roomID: String
    let roomName: String
    let cameraID: String
    let cameraName: String

    var id: String { "\(roomID)|\(cameraID)" }
}

private struct CamerasView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @State private var selectedFeedID: String?

    private var feeds: [LittleSpudCameraFeed] {
        var result: [LittleSpudCameraFeed] = []
        for room in model.homeSnapshot.rooms {
            for camera in room.cameras?.cameraPreviews ?? [] {
                result.append(LittleSpudCameraFeed(
                    roomID: room.id,
                    roomName: room.name,
                    cameraID: camera.id,
                    cameraName: camera.label
                ))
            }
        }

        return result.sorted { lhs, rhs in
            let roomOrder = lhs.roomName.localizedCaseInsensitiveCompare(rhs.roomName)
            if roomOrder != .orderedSame {
                return roomOrder == .orderedAscending
            }
            return lhs.cameraName.localizedCaseInsensitiveCompare(rhs.cameraName) == .orderedAscending
        }
    }

    private var selectedFeed: LittleSpudCameraFeed? {
        feeds.first { $0.id == selectedFeedID }
    }

    var body: some View {
        Group {
            if let selectedFeed {
                CameraLiveView(feed: selectedFeed) {
                    selectedFeedID = nil
                }
            } else {
                cameraDirectory
            }
        }
        .task {
            model.refreshHome()
        }
        .task(id: feeds.map(\.id)) {
            await refreshDirectorySnapshots()
        }
        .onChange(of: feeds.map(\.id)) { availableIDs in
            if let selectedFeedID, !availableIDs.contains(selectedFeedID) {
                self.selectedFeedID = nil
            }
        }
    }

    private var cameraDirectory: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("LIVE VIDEO")
                        .font(AppTheme.font(9))
                        .tracking(1.1)
                        .foregroundStyle(palette.accent2)
                    Text("Cameras at a glance")
                        .font(AppTheme.font(24))
                    Text("Choose a camera or doorbell to open its live view.")
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.muted)
                }
                .padding(.bottom, 4)

                if model.homeLoading && feeds.isEmpty {
                    HStack(spacing: 10) {
                        ProgressView().tint(palette.accent2)
                        Text("Loading cameras…")
                            .foregroundStyle(palette.muted)
                    }
                    .frame(maxWidth: .infinity, minHeight: 140)
                } else if feeds.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "video.slash.fill")
                            .font(AppTheme.font(44))
                            .foregroundStyle(palette.muted)
                        Text("No camera feeds available")
                            .font(AppTheme.font(15))
                        Text(model.homeError.isEmpty
                             ? "Add a camera integration in Tater to see it here."
                             : model.homeError)
                            .font(AppTheme.font(12))
                            .foregroundStyle(model.homeError.isEmpty ? palette.muted : palette.danger)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, minHeight: 240)
                    .padding(20)
                    .background(palette.panel, in: RoundedRectangle(cornerRadius: 20))
                } else {
                    ForEach(feeds) { feed in
                        Button {
                            selectedFeedID = feed.id
                        } label: {
                            HStack(spacing: 14) {
                                ZStack(alignment: .bottomTrailing) {
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(palette.panelRaised)
                                    if let snapshot = model.homeCameraSnapshot(
                                        roomID: feed.roomID,
                                        cameraID: feed.cameraID
                                    ) {
                                        Image(uiImage: snapshot)
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        Image(systemName: "video.fill")
                                            .font(AppTheme.font(25))
                                            .foregroundStyle(palette.accent2)
                                    }
                                    if model.isHomeCameraLoading(
                                        roomID: feed.roomID,
                                        cameraID: feed.cameraID
                                    ) {
                                        ProgressView()
                                            .controlSize(.mini)
                                            .tint(.white)
                                            .frame(width: 23, height: 23)
                                            .background(Color.black.opacity(0.58), in: Circle())
                                            .padding(5)
                                    }
                                }
                                .frame(width: 84, height: 58)
                                .clipShape(RoundedRectangle(cornerRadius: 14))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(feed.cameraName)
                                        .font(AppTheme.font(15))
                                        .foregroundStyle(palette.text)
                                        .lineLimit(1)
                                    Text(feed.roomName)
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(palette.muted)
                                        .lineLimit(1)
                                }
                                Spacer()
                                Circle()
                                    .fill(palette.green)
                                    .frame(width: 8, height: 8)
                                Image(systemName: "chevron.right")
                                    .font(AppTheme.font(10))
                                    .foregroundStyle(palette.muted)
                            }
                            .padding(12)
                            .background(palette.panel, in: RoundedRectangle(cornerRadius: 18))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18)
                                    .stroke(palette.line, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Open \(feed.cameraName) in \(feed.roomName)")
                    }
                }
            }
            .padding(18)
        }
        .refreshable {
            model.refreshHome(force: true)
            await refreshDirectorySnapshots()
        }
    }

    private func refreshDirectorySnapshots() async {
        for feed in feeds {
            guard !Task.isCancelled, model.activeLane == .cameras else { return }
            await model.refreshHomeCameraSnapshot(
                roomID: feed.roomID,
                cameraID: feed.cameraID
            )
            do {
                try await Task.sleep(nanoseconds: 100_000_000)
            } catch {
                return
            }
        }
    }
}

private struct CameraLiveView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let feed: LittleSpudCameraFeed
    let onClose: () -> Void

    private var snapshot: UIImage? {
        model.homeCameraSnapshot(roomID: feed.roomID, cameraID: feed.cameraID)
    }

    private var error: String {
        model.homeCameraError(roomID: feed.roomID, cameraID: feed.cameraID)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(SecondaryIconButtonStyle())
                    .accessibilityLabel("Back to cameras")
                    VStack(alignment: .leading, spacing: 2) {
                        Text(feed.cameraName)
                            .font(AppTheme.font(20))
                            .lineLimit(1)
                        Text(feed.roomName)
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                    }
                    Spacer()
                    HStack(spacing: 6) {
                        Circle()
                            .fill(palette.green)
                            .frame(width: 8, height: 8)
                        Text("LIVE")
                            .font(AppTheme.font(9))
                    }
                    .foregroundStyle(palette.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.black.opacity(0.46), in: Capsule())
                }

                ZStack {
                    Color.black
                    if let snapshot {
                        Image(uiImage: snapshot)
                            .resizable()
                            .scaledToFit()
                    } else if model.isHomeCameraLoading(roomID: feed.roomID, cameraID: feed.cameraID) {
                        VStack(spacing: 12) {
                            ProgressView().tint(palette.accent2)
                            Text("Connecting to camera…")
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.muted)
                        }
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "video.slash.fill")
                                .font(AppTheme.font(42))
                                .foregroundStyle(error.isEmpty ? palette.muted : palette.danger)
                            Text(error.isEmpty ? "Waiting for camera" : "Camera unavailable")
                                .font(AppTheme.font(15))
                                .foregroundStyle(palette.muted)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(palette.line, lineWidth: 1)
                )

                if !error.isEmpty {
                    StatusLine(text: error, kind: "error")
                }

                Text("Live view updates continuously while this screen is open.")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
            }
            .padding(18)
        }
        .task(id: feed.id) {
            while !Task.isCancelled && model.activeLane == .cameras {
                let started = Date()
                await model.refreshHomeCameraSnapshot(roomID: feed.roomID, cameraID: feed.cameraID)
                let delay = max(0.05, 0.35 - Date().timeIntervalSince(started))
                do {
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                } catch {
                    return
                }
            }
        }
    }
}

private struct MessageList: View {
    @EnvironmentObject private var model: LittleSpudViewModel
    let composerFocused: Bool

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 9) {
                    if model.messages.isEmpty {
                        EmptyChatView()
                    }
                    ForEach(model.messages) { message in
                        MessageBubble(message: message, completed: model.completedMessageId == message.id)
                            .id(message.id)
                    }
                    if model.isTyping {
                        TypingBubble()
                            .id("typing")
                    }
                    Color.clear
                        .frame(height: 8)
                        .id("message-bottom")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 18)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: model.messages.count) { _ in
                scrollToBottom(proxy)
            }
            .onChange(of: model.messages.last?.content ?? "") { _ in
                followLatestContent(proxy)
            }
            .onChange(of: model.isTyping) { _ in
                scrollToBottom(proxy)
            }
            .onChange(of: composerFocused) { focused in
                scrollToBottom(proxy, animated: focused)
            }
            .onAppear {
                scrollToBottom(proxy, animated: false)
            }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy, animated: Bool = true) {
        let delays: [Double] = [0, 0.05, 0.18, 0.35]
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let scroll = {
                    proxy.scrollTo("message-bottom", anchor: .bottom)
                }
                if animated {
                    withAnimation(.easeOut(duration: 0.22)) {
                        scroll()
                    }
                } else {
                    scroll()
                }
            }
        }
    }

    private func followLatestContent(_ proxy: ScrollViewProxy) {
        DispatchQueue.main.async {
            proxy.scrollTo("message-bottom", anchor: .bottom)
        }
    }
}

private struct NotificationList: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 14) {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("INBOX")
                                .font(AppTheme.font(9))
                                .tracking(1.05)
                                .foregroundStyle(palette.accent2)
                            Text("Today")
                                .font(AppTheme.font(20))
                        }
                        Spacer()
                        Button("Mark all read") { model.markNotificationsRead() }
                            .font(AppTheme.font(11))
                            .foregroundStyle(palette.accent2)
                            .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if model.notifications.isEmpty {
                        EmptyNotificationsView()
                    }
                    ForEach(model.notifications) { message in
                        NotificationCard(message: message)
                            .id(message.id)
                    }
                    Color.clear
                        .frame(height: 28)
                        .id("notification-bottom")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 18)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: model.notifications.count) { _ in
                scrollToBottom(proxy)
            }
            .onAppear {
                model.markNotificationsRead()
                scrollToBottom(proxy, animated: false)
            }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy, animated: Bool = true) {
        let delays: [Double] = [0, 0.05, 0.18]
        for delay in delays {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let scroll = {
                    proxy.scrollTo("notification-bottom", anchor: .bottom)
                }
                if animated {
                    withAnimation(.easeOut(duration: 0.22)) {
                        scroll()
                    }
                } else {
                    scroll()
                }
            }
        }
    }
}

private struct NotificationCard: View {
    @Environment(\.taterPalette) private var palette
    let message: LittleSpudMessage

    private var title: String {
        let explicit = message.notificationTitle?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !explicit.isEmpty {
            return explicit
        }
        guard let divider = message.content.range(of: "\n\n") else {
            return "Tater alert"
        }
        let parsed = String(message.content[..<divider.lowerBound])
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return parsed.isEmpty ? "Tater alert" : parsed
    }

    private var bodyText: String {
        message.notificationDisplayBody
    }

    private var faceIDSummary: String? {
        message.notificationFaceIDSummary
    }

    private var faceIDAccent: Color {
        guard let faceIDSummary else { return palette.accent2 }
        return faceIDSummary.localizedCaseInsensitiveContains("recognized")
            ? palette.green
            : palette.accent2
    }

    private var isUrgent: Bool {
        let priority = message.notificationPriority?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        return ["critical", "emergency", "high", "urgent"].contains(priority)
    }

    private var accent: Color {
        isUrgent ? palette.danger : palette.accent2
    }

    private var timestamp: String {
        if Calendar.current.isDateInToday(message.createdAt) {
            return message.createdAt.formatted(date: .omitted, time: .shortened)
        }
        return message.createdAt.formatted(date: .abbreviated, time: .shortened)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !message.attachments.isEmpty {
                MediaAttachmentGrid(
                    attachments: message.attachments,
                    notificationCaption: NotificationMediaCaption(title: title, detail: bodyText == title ? "" : bodyText)
                )
            }
            HStack(spacing: 11) {
                if message.attachments.isEmpty {
                Image(systemName: isUrgent ? "exclamationmark.triangle.fill" : "bell.fill")
                    .font(AppTheme.font(14))
                    .foregroundStyle(accent)
                    .frame(width: 38, height: 38)
                    .background(accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                    if !bodyText.isEmpty && bodyText != title {
                        Text(bodyText)
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                            .lineLimit(3)
                    }
                }

                Spacer(minLength: 8)
                Text(timestamp)
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
            }
            .padding(12)

            if let faceIDSummary {
                HStack(spacing: 8) {
                    Image(
                        systemName: faceIDSummary.localizedCaseInsensitiveContains("recognized")
                            ? "person.crop.circle.badge.checkmark"
                            : "person.crop.circle.badge.questionmark"
                    )
                    .font(AppTheme.font(16))
                    Text(faceIDSummary)
                        .font(AppTheme.font(10))
                        .lineLimit(2)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(faceIDAccent)
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .background(faceIDAccent.opacity(0.1), in: RoundedRectangle(cornerRadius: 11))
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(faceIDAccent.opacity(0.24), lineWidth: 1)
                )
                .accessibilityLabel("Face ID: \(faceIDSummary)")
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isUrgent ? accent.opacity(0.48) : palette.line, lineWidth: 1)
        )
        .accessibilityElement(children: message.attachments.isEmpty ? .combine : .contain)
    }
}

private struct HomeOverviewContributor: Identifiable {
    let id: String
    let roomName: String
    let sourceName: String
    let reportedValue: String
    let usedValue: String
    let temperatureLocation: LittleSpudTemperatureRoomLocation?
    let included: Bool
    let controlRoomID: String?
    let controlCategoryID: String?

    init(
        id: String,
        roomName: String,
        sourceName: String,
        reportedValue: String,
        usedValue: String,
        temperatureLocation: LittleSpudTemperatureRoomLocation? = nil,
        included: Bool = true,
        controlRoomID: String? = nil,
        controlCategoryID: String? = nil
    ) {
        self.id = id
        self.roomName = roomName
        self.sourceName = sourceName
        self.reportedValue = reportedValue
        self.usedValue = usedValue
        self.temperatureLocation = temperatureLocation
        self.included = included
        self.controlRoomID = controlRoomID
        self.controlCategoryID = controlCategoryID
    }
}

private struct HomeOverviewThermostatReference: Identifiable {
    let roomID: String
    let roomName: String
    let categoryID: String

    var id: String {
        "\(roomID)-\(categoryID)"
    }
}

private struct HomeOverviewStat: Identifiable {
    let id: String
    let value: String
    let label: String
    let symbol: String
    let color: Color
    let contributors: [HomeOverviewContributor]
    let thermostats: [HomeOverviewThermostatReference]

    init(
        id: String,
        value: String,
        label: String,
        symbol: String,
        color: Color,
        contributors: [HomeOverviewContributor] = [],
        thermostats: [HomeOverviewThermostatReference] = []
    ) {
        self.id = id
        self.value = value
        self.label = label
        self.symbol = symbol
        self.color = color
        self.contributors = contributors
        self.thermostats = thermostats
    }
}

private func homeOverviewPriority(_ stat: HomeOverviewStat) -> Int {
    switch stat.id {
    case "leak": return 0
    case "doors": return 1
    case "locks": return 2
    case let id where id.hasPrefix("temperature-"): return 3
    case "humidity": return 4
    case "lights": return 5
    case "fans": return 6
    case "motion": return 7
    default: return 8
    }
}

private func homeUpdateAge(_ date: Date) -> String {
    let minutes = Int(max(0, min(3_650 * 86_400, Date().timeIntervalSince(date))) / 60)
    if minutes < 1 { return "Just now" }
    if minutes < 60 { return "\(minutes) min ago" }
    if minutes < 1_440 { return "\(minutes / 60) hr ago" }
    let days = minutes / 1_440
    return "\(days) day\(days == 1 ? "" : "s") ago"
}

private struct HomeAttentionBanner: View {
    @Environment(\.taterPalette) private var palette
    let stat: HomeOverviewStat
    let onSelect: () -> Void

    private var title: String {
        if stat.id == "leak" { return "Leak detected" }
        if stat.id == "doors", stat.value == "1",
           stat.contributors.first?.controlCategoryID == "garage_door" {
            return "Garage door is open"
        }
        return "\(stat.value) \(stat.label)"
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.triangle")
                    .font(AppTheme.font(17))
                    .foregroundStyle(palette.danger)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(AppTheme.font(14).weight(.semibold))
                        .foregroundStyle(palette.text)
                    Text(stat.contributors.first.map {
                        stat.contributors.count == 1 ? $0.roomName : "\(stat.contributors.count) groups · See details"
                    } ?? "View details")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
                    .accessibilityHidden(true)
            }
            .padding(11)
            .frame(minHeight: 50)
            .background(palette.danger.opacity(0.08), in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(palette.danger.opacity(0.32), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

private struct HomeBriefCard: View {
    @Environment(\.taterPalette) private var palette
    let brief: LittleSpudHomeBrief
    @State private var expanded = false

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 0..<12: return "Good morning."
        case 12..<18: return "Good afternoon."
        default: return "Good evening."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Label("HOME BRIEF", systemImage: "sparkles")
                    .font(AppTheme.font(10).weight(.semibold))
                    .tracking(0.9)
                    .foregroundStyle(palette.accent2)
                Spacer()
                if let updatedAt = brief.updatedAt {
                    let age = homeUpdateAge(updatedAt)
                    Text("Generated \(age == "Just now" ? "just now" : age)")
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                }
            }
            Text(greeting)
                .font(AppTheme.font(29))
                .foregroundStyle(palette.text)
                .accessibilityAddTraits(.isHeader)
            Text(brief.text)
                .font(AppTheme.font(14))
                .foregroundStyle(palette.text)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            if !brief.sections.isEmpty {
                Rectangle().fill(palette.line).frame(height: 1)
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "text.alignleft")
                            .foregroundStyle(palette.accent2)
                        Text(brief.sections.map(\.title).joined(separator: " & "))
                        Spacer()
                        Image(systemName: expanded ? "chevron.up" : "chevron.down")
                            .foregroundStyle(palette.muted)
                    }
                    .font(AppTheme.font(12))
                    .foregroundStyle(palette.text)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(expanded ? "Expanded" : "Collapsed")

                if expanded {
                    ForEach(brief.sections) { section in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(section.title)
                                .font(AppTheme.font(12).weight(.semibold))
                                .foregroundStyle(palette.text)
                            Text(section.text)
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 13)
        .padding(.top, 13)
        .padding(.bottom, brief.sections.isEmpty || expanded ? 13 : 2)
        .background(palette.accent.opacity(0.075), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.accent.opacity(0.25), lineWidth: 1))
    }
}

private struct HomeOverviewCard: View {
    let stats: [HomeOverviewStat]
    let onSelect: (HomeOverviewStat) -> Void

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)],
            spacing: 8
        ) {
            ForEach(stats) { stat in
                if stat.contributors.isEmpty {
                    HomeOverviewMetric(stat: stat)
                } else {
                    Button { onSelect(stat) } label: { HomeOverviewMetric(stat: stat) }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows more details")
                }
            }
        }
    }
}

private struct PillFlowLayout: Layout {
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let availableWidth = proposal.width ?? .greatestFiniteMagnitude
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var contentWidth: CGFloat = 0
        var contentHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let nextWidth = rowWidth == 0 ? size.width : rowWidth + horizontalSpacing + size.width
            if rowWidth > 0 && nextWidth > availableWidth {
                contentWidth = max(contentWidth, rowWidth)
                contentHeight += rowHeight + verticalSpacing
                rowWidth = size.width
                rowHeight = size.height
            } else {
                rowWidth = nextWidth
                rowHeight = max(rowHeight, size.height)
            }
        }

        contentWidth = max(contentWidth, rowWidth)
        contentHeight += rowHeight
        return CGSize(
            width: proposal.width ?? contentWidth,
            height: contentHeight
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }
            subview.place(
                at: CGPoint(x: x, y: y),
                anchor: .topLeading,
                proposal: ProposedViewSize(width: size.width, height: size.height)
            )
            x += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

private struct HomeOverviewMetric: View {
    @Environment(\.taterPalette) private var palette
    let stat: HomeOverviewStat

    private var label: String {
        switch stat.id {
        case "temperature-indoor": return "Avg. indoor temp"
        case "temperature-outdoor": return "Avg. outdoor temp"
        case "humidity": return "Avg. humidity"
        case "lights": return "Lights"
        case "fans":
            if stat.contributors.count == 1, let room = stat.contributors.first?.roomName {
                return "Fans · \(room)"
            }
            return "Fans"
        default: return stat.label
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: stat.id == "temperature-indoor" ? "thermometer.medium" : stat.symbol)
                .font(AppTheme.font(16))
                .foregroundStyle(palette.accent2)
                .frame(width: 23)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(["lights", "fans"].contains(stat.id) ? "\(stat.value) on" : stat.value)
                    .font(AppTheme.font(16).weight(.semibold)).monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(label)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 53, alignment: .leading)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(palette.line, lineWidth: 1)
        )
    }
}

private struct HomeOverviewDetailsSheet: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.dismiss) private var dismiss
    let stat: HomeOverviewStat

    private var liveThermostats: [(
        reference: HomeOverviewThermostatReference,
        category: LittleSpudHomeCategory
    )] {
        stat.thermostats.compactMap { reference in
            guard let room = model.homeRoom(id: reference.roomID),
                  let category = room.categories.first(where: {
                      $0.id == reference.categoryID
                          && $0.controlType == "thermostat"
                          && !$0.readOnly
                  }) else {
                return nil
            }
            return (reference, category)
        }
    }

    private var includedContributorCount: Int {
        stat.contributors.filter(\.included).count
    }

    private var liveLightsOn: Int {
        guard stat.id == "lights" else { return 0 }
        return stat.contributors.reduce(0) { total, contributor in
            guard let roomID = contributor.controlRoomID,
                  let categoryID = contributor.controlCategoryID,
                  let room = model.homeRoom(id: roomID),
                  let category = room.categories.first(where: { $0.id == categoryID }) else {
                return total
            }
            return total + homePoweredOnCount(category)
        }
    }

    private var displayValue: String {
        stat.id == "lights" ? "\(liveLightsOn)" : stat.value
    }

    private var displayLabel: String {
        guard stat.id == "lights" else { return stat.label }
        return liveLightsOn == 1 ? "light on" : "lights on"
    }

    private var selectedTemperatureTitle: String {
        stat.id == "temperature-outdoor" ? "Outside" : "Inside"
    }

    private var selectedTemperatureContributors: [HomeOverviewContributor] {
        stat.contributors.filter(\.included)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(displayLabel.capitalized).font(AppTheme.font(15))
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark").font(AppTheme.font(16))
                                .foregroundStyle(palette.muted)
                                .frame(width: 38, height: 38)
                                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close home details")
                    }
                    HStack(spacing: 13) {
                        Image(systemName: stat.symbol)
                            .font(AppTheme.font(22))
                            .foregroundStyle(stat.color)
                            .frame(width: 46, height: 46)
                            .background(stat.color.opacity(0.14), in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(displayValue)
                                .font(AppTheme.font(16))
                                .monospacedDigit()
                            Text(displayLabel.capitalized)
                                .font(AppTheme.font(10))
                                .foregroundStyle(palette.muted)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 12))

                    if !liveThermostats.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(liveThermostats.count == 1 ? "Thermostat" : "Thermostats")
                                .font(AppTheme.font(10))
                                .foregroundStyle(palette.muted)
                                .textCase(.uppercase)
                                .tracking(0.7)
                            ForEach(liveThermostats, id: \.reference.id) { item in
                                if liveThermostats.count > 1 {
                                    Text(item.reference.roomName)
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(palette.muted)
                                }
                                HomeControlCard(
                                    roomID: item.reference.roomID,
                                    category: item.category
                                )
                            }
                        }
                    }

                    Text(
                        stat.id.hasPrefix("temperature-")
                            ? "\(includedContributorCount) reading\(includedContributorCount == 1 ? "" : "s") used"
                            : "\(stat.contributors.count) contributing room\(stat.contributors.count == 1 ? "" : "s")"
                    )
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                        .textCase(.uppercase)
                        .tracking(0.7)

                    if stat.id == "lights" {
                        LazyVStack(spacing: 9) {
                            ForEach(stat.contributors) { contributor in
                                HomeOverviewLightControlRow(contributor: contributor)
                            }
                        }
                    } else if stat.id.hasPrefix("temperature-") {
                        temperatureContributorSection(
                            title: selectedTemperatureTitle,
                            contributors: selectedTemperatureContributors
                        )
                    } else {
                        LazyVStack(spacing: 9) {
                            ForEach(stat.contributors) { contributor in
                                HomeOverviewContributorRow(
                                    contributor: contributor,
                                    color: stat.color
                                )
                            }
                        }
                    }
                }
                .padding(15)
            }
            .background(palette.panel)
            .toolbar(.hidden, for: .navigationBar)
        }
        .background(Color.clear)
        .modifier(HomeOverviewSheetPresentation())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    @ViewBuilder
    private func temperatureContributorSection(
        title: String,
        contributors: [HomeOverviewContributor]
    ) -> some View {
        if !contributors.isEmpty {
            VStack(alignment: .leading, spacing: 9) {
                Text(title)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .textCase(.uppercase)
                    .tracking(0.7)
                ForEach(contributors) { contributor in
                    HomeOverviewContributorRow(
                        contributor: contributor,
                        color: stat.color
                    )
                }
            }
        }
    }
}

private struct HomeOverviewSheetPresentation: ViewModifier {
    @Environment(\.taterPalette) private var palette
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.4, *) {
            content
                .presentationBackground(palette.panel)
                .presentationCornerRadius(22)
        } else {
            content
        }
    }
}


private struct HomeOverviewLightControlRow: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let contributor: HomeOverviewContributor
    @State private var brightnessPreview: Double?

    private var liveControl: (
        roomID: String,
        category: LittleSpudHomeCategory
    )? {
        guard let roomID = contributor.controlRoomID,
              let categoryID = contributor.controlCategoryID,
              let room = model.homeRoom(id: roomID),
              let category = room.categories.first(where: { $0.id == categoryID }) else {
            return nil
        }
        return (roomID, category)
    }

    var body: some View {
        if let control = liveControl {
            let onCount = homePoweredOnCount(control.category)
            let anyOn = onCount > 0
            let action = anyOn ? "turn_off" : "turn_on"
            let busy = model.isHomeControlInFlight(
                roomID: control.roomID,
                categoryID: control.category.id
            )
            let supportsBrightness = control.category.supportsBrightness
                && control.category.supports("set_brightness")
            let supportsAppearance = control.category.supports("set_color")
                || control.category.supports("set_color_temperature")
            let shownBrightness = brightnessPreview ?? control.category.brightness
            VStack(spacing: supportsBrightness || supportsAppearance ? 8 : 0) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(contributor.roomName)
                            .font(AppTheme.font(12))
                            .foregroundStyle(palette.text)
                        Text(contributor.sourceName)
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                    }
                    Spacer(minLength: 10)
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(
                            onCount == 0
                                ? "All off"
                                : "\(onCount) of \(max(onCount, control.category.count)) on"
                        )
                            .font(.subheadline.monospacedDigit().weight(.semibold))
                            .foregroundStyle(anyOn ? palette.accent2 : palette.muted)
                        HStack(spacing: 5) {
                            if busy {
                                ProgressView()
                                    .controlSize(.small)
                                    .tint(palette.accent2)
                            } else {
                                Image(systemName: "power")
                            }
                            Text(anyOn ? "Tap off" : "Tap on")
                            if supportsBrightness, let shownBrightness {
                                Text("·")
                                Image(systemName: "sun.max.fill")
                                Text("\(Int(shownBrightness.rounded()))%")
                                    .monospacedDigit()
                            }
                        }
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    guard !busy, control.category.supports(action) else { return }
                    model.toggleHomePower(
                        roomID: control.roomID,
                        category: control.category
                    )
                }

                if supportsBrightness {
                    HStack(spacing: 9) {
                        Image(systemName: "sun.min.fill")
                            .font(AppTheme.font(9))
                            .foregroundStyle(palette.muted)
                        Slider(
                            value: brightnessBinding(category: control.category),
                            in: 1...100,
                            step: 1
                        ) { editing in
                            guard !editing, let brightnessPreview else { return }
                            model.performHomeAction(
                                roomID: control.roomID,
                                category: control.category,
                                action: "set_brightness",
                                value: brightnessPreview
                            )
                        }
                        .tint(palette.accent2)
                        .controlSize(.small)
                        .disabled(busy)
                        Image(systemName: "sun.max.fill")
                            .font(AppTheme.font(9))
                            .foregroundStyle(palette.accent2)
                    }
                    .accessibilityLabel("\(contributor.roomName) brightness")
                    .accessibilityValue(
                        "\(Int((shownBrightness ?? 50).rounded())) percent"
                    )
                }
                HomeLightAppearanceControls(roomID: control.roomID, category: control.category, disabled: busy)
            }
            .padding(13)
            .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(anyOn ? palette.accent2.opacity(0.35) : palette.line, lineWidth: 1)
            )
            .onChange(of: busy) { isBusy in
                if !isBusy {
                    brightnessPreview = nil
                }
            }
            .onChange(of: control.category.brightness) { _ in
                if !busy {
                    brightnessPreview = nil
                }
            }
            .opacity(busy ? 0.72 : 1)
            .accessibilityLabel(
                "\(contributor.roomName), \(onCount) lights on, \(anyOn ? "turn all off" : "turn all on")"
            )
            .accessibilityHint(
                supportsBrightness
                    ? "Tap the room to toggle it. Use the brightness slider below to adjust it."
                    : "Tap to toggle the room."
            )
        } else {
            HomeOverviewContributorRow(
                contributor: contributor,
                color: palette.accent2
            )
        }
    }

    private func brightnessBinding(
        category: LittleSpudHomeCategory
    ) -> Binding<Double> {
        Binding(
            get: {
                max(1, min(100, brightnessPreview ?? category.brightness ?? 50))
            },
            set: { value in
                brightnessPreview = max(1, min(100, value))
            }
        )
    }
}

private struct HomeOverviewContributorRow: View {
    @Environment(\.taterPalette) private var palette
    let contributor: HomeOverviewContributor
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(contributor.roomName)
                    .font(AppTheme.font(12))
                Text(contributor.sourceName)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                if contributor.reportedValue != contributor.usedValue {
                    Text("Reported \(contributor.reportedValue)")
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                }
                if !contributor.included {
                    Text("Not included in this average")
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                }
            }
            Spacer(minLength: 10)
            Text(contributor.usedValue)
                .font(.headline.monospacedDigit())
                .foregroundStyle(contributor.included ? color : palette.muted)
        }
        .padding(13)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(palette.line, lineWidth: 1)
        )
        .opacity(contributor.included ? 1 : 0.68)
    }
}

private struct HomeRoomsView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedRoomID: String?
    @State private var selectedOverview: HomeOverviewStat?

    private var overviewStats: [HomeOverviewStat] {
        let outdoorRoomIDs = Set(
            model.homeRooms
                .filter { model.temperatureRoomLocation(for: $0) == .outdoor }
                .map(\.id)
        )
        return homeOverviewStats(
            model.homeRooms,
            temperaturePreference: model.temperatureUnitPreference,
            outdoorRoomIDs: outdoorRoomIDs,
            palette: palette
        ).enumerated().sorted { lhs, rhs in
            let left = homeOverviewPriority(lhs.element)
            let right = homeOverviewPriority(rhs.element)
            return left == right ? lhs.offset < rhs.offset : left < right
        }.map(\.element)
    }

    var body: some View {
        let stats = overviewStats
        let alert = stats.first { ["leak", "doors", "locks"].contains($0.id) }
        let metrics = stats.filter { $0.id != alert?.id }
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                            .font(AppTheme.font(12))
                            .foregroundStyle(palette.muted)
                        Spacer(minLength: 0)
                        if model.isDemoMode {
                            Text("Sample data")
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.muted)
                        }
                        Button {
                            model.refreshHome(force: true)
                        } label: {
                            Group {
                                if model.homeLoading {
                                    ProgressView().tint(palette.accent2)
                                } else {
                                    Image(systemName: "arrow.clockwise")
                                }
                            }
                            .font(AppTheme.font(14))
                            .foregroundStyle(palette.muted)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Refresh Home")
                    }

                    if !model.homeError.isEmpty {
                        HomeErrorBanner(message: model.homeError) {
                            model.refreshHome(force: true)
                        }
                    }

                    if let alert {
                        HomeAttentionBanner(stat: alert) {
                            let ids = Set(alert.contributors.compactMap(\.controlRoomID))
                            if ids.count == 1, let id = ids.first {
                                selectedRoomID = id
                            } else {
                                selectedOverview = alert
                            }
                        }
                    }

                    if let brief = model.homeSnapshot.brief {
                        HomeBriefCard(brief: brief)
                    }

                    if model.homeLoading && model.homeRooms.isEmpty {
                        HomeLoadingView()
                    } else if model.homeRooms.isEmpty {
                        EmptyHomeView()
                    } else {
                        if !metrics.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("LIVE FROM YOUR TATER")
                                        .font(AppTheme.font(10).weight(.semibold))
                                        .tracking(0.9)
                                        .foregroundStyle(palette.accent2)
                                    Spacer()
                                    Text(homeUpdateAge(model.homeSnapshot.readingsUpdatedAt))
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(palette.muted)
                                }
                                .accessibilityAddTraits(.isHeader)
                                HomeOverviewCard(stats: metrics) { selectedOverview = $0 }
                            }
                        }
                        HStack {
                            Text("Rooms")
                                .font(AppTheme.font(20))
                                .accessibilityAddTraits(.isHeader)
                            Spacer()
                            Text("\(model.homeRooms.count) room\(model.homeRooms.count == 1 ? "" : "s")")
                                .font(AppTheme.font(11))
                                .foregroundStyle(palette.muted)
                        }
                        .padding(.top, 2)

                        VStack(spacing: 0) {
                            ForEach(Array(model.homeRooms.enumerated()), id: \.element.id) { index, room in
                                Button {
                                    selectedRoomID = room.id
                                } label: {
                                    HomeRoomCard(room: room)
                                }
                                .buttonStyle(.plain)
                                if index < model.homeRooms.count - 1 {
                                    Rectangle().fill(palette.line).frame(height: 1)
                                }
                            }
                        }
                        .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }

                    Color.clear.frame(height: 28)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
            .background(palette.background)
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            model.refreshHome()
#if DEBUG
            if ProcessInfo.processInfo.environment["LITTLE_SPUD_PREVIEW_ROOM"] == "1" {
                selectedRoomID = model.homeRooms.first?.id
            }
#endif
        }
        .task(id: scenePhase) {
            guard scenePhase == .active, !model.isDemoMode else { return }
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 30_000_000_000) } catch { return }
                model.refreshHomeWhileVisible()
            }
        }
        .sheet(item: $selectedOverview) { stat in
            HomeOverviewDetailsSheet(stat: stat)
        }
        .sheet(isPresented: Binding(get: { selectedRoomID != nil }, set: { if !$0 { selectedRoomID = nil } })) {
            if let roomID = selectedRoomID {
                NavigationStack {
                    HomeRoomDetailView(roomID: roomID)
                }
                .environmentObject(model)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
            }
        }
    }
}

private struct HomeRoomCard: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let room: LittleSpudHomeRoom

    private var displaySummary: [String] {
        room.summary.map { line in
            for category in room.categories where ["temperature", "climate"].contains(category.id) {
                guard let currentTemperature = category.currentTemperature else { continue }
                let prefix = "\(category.name):"
                guard line.lowercased().hasPrefix(prefix.lowercased()) else { continue }
                let displayUnit = model.temperatureUnitPreference.resolvedUnit(
                    reportedUnit: category.temperatureUnit
                )
                let temperature = homeConvertTemperature(
                    currentTemperature,
                    from: category.temperatureUnit,
                    to: displayUnit
                )
                var value = homeTemperatureDisplay(temperature, unit: displayUnit)
                if category.id == "climate", !category.hvacMode.isEmpty {
                    value += " · \(category.hvacMode.replacingOccurrences(of: "_", with: " ").capitalized)"
                }
                return "\(category.name): \(value)"
            }
            return line
        }
    }

    private var temperature: String? {
        guard let category = room.categories.first(where: {
            ["temperature", "climate"].contains($0.id) && $0.currentTemperature != nil
        }), let current = category.currentTemperature else { return nil }
        let unit = model.temperatureUnitPreference.resolvedUnit(reportedUnit: category.temperatureUnit)
        return homeTemperatureDisplay(
            homeConvertTemperature(current, from: category.temperatureUnit, to: unit),
            unit: unit
        )
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: roomIcon)
                .font(AppTheme.font(17))
                .foregroundStyle(palette.accent2)
                .frame(width: 40, height: 40)
                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 11))

            VStack(alignment: .leading, spacing: 3) {
                Text(room.name)
                    .font(AppTheme.font(12))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                Text(displaySummary.isEmpty ? "Connected devices ready" : displaySummary.prefix(2).joined(separator: " · "))
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 2) {
                if let temperature {
                    Text(temperature.replacingOccurrences(of: "F", with: "").replacingOccurrences(of: "C", with: ""))
                        .font(AppTheme.font(12)).monospacedDigit()
                        .foregroundStyle(palette.accent2)
                }
                Text("\(room.deviceCount) device\(room.deviceCount == 1 ? "" : "s")")
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
            }
            Image(systemName: "chevron.right")
                .font(AppTheme.font(10))
                .foregroundStyle(palette.muted)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 67)
    }

    private var roomIcon: String {
        let lower = room.name.lowercased()
        if lower.contains("garage") { return "door.garage.closed" }
        if lower.contains("bed") { return "bed.double.fill" }
        if lower.contains("kitchen") { return "fork.knife" }
        if lower.contains("office") { return "desktopcomputer" }
        if lower.contains("living") { return "sofa.fill" }
        if lower.contains("bath") { return "shower.fill" }
        return "house.fill"
    }
}

private struct HomeRoomDetailView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.dismiss) private var dismiss
    let roomID: String

    var body: some View {
        Group {
            if let room = model.homeRoom(id: roomID) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("ROOM CONTROLS")
                                .font(AppTheme.font(9))
                                .tracking(1.1)
                                .foregroundStyle(palette.accent2)
                            Text(room.name)
                                .font(AppTheme.font(24))
                            Text("\(room.deviceCount) connected device\(room.deviceCount == 1 ? "" : "s")")
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.muted)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        if !model.homeError.isEmpty {
                            HomeErrorBanner(message: model.homeError) {
                                model.refreshHome(force: true)
                            }
                        }

                        if !room.sensors.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("At a glance")
                                    .font(AppTheme.font(10))
                                    .foregroundStyle(palette.muted)
                                    .textCase(.uppercase)
                                    .tracking(0.8)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(room.sensors) { sensor in
                                            HomeSensorCard(category: sensor)
                                        }
                                    }
                                }
                            }
                        }

                        if !room.controls.isEmpty || room.cameras != nil {
                            VStack(alignment: .leading, spacing: 10) {
                                if !room.controls.isEmpty {
                                    Text("Controls")
                                        .font(AppTheme.font(10))
                                        .foregroundStyle(palette.muted)
                                        .textCase(.uppercase)
                                        .tracking(0.8)
                                }
                                ForEach(room.controls) { category in
                                    HomeControlCard(roomID: room.id, category: category)
                                }
                                if let cameras = room.cameras {
                                    HomeCameraSection(roomID: room.id, category: cameras)
                                }
                            }
                        } else {
                            VStack(spacing: 10) {
                                Image(systemName: "sensor.fill")
                                    .font(AppTheme.font(30))
                                    .foregroundStyle(palette.accent2)
                                Text("This room is read-only")
                                    .font(AppTheme.font(15))
                                Text("Tater is receiving device status, but no controls are available.")
                                    .font(AppTheme.font(12))
                                    .multilineTextAlignment(.center)
                                    .foregroundStyle(palette.muted)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(palette.panel, in: RoundedRectangle(cornerRadius: 18))
                        }

                        Color.clear.frame(height: 28)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 18)
                }
                .background(palette.background)
                .navigationTitle(room.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar(.visible, for: .navigationBar)
                .toolbarBackground(palette.background, for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { dismiss() } label: {
                            Image(systemName: "xmark")
                                .font(AppTheme.font(14))
                                .foregroundStyle(palette.muted)
                        }
                        .accessibilityLabel("Close room controls")
                    }
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "house.slash")
                        .font(AppTheme.font(36))
                        .foregroundStyle(palette.muted)
                    Text("Room no longer available")
                        .font(AppTheme.font(15))
                    Button("Back to rooms") {
                        dismiss()
                    }
                    .foregroundStyle(palette.accent2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(palette.background)
            }
        }
    }
}

private struct HomeCameraSection: View {
    @Environment(\.taterPalette) private var palette
    let roomID: String
    let category: LittleSpudHomeCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 9) {
                Image(systemName: "camera.fill")
                    .font(AppTheme.font(15))
                    .foregroundStyle(palette.accent2)
                Text(category.name)
                    .font(AppTheme.font(15))
                Spacer()
                Text("\(category.count)")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.06), in: Capsule())
            }

            if category.cameraPreviews.isEmpty {
                HStack(spacing: 11) {
                    Image(systemName: "camera.fill")
                        .font(AppTheme.font(24))
                        .foregroundStyle(palette.muted)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Snapshots unavailable")
                            .font(AppTheme.font(12))
                        Text("This camera integration reports status but does not provide snapshots yet.")
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                    }
                }
                .padding(.vertical, 10)
            } else {
                ForEach(category.cameraPreviews) { camera in
                    HomeCameraSnapshotCard(roomID: roomID, camera: camera)
                }
            }
        }
        .padding(15)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(palette.line, lineWidth: 1)
        )
    }
}

private struct HomeCameraSnapshotCard: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let roomID: String
    let camera: LittleSpudCameraPreview

    private var snapshot: UIImage? {
        model.homeCameraSnapshot(roomID: roomID, cameraID: camera.id)
    }

    private var loading: Bool {
        model.isHomeCameraLoading(roomID: roomID, cameraID: camera.id)
    }

    private var error: String {
        model.homeCameraError(roomID: roomID, cameraID: camera.id)
    }

    var body: some View {
        ZStack {
            palette.panelRaised

            if let snapshot {
                Image(uiImage: snapshot)
                    .resizable()
                    .scaledToFill()
            } else {
                VStack(spacing: 8) {
                    if loading {
                        ProgressView()
                            .tint(palette.accent2)
                    } else {
                        Image(systemName: error.isEmpty ? "camera.fill" : "exclamationmark.triangle.fill")
                            .font(AppTheme.font(28))
                            .foregroundStyle(error.isEmpty ? palette.muted : palette.danger)
                    }
                    Text(error.isEmpty ? "Loading snapshot…" : "Snapshot unavailable")
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                }
            }

            VStack {
                HStack {
                    Spacer()
                    Button {
                        Task {
                            await model.refreshHomeCameraSnapshot(roomID: roomID, cameraID: camera.id)
                        }
                    } label: {
                        Group {
                            if loading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                        }
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 32, height: 32)
                        .foregroundStyle(.white)
                        .background(Color.black.opacity(0.48), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(loading)
                    .accessibilityLabel("Refresh \(camera.label) snapshot")
                }
                Spacer()
                HStack {
                    Label(camera.label, systemImage: "camera.fill")
                        .font(AppTheme.font(10))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.52), in: Capsule())
                    Spacer()
                    if !error.isEmpty && snapshot != nil {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.danger)
                            .padding(7)
                            .background(Color.black.opacity(0.52), in: Circle())
                            .accessibilityLabel("The last snapshot refresh failed")
                    }
                }
            }
            .padding(10)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(16.0 / 9.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(palette.line, lineWidth: 1)
        )
        .task(id: "\(roomID)|\(camera.id)") {
            while !Task.isCancelled {
                await model.refreshHomeCameraSnapshot(roomID: roomID, cameraID: camera.id)
                do {
                    try await Task.sleep(nanoseconds: 30_000_000_000)
                } catch {
                    return
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}

private struct HomeSensorCard: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let category: LittleSpudHomeCategory

    private var displaySummary: String {
        guard category.id == "temperature",
              let currentTemperature = category.currentTemperature else {
            return category.summary
        }
        let displayUnit = model.temperatureUnitPreference.resolvedUnit(
            reportedUnit: category.temperatureUnit
        )
        return homeTemperatureDisplay(
            homeConvertTemperature(
                currentTemperature,
                from: category.temperatureUnit,
                to: displayUnit
            ),
            unit: displayUnit
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: homeCategorySymbol(category))
                    .font(AppTheme.font(15))
                    .foregroundStyle(homeCategoryColor(category, palette: palette))
                Text(category.name)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
            Text(displaySummary)
                .font(AppTheme.font(15))
                .lineLimit(1)
        }
        .frame(minWidth: 128, alignment: .leading)
        .padding(13)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(palette.line, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

private struct HomeControlCard: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let roomID: String
    let category: LittleSpudHomeCategory

    private var busy: Bool {
        model.isHomeControlInFlight(roomID: roomID, categoryID: category.id)
    }

    private var displayName: String {
        category.controlType == "thermostat" ? "Thermostat" : category.name
    }

    private var displayTemperatureUnit: String {
        model.temperatureUnitPreference.resolvedUnit(reportedUnit: category.temperatureUnit)
    }

    private var displaySummary: String {
        guard category.controlType == "thermostat",
              let currentTemperature = category.currentTemperature else {
            return category.summary
        }
        let temperature = homeConvertTemperature(
            currentTemperature,
            from: category.temperatureUnit,
            to: displayTemperatureUnit
        )
        let mode = category.hvacMode
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
        return [
            homeTemperatureDisplay(temperature, unit: displayTemperatureUnit),
            mode,
        ]
        .filter { !$0.isEmpty }
        .joined(separator: " · ")
    }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 13) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(homeCategoryColor(category, palette: palette).opacity(0.14))
                    Image(systemName: homeCategorySymbol(category))
                        .font(AppTheme.font(22))
                        .foregroundStyle(homeCategoryColor(category, palette: palette))
                }
                .frame(width: 48, height: 48)

                VStack(alignment: .leading, spacing: 3) {
                    Text(displayName)
                        .font(AppTheme.font(15))
                    Text(displaySummary)
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.muted)
                }
                Spacer(minLength: 8)
                if busy {
                    ProgressView()
                        .tint(palette.accent2)
                } else {
                    Text("\(category.count)")
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.06), in: Capsule())
                }
            }

            switch category.controlType {
            case "light":
                HomePowerButton(
                    isOn: category.state == "on",
                    mixed: category.state == "mixed",
                    disabled: busy || !category.supports("turn_on") || !category.supports("turn_off")
                ) {
                    model.toggleHomePower(roomID: roomID, category: category)
                }
                if category.supportsBrightness {
                    HomeBrightnessControl(roomID: roomID, category: category, disabled: busy)
                }
                HomeLightAppearanceControls(roomID: roomID, category: category, disabled: busy)
            case "power":
                HomePowerButton(
                    isOn: category.state == "on",
                    mixed: category.state == "mixed",
                    disabled: busy || !category.supports("turn_on") || !category.supports("turn_off")
                ) {
                    model.toggleHomePower(roomID: roomID, category: category)
                }
            case "cover":
                HStack(spacing: 10) {
                    HomeActionButton(
                        title: "Open",
                        symbol: "arrow.up",
                        selected: category.state == "open" || category.state == "opening",
                        disabled: busy || !category.supports("open")
                    ) {
                        model.performHomeAction(roomID: roomID, category: category, action: "open")
                    }
                    HomeActionButton(
                        title: "Close",
                        symbol: "arrow.down",
                        selected: category.state == "closed" || category.state == "closing",
                        disabled: busy || !category.supports("close")
                    ) {
                        model.performHomeAction(roomID: roomID, category: category, action: "close")
                    }
                }
            case "lock":
                HStack(spacing: 10) {
                    HomeActionButton(
                        title: "Lock",
                        symbol: "lock.fill",
                        selected: category.state == "locked",
                        disabled: busy || !category.supports("lock")
                    ) {
                        model.performHomeAction(roomID: roomID, category: category, action: "lock")
                    }
                    HomeActionButton(
                        title: "Unlock",
                        symbol: "lock.open.fill",
                        selected: category.state == "unlocked",
                        disabled: busy || !category.supports("unlock")
                    ) {
                        model.performHomeAction(roomID: roomID, category: category, action: "unlock")
                    }
                }
            case "thermostat":
                HomeThermostatControl(
                    roomID: roomID,
                    category: category,
                    disabled: busy,
                    displayUnit: displayTemperatureUnit
                )
                .id("\(category.id)-\(displayTemperatureUnit)")
            default:
                EmptyView()
            }
        }
        .padding(15)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(palette.line, lineWidth: 1)
        )
    }
}

private struct HomePowerButton: View {
    @Environment(\.taterPalette) private var palette
    let isOn: Bool
    let mixed: Bool
    let disabled: Bool
    let action: () -> Void

    private var active: Bool {
        isOn || mixed
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: "power")
                    .font(.system(size: 14, weight: .bold))
                Text(active ? "Turn Off" : "Turn On")
                    .font(AppTheme.font(12))
            }
            .foregroundStyle(active ? palette.background : palette.text)
            .frame(maxWidth: .infinity)
            .frame(height: 42)
            .background(active ? palette.accent2 : palette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(active ? Color.clear : palette.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.55 : 1)
    }
}

private struct HomeLightAppearanceControls: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let roomID: String
    let category: LittleSpudHomeCategory
    let disabled: Bool

    private enum Editor: String, Identifiable {
        case color, white
        var id: String { rawValue }
        var title: String { self == .color ? "Color" : "White tone" }
        var action: String { self == .color ? "set_color" : "set_color_temperature" }
        var symbol: String { self == .color ? "paintpalette" : "sun.max" }
    }

    @State private var editor: Editor?
    @State private var colorDraft = Color.orange
    @State private var kelvinDraft = 3_500.0

    private var whiteRange: ClosedRange<Double> {
        let low = category.minColorTempKelvin
        let high = category.maxColorTempKelvin
        guard low < high else { return 2700...6500 }
        return Double(low)...Double(high)
    }

    private var draftRGB: LittleSpudLightColor? {
        var red = CGFloat.zero
        var green = CGFloat.zero
        var blue = CGFloat.zero
        guard UIColor(colorDraft).getRed(&red, green: &green, blue: &blue, alpha: nil) else { return nil }
        return LittleSpudLightColor(channels: [red, green, blue].map {
            Int((max(0, min(1, $0)) * 255).rounded())
        })
    }

    private var choices: [Editor] {
        [Editor.color, .white].filter { category.supports($0.action) }
    }

    var body: some View {
        if !choices.isEmpty {
            HStack(spacing: 8) {
                ForEach(choices) { choice in
                    Button {
                        if choice == .color {
                            if let rgb = category.rgbColor {
                                colorDraft = Color(red: Double(rgb.red) / 255, green: Double(rgb.green) / 255, blue: Double(rgb.blue) / 255)
                            } else {
                                colorDraft = TaterTheme.tater.palette.accent2
                            }
                        } else {
                            kelvinDraft = min(whiteRange.upperBound, max(whiteRange.lowerBound, Double(category.colorTempKelvin ?? 3500)))
                        }
                        editor = choice
                    } label: {
                        Label(choice.title, systemImage: choice.symbol)
                            .font(AppTheme.font(12))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(palette.panelStrong, in: RoundedRectangle(cornerRadius: 9))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(palette.accent2)
                    .disabled(disabled)
                }
            }
            .sheet(item: $editor) { choice in
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text(choice.title)
                            .font(AppTheme.font(22))
                        Spacer()
                        Button("Cancel") { editor = nil }
                            .font(AppTheme.font(13))
                            .foregroundStyle(palette.muted)
                    }
                    let count = choice == .color ? category.colorLightCount : category.whiteLightCount
                    if count > 0 && count < category.count {
                        Text("Applies to \(count) of \(category.count) lights in this room.")
                            .font(AppTheme.font(12))
                            .foregroundStyle(palette.muted)
                    }
                    if choice == .color {
                        ColorPicker("Light color", selection: $colorDraft, supportsOpacity: false)
                            .font(AppTheme.font(14))
                        if draftRGB == nil {
                            Text("Use brightness or power to turn lights off.")
                                .font(AppTheme.font(12))
                                .foregroundStyle(palette.muted)
                        }
                    } else {
                        whiteToneSlider
                    }
                    Button {
                        model.performHomeAction(
                            roomID: roomID,
                            category: category,
                            action: choice.action,
                            value: choice == .white ? kelvinDraft.rounded() : nil,
                            rgbColor: choice == .color ? draftRGB : nil
                        )
                        editor = nil
                    } label: {
                        Text("Apply")
                            .font(AppTheme.font(14))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(palette.accent)
                    .disabled(disabled || (choice == .color && draftRGB == nil))
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                .background(palette.background.ignoresSafeArea())
                .presentationDetents([.medium, .large])
            }
        }
    }

    private var whiteToneSlider: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(Int(kelvinDraft.rounded())) K").monospacedDigit()
                .font(AppTheme.font(15))
                .foregroundStyle(palette.text)
            Slider(value: $kelvinDraft, in: whiteRange)
                .tint(palette.accent2)
                .accessibilityLabel("White tone")
                .accessibilityValue("\(Int(kelvinDraft.rounded())) Kelvin")
            HStack {
                Label("Warm", systemImage: "sun.max.fill").foregroundStyle(palette.accent2)
                Spacer()
                Label("Cool", systemImage: "sun.max.fill")
                    .foregroundStyle(palette.isLight ? Color(red: 0.16, green: 0.35, blue: 0.62) : Color(red: 0.63, green: 0.79, blue: 1))
            }
            .font(AppTheme.font(12))
        }
    }
}

private struct HomeBrightnessControl: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let roomID: String
    let category: LittleSpudHomeCategory
    let disabled: Bool
    @State private var brightness: Double
    @State private var editing = false

    init(roomID: String, category: LittleSpudHomeCategory, disabled: Bool) {
        self.roomID = roomID
        self.category = category
        self.disabled = disabled
        _brightness = State(initialValue: category.brightness ?? 50)
    }

    var body: some View {
        VStack(spacing: 7) {
            HStack {
                Label("Brightness", systemImage: "sun.min.fill")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
                Spacer()
                Text("\(Int(brightness.rounded()))%")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(palette.accent2)
            }
            Slider(value: $brightness, in: 0...100, step: 1) { editingNow in
                editing = editingNow
                if !editingNow {
                    model.performHomeAction(
                        roomID: roomID,
                        category: category,
                        action: "set_brightness",
                        value: brightness
                    )
                }
            }
            .tint(palette.accent2)
            .disabled(disabled)
        }
        .onChange(of: category.brightness) { value in
            guard !editing, let value else { return }
            brightness = value
        }
    }
}

private struct HomeThermostatControl: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let roomID: String
    let category: LittleSpudHomeCategory
    let disabled: Bool
    let displayUnit: String
    @State private var targetTemperature: Double
    @State private var selectedMode: String

    init(
        roomID: String,
        category: LittleSpudHomeCategory,
        disabled: Bool,
        displayUnit: String
    ) {
        self.roomID = roomID
        self.category = category
        self.disabled = disabled
        self.displayUnit = displayUnit
        let reportedTarget = category.targetTemperature ?? category.currentTemperature
        _targetTemperature = State(
            initialValue: reportedTarget.map {
                homeConvertTemperature(
                    $0,
                    from: category.temperatureUnit,
                    to: displayUnit
                )
            } ?? (displayUnit == "C" ? 21 : 70)
        )
        _selectedMode = State(initialValue: category.hvacMode)
    }

    private var unit: String {
        displayUnit == "C" ? "C" : "F"
    }

    private var reportedUnit: String {
        category.temperatureUnit == "C" ? "C" : "F"
    }

    private var step: Double {
        if reportedUnit != unit {
            return unit == "C" ? 0.5 : 1
        }
        return max(0.5, category.temperatureStep ?? (unit == "C" ? 0.5 : 1))
    }

    private var minimum: Double {
        guard let minimum = category.minimumTemperature else {
            return unit == "C" ? 7 : 45
        }
        return homeConvertTemperature(minimum, from: reportedUnit, to: unit)
    }

    private var maximum: Double {
        guard let maximum = category.maximumTemperature else {
            return unit == "C" ? 32 : 90
        }
        return homeConvertTemperature(maximum, from: reportedUnit, to: unit)
    }

    private var currentTemperature: Double? {
        category.currentTemperature.map {
            homeConvertTemperature($0, from: reportedUnit, to: unit)
        }
    }

    var body: some View {
        VStack(spacing: 13) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Current")
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                    Text(homeTemperatureDisplay(currentTemperature, unit: unit))
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                        .monospacedDigit()
                }
                Spacer()
                if category.supports("set_temperature") {
                    HStack(spacing: 8) {
                        thermostatStepButton(symbol: "minus") {
                            setTarget(targetTemperature - step)
                        }
                        VStack(spacing: 1) {
                            Text("Set to")
                                .font(AppTheme.font(9))
                                .foregroundStyle(palette.muted)
                            Text(homeTemperatureDisplay(targetTemperature, unit: unit))
                                .font(.headline.monospacedDigit())
                        }
                        .frame(minWidth: 62)
                        thermostatStepButton(symbol: "plus") {
                            setTarget(targetTemperature + step)
                        }
                    }
                } else if let target = category.targetTemperature {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text("Set to")
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.muted)
                        Text(homeTemperatureDisplay(target, unit: unit))
                            .font(.headline.monospacedDigit())
                    }
                }
            }

            if category.supports("set_hvac_mode") && !category.availableHVACModes.isEmpty {
                PillFlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                    ForEach(category.availableHVACModes, id: \.self) { mode in
                        Button {
                            selectedMode = mode
                            model.performHomeAction(
                                roomID: roomID,
                                category: category,
                                action: "set_hvac_mode",
                                mode: mode
                            )
                        } label: {
                            Label(
                                mode.replacingOccurrences(of: "_", with: " ").capitalized,
                                systemImage: homeHVACModeSymbol(mode)
                            )
                            .font(AppTheme.font(10))
                            .foregroundStyle(
                                selectedMode == mode ? palette.background : palette.text
                            )
                            .padding(.horizontal, 11)
                            .frame(height: 34)
                            .background(
                                selectedMode == mode ? palette.accent2 : palette.panelRaised,
                                in: Capsule()
                            )
                            .overlay(
                                Capsule().stroke(
                                    selectedMode == mode ? Color.clear : palette.line,
                                    lineWidth: 1
                                )
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(disabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onChange(of: category.targetTemperature) { value in
            guard let value else { return }
            targetTemperature = homeConvertTemperature(
                value,
                from: reportedUnit,
                to: unit
            )
        }
        .onChange(of: category.hvacMode) { value in
            selectedMode = value
        }
    }

    private func thermostatStepButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(palette.text)
                .frame(width: 34, height: 34)
                .background(palette.panelRaised, in: Circle())
                .overlay(Circle().stroke(palette.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.5 : 1)
    }

    private func setTarget(_ value: Double) {
        let next = max(minimum, min(maximum, value))
        targetTemperature = next
        model.performHomeAction(
            roomID: roomID,
            category: category,
            action: "set_temperature",
            value: next,
            temperatureUnit: unit
        )
    }
}

private struct HomeActionButton: View {
    @Environment(\.taterPalette) private var palette
    let title: String
    let symbol: String
    let selected: Bool
    let disabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(AppTheme.font(12))
                .foregroundStyle(selected ? palette.background : palette.text)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(selected ? palette.accent2 : palette.panelRaised, in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(selected ? Color.clear : palette.line, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.55 : 1)
    }
}

private struct HomeErrorBanner: View {
    @Environment(\.taterPalette) private var palette
    let message: String
    let retry: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(palette.danger)
            Text(message)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Retry", action: retry)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.accent2)
        }
        .padding(12)
        .background(palette.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct HomeLoadingView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(palette.accent2)
            Text("Loading rooms from Tater…")
                .font(AppTheme.font(12))
                .foregroundStyle(palette.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 58)
    }
}

private struct EmptyHomeView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "house.and.flag")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(palette.accent2)
            Text("No rooms yet.")
                .font(AppTheme.font(15))
            Text("Assign rooms to devices in Tater integrations, then refresh this page.")
                .font(AppTheme.font(12))
                .multilineTextAlignment(.center)
                .foregroundStyle(palette.muted)
                .padding(.horizontal, 18)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 54)
    }
}

private struct MusicPlayerView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @State private var hubSection: MusicHubSection = .listen
    @State private var section: MusicLibrarySection = .search
    @State private var browseSelection: MusicBrowseSelection?
    @State private var playerOpen = false
    @State private var playersOpen = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                        if !model.musicError.isEmpty {
                            MusicErrorBanner(message: model.musicError) {
                                model.refreshMusic(force: true)
                            }
                        }

                        MusicHubSectionPicker(selection: $hubSection)

                        switch hubSection {
                        case .listen:
                            MusicListenView(openQueue: { hubSection = .queue })
                        case .library:
                            if browseSelection == nil {
                                MusicLibrarySectionPicker(selection: $section)
                            }
                            MusicLibraryContent(
                                section: $section,
                                browseSelection: $browseSelection
                            )
                        case .queue:
                            MusicQueueLibraryView()
                        }
                Color.clear.frame(height: 12)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 16)
        }
        .background(palette.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MusicMiniPlayer(openPlayer: { playerOpen = true })
                .padding(.horizontal, 12)
                .padding(.bottom, 8)
                .padding(.top, 8)
        }
        .sheet(isPresented: $playerOpen) {
            MusicPlayerSheet(openPlayers: {
                playerOpen = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { playersOpen = true }
            })
            .environmentObject(model)
            .presentationDetents([.height(570), .large])
            .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $playersOpen) {
            MusicPlayerDestinationSheet(isPresented: $playersOpen)
                .environmentObject(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            model.refreshMusic()
#if DEBUG
            playerOpen = ProcessInfo.processInfo.environment["LITTLE_SPUD_PREVIEW_PLAYER"] == "1"
            if ProcessInfo.processInfo.environment["LITTLE_SPUD_PREVIEW_PLAYING"] == "1" {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    guard model.isDemoMode,
                          let track = model.musicSnapshot.tracks.first,
                          let target = model.musicSnapshot.targets.first(where: { !$0.isLocal }) else { return }
                    model.selectedMusicTargetIDs = [target.id]
                    model.playMusic(track)
                }
            }
#endif
        }
    }
}

private enum MusicHubSection: String, CaseIterable, Identifiable {
    case listen = "Listen"
    case library = "Library"
    case queue = "Queue"
    var id: String { rawValue }
}

private struct MusicHubSectionPicker: View {
    @Environment(\.taterPalette) private var palette
    @Binding var selection: MusicHubSection

    var body: some View {
        HStack(spacing: 18) {
            ForEach(MusicHubSection.allCases) { item in
                Button {
                    withAnimation(.easeOut(duration: 0.18)) { selection = item }
                } label: {
                    Text(item.rawValue)
                        .font(AppTheme.font(11))
                        .foregroundStyle(selection == item ? palette.accent2 : palette.muted)
                        .padding(.top, 8)
                        .padding(.bottom, 10)
                        .frame(minHeight: 40)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(selection == item ? palette.accent2 : .clear).frame(height: 2)
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
        .overlay(alignment: .bottom) { Rectangle().fill(palette.line).frame(height: 1).offset(y: 1) }
    }
}

private struct MusicListenView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @State private var showsAllPicks = false
    let openQueue: () -> Void
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(alignment: .bottom) {
                MusicSectionHeading(eyebrow: "FOR YOU", title: "Start listening")
                Spacer()
                Button(showsAllPicks ? "Show less" : "See all") { showsAllPicks.toggle() }
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.accent2)
                    .buttonStyle(.plain)
            }
            if model.musicSnapshot.recommendations.isEmpty {
                Text("Your Tater picks will appear after you listen for a while.")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
                    .padding(.vertical, 24)
            } else {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 16) {
                    ForEach(showsAllPicks ? model.musicSnapshot.recommendations : Array(model.musicSnapshot.recommendations.prefix(3))) { recommendation in
                        MusicRecommendationTile(recommendation: recommendation)
                    }
                }
            }
            HStack(alignment: .bottom) {
                MusicSectionHeading(eyebrow: "UP NEXT", title: "Queue")
                Spacer()
                Button("Open", action: openQueue)
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.accent2)
                    .buttonStyle(.plain)
            }
            .padding(.top, 17)
            if model.musicQueue.isEmpty {
                Text("Choose something from your library to start a queue.")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
                    .padding(.vertical, 14)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(model.musicQueue.prefix(2).enumerated()), id: \.offset) { index, track in
                        MusicQueueTrackRow(track: track, index: index, isCurrent: index == model.musicQueueIndex)
                    }
                }
            }
        }
    }
}

private struct MusicSectionHeading: View {
    @Environment(\.taterPalette) private var palette
    let eyebrow: String
    let title: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(eyebrow).font(AppTheme.font(10)).tracking(1.15).foregroundStyle(palette.accent2)
            Text(title).font(AppTheme.font(20)).tracking(-0.45).foregroundStyle(palette.text)
        }
    }
}

private struct MusicQueueLibraryView: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("UP NEXT")
                        .font(AppTheme.font(9))
                        .tracking(1.05)
                        .foregroundStyle(palette.accent2)
                    Text(model.musicRadioName.isEmpty ? "Queue" : model.musicRadioName)
                        .font(AppTheme.font(20))
                }
                Spacer()
                Text("\(model.musicQueue.count) tracks")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
            }

            if model.musicQueue.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "music.note.list")
                        .font(AppTheme.font(20))
                        .foregroundStyle(palette.muted)
                    Text("Choose something from your library to build a playlist.")
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.muted)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 34)
                .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(Array(model.musicQueue.enumerated()), id: \.offset) { index, track in
                        MusicQueueTrackRow(track: track, index: index, isCurrent: index == model.musicQueueIndex)
                    }
                }
            }
        }
    }
}

private struct MusicBrowseSelection: Equatable {
    let section: MusicLibrarySection
    let value: String
}

private enum MusicLibrarySection: String, CaseIterable, Identifiable {
    case search = "Search"
    case genres = "Genres"
    case artists = "Artists"
    case albums = "Albums"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .search: return "magnifyingglass"
        case .genres: return "guitars.fill"
        case .artists: return "person.2.fill"
        case .albums: return "square.stack.fill"
        }
    }
}

private struct MusicLibrarySectionPicker: View {
    @Environment(\.taterPalette) private var palette
    @Binding var selection: MusicLibrarySection

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MusicLibrarySection.allCases) { section in
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            selection = section
                        }
                    } label: {
                        Label(section.rawValue, systemImage: section.symbol)
                            .font(.caption.weight(selection == section ? .semibold : .medium))
                            .foregroundStyle(selection == section ? palette.text : palette.muted)
                            .padding(.horizontal, 10)
                            .frame(height: 38)
                            .background(selection == section ? palette.panelRaised : Color.clear, in: RoundedRectangle(cornerRadius: 9))
                            .overlay(alignment: .bottom) {
                                if selection == section {
                                    Capsule()
                                        .fill(palette.accent2)
                                        .frame(height: 2)
                                        .padding(.horizontal, 10)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct MusicLibraryContent: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Binding var section: MusicLibrarySection
    @Binding var browseSelection: MusicBrowseSelection?

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    private var displayedTracks: [LittleSpudMusicTrack] {
        guard let browseSelection, browseSelection.section == .albums else {
            return model.musicSnapshot.tracks
        }
        return model.musicSnapshot.tracks.filter {
            $0.album.compare(
                browseSelection.value,
                options: [.caseInsensitive, .diacriticInsensitive]
            ) == .orderedSame
        }
    }

    var body: some View {
        switch section {
        case .search:
            search
        case .genres:
            facetGrid(title: "Genres", values: model.musicSnapshot.genres, symbol: "guitars.fill")
        case .artists:
            facetGrid(title: "Artists", values: model.musicSnapshot.artists, symbol: "person.fill")
        case .albums:
            facetGrid(title: "Albums", values: model.musicSnapshot.albums, symbol: "square.stack.fill")
        }
    }

    private var search: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let browseSelection {
                VStack(alignment: .leading, spacing: 12) {
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) {
                            self.browseSelection = nil
                            section = browseSelection.section
                        }
                        model.clearMusicBrowse()
                    } label: {
                        Label(browseSelection.section.rawValue, systemImage: "chevron.left")
                            .font(AppTheme.font(12))
                            .foregroundStyle(palette.accent2)
                    }
                    .buttonStyle(.plain)

                    Text(browseSelection.value)
                        .font(AppTheme.font(20))
                        .foregroundStyle(palette.text)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if browseSelection.section == .albums {
                        Button {
                            model.playMusicAlbum(displayedTracks)
                        } label: {
                            Label("Play Album", systemImage: "play.fill")
                                .font(AppTheme.font(15))
                                .foregroundStyle(palette.background)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(palette.accent2, in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                        .disabled(
                            displayedTracks.isEmpty
                                || model.musicLoading
                                || model.selectedMusicTargets.isEmpty
                        )
                        .opacity(
                            displayedTracks.isEmpty
                                || model.musicLoading
                                || model.selectedMusicTargets.isEmpty
                                ? 0.55
                                : 1
                        )
                    }
                }
                .padding(14)
                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
            } else {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(palette.muted)
                    TextField("Song, artist, album, or genre", text: $model.musicQuery)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit { model.searchMusic() }
                    if !model.musicQuery.isEmpty {
                        Button {
                            model.musicQuery = ""
                            model.searchMusic()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(palette.muted)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear music search")
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
            }

            HStack {
                Label(
                    browseSelection?.value
                        ?? (model.musicQuery.isEmpty ? model.musicSnapshot.trackFeedTitle : "Results"),
                    systemImage: browseSelection?.section.symbol
                        ?? (model.musicQuery.isEmpty
                            && model.musicSnapshot.trackFeedKind == "personalized"
                            ? "sparkles"
                            : "music.note.list")
                )
                .font(AppTheme.font(15))
                Spacer()
                Text("\(displayedTracks.count) tracks")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.muted)
            }

            if browseSelection == nil
                && model.musicQuery.isEmpty
                && !model.musicSnapshot.trackFeedSummary.isEmpty {
                Text(model.musicSnapshot.trackFeedSummary)
                    .font(AppTheme.font(12))
                    .foregroundStyle(palette.muted)
            }

            if model.musicLoading && (browseSelection != nil || displayedTracks.isEmpty) {
                MusicLoadingView()
            } else if displayedTracks.isEmpty {
                MusicEmptyView()
            } else {
                ForEach(displayedTracks) { track in
                    MusicTrackRow(track: track)
                }
            }
        }
    }

    private func facetGrid(title: String, values: [String], symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(title).font(AppTheme.font(15))
                Spacer()
                Text("\(values.count)")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(palette.muted)
            }
            if values.isEmpty {
                MusicFacetEmptyView(title: title)
            } else {
                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(values, id: \.self) { value in
                        Button {
                            browseSelection = MusicBrowseSelection(
                                section: section,
                                value: value
                            )
                            model.browseMusic(value)
                            section = .search
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                Image(systemName: symbol)
                                    .font(AppTheme.font(18))
                                    .foregroundStyle(palette.accent2)
                                Text(value)
                                    .font(AppTheme.font(12))
                                    .foregroundStyle(palette.text)
                                    .lineLimit(2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(14)
                            .frame(minHeight: 92)
                            .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

}

private struct MusicRecommendationTile: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let recommendation: LittleSpudMusicRecommendation

    var body: some View {
        Button {
            model.playMusicRecommendation(recommendation)
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                GeometryReader { proxy in
                    MusicArtworkView(
                        url: model.musicArtworkURL(for: recommendation),
                        cacheKey: model.musicArtworkCacheKey(for: recommendation),
                        size: proxy.size.width,
                        cornerRadius: 8,
                        symbol: "sparkles"
                    )
                }
                .aspectRatio(1, contentMode: .fit)
                Text(recommendation.name)
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                    .padding(.top, 7)
                Text(recommendation.description.isEmpty ? "\(recommendation.tracks.count) tracks" : recommendation.description)
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
                    .padding(.top, 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(model.selectedMusicTargets.isEmpty || model.musicLoading)
    }
}

private struct MusicFacetEmptyView: View {
    @Environment(\.taterPalette) private var palette
    let title: String

    var body: some View {
        Text("Sync your music catalog to browse \(title.lowercased()).")
            .font(AppTheme.font(12))
            .foregroundStyle(palette.muted)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 36)
            .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}


private struct MusicMiniPlayer: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let openPlayer: () -> Void
    private var isPlaying: Bool { model.musicPlaybackStatus == "playing" }

    var body: some View {
        HStack(spacing: 7) {
            MusicArtworkView(
                url: model.musicArtworkURL(for: model.musicCurrentTrack),
                cacheKey: model.musicArtworkCacheKey(for: model.musicCurrentTrack),
                size: 44, cornerRadius: 10, symbol: "waveform"
            )
            .onTapGesture(perform: openPlayer)
            Button(action: openPlayer) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(model.musicCurrentTrack?.title ?? "Nothing playing")
                        .font(AppTheme.font(11))
                        .foregroundStyle(palette.text)
                        .lineLimit(1)
                    Text([model.musicCurrentTrack?.displayArtist, model.musicTargetSummary]
                        .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button { model.toggleMusicPlayback() } label: {
                Group {
                    if model.musicTransportLoading {
                        ProgressView().tint(palette.background)
                    } else {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(AppTheme.font(17))
                    }
                }
                .frame(width: 40, height: 40)
                .foregroundStyle(palette.background)
                .background(palette.accent2, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(model.musicCurrentTrack == nil || model.musicTransportLoading)
            .accessibilityLabel(isPlaying ? "Pause" : "Play")
            Button { model.skipMusic(1) } label: {
                Image(systemName: "forward.end")
                    .font(AppTheme.font(17))
                    .frame(width: 40, height: 40)
                    .foregroundStyle(palette.text)
                    .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(model.musicCurrentTrack == nil || model.musicTransportLoading)
            .accessibilityLabel("Next")
        }
        .padding(8)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.accent.opacity(0.24), lineWidth: 1))
    }
}

private struct MusicPlayerSheet: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Environment(\.dismiss) private var dismiss
    let openPlayers: () -> Void
    private var isPlaying: Bool { model.musicPlaybackStatus == "playing" }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HStack {
                    Text("Now playing").font(AppTheme.font(10)).foregroundStyle(palette.muted)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(AppTheme.font(16))
                            .foregroundStyle(palette.muted)
                            .frame(width: 38, height: 38)
                            .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close player")
                }
                .padding(.bottom, 15)
                MusicArtworkView(
                    url: model.musicArtworkURL(for: model.musicCurrentTrack),
                    cacheKey: model.musicArtworkCacheKey(for: model.musicCurrentTrack),
                    size: 230, cornerRadius: 16, symbol: "waveform"
                )
                .padding(.bottom, 17)
                Text(model.musicCurrentTrack?.title ?? "Nothing playing")
                    .font(AppTheme.font(18))
                    .foregroundStyle(palette.text)
                    .multilineTextAlignment(.center)
                Text(model.musicCurrentTrack?.subtitle ?? "Choose something from your library")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                Button(action: openPlayers) {
                    HStack(spacing: 5) {
                        Image(systemName: "hifispeaker")
                        Text(model.musicTargetSummary).lineLimit(1)
                        Image(systemName: "chevron.down")
                    }
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.accent2)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 10)
                    .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(palette.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(.top, 12)
                HStack(spacing: 19) {
                    MusicTransportButton(symbol: "backward.end", label: "Previous", size: 34) { model.skipMusic(-1) }
                    MusicTransportButton(
                        symbol: isPlaying ? "pause.fill" : "play.fill",
                        label: isPlaying ? "Pause" : "Play", size: 44,
                        prominent: true, isLoading: model.musicTransportLoading
                    ) { model.toggleMusicPlayback() }
                    MusicTransportButton(symbol: "forward.end", label: "Next", size: 34) { model.skipMusic(1) }
                }
                .disabled(model.musicCurrentTrack == nil || model.musicTransportLoading)
                .padding(.top, 26)
                .padding(.bottom, 11)
                HStack(spacing: 8) {
                    Image(systemName: "speaker.wave.2").font(AppTheme.font(15))
                    Slider(
                        value: Binding(
                            get: { Double(model.musicVolumePercent) },
                            set: { model.setMusicVolume($0) }
                        ),
                        in: 0...100, step: 1,
                        onEditingChanged: { if !$0 { model.commitMusicVolume() } }
                    )
                    .tint(palette.accent2)
                    Text("\(model.musicVolumePercent)%")
                        .font(AppTheme.font(10)).monospacedDigit()
                        .frame(width: 33, alignment: .trailing)
                }
                .foregroundStyle(palette.muted)
                .padding(.horizontal, 8)
            }
            .padding(15)
        }
        .background(palette.panel.ignoresSafeArea())
    }
}


private struct MusicQueueTrackRow: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let track: LittleSpudMusicTrack
    let index: Int
    let isCurrent: Bool

    var body: some View {
        Button {
            model.playMusicQueueTrack(at: index)
        } label: {
            HStack(spacing: 9) {
                MusicArtworkView(
                    url: model.musicArtworkURL(for: track),
                    cacheKey: model.musicArtworkCacheKey(for: track),
                    size: 30,
                    cornerRadius: 6,
                    symbol: isCurrent ? "waveform" : "music.note"
                )
                VStack(alignment: .leading, spacing: 2) {
                    Text(track.title)
                        .font(AppTheme.font(11))
                        .foregroundStyle(isCurrent ? palette.accent2 : palette.text)
                        .lineLimit(1)
                    Text(track.displayArtist)
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                Text(track.durationDisplay)
                    .font(AppTheme.font(9)).monospacedDigit()
                    .foregroundStyle(palette.muted)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { Rectangle().fill(palette.line).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .disabled(model.musicLoading)
        .accessibilityLabel("Play \(track.title) by \(track.displayArtist)")
        .accessibilityHint(isCurrent ? "Restarts the current song" : "Skips to this song")
    }
}

private struct MusicPlayerDestinationSheet: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 9) {
                    if model.musicSnapshot.targets.isEmpty {
                        Label("No playback devices are available", systemImage: "speaker.slash")
                            .font(AppTheme.font(12))
                            .foregroundStyle(palette.muted)
                            .padding(.vertical, 40)
                    } else {
                        ForEach(model.musicSnapshot.targets) { target in
                            Button {
                                model.toggleMusicTarget(target.id)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: target.systemImage)
                                        .font(AppTheme.font(15))
                                        .foregroundStyle(palette.accent2)
                                        .frame(width: 30)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(target.label)
                                            .font(AppTheme.font(12))
                                            .foregroundStyle(palette.text)
                                            .lineLimit(2)
                                        Text(target.routeSummary)
                                            .font(AppTheme.font(10))
                                            .foregroundStyle(palette.muted)
                                    }
                                    Spacer(minLength: 8)
                                    Image(systemName: model.selectedMusicTargetIDs.contains(target.id) ? "checkmark.circle.fill" : "circle")
                                        .font(AppTheme.font(18))
                                        .foregroundStyle(
                                            model.selectedMusicTargetIDs.contains(target.id)
                                                ? palette.accent2
                                                : palette.muted
                                        )
                                }
                                .padding(13)
                                .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(palette.line, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
            }
            .background(palette.background)
            .navigationTitle("Play on")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { isPresented = false }
                        .foregroundStyle(palette.accent2)
                }
            }
        }
    }
}

private struct MusicArtworkView: View {
    @Environment(\.taterPalette) private var palette
    let url: URL?
    let cacheKey: String
    let size: CGFloat
    let cornerRadius: CGFloat
    let symbol: String
    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else if url != nil {
                ZStack {
                    placeholder
                    ProgressView().tint(palette.background)
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: "\(cacheKey)|\(url?.absoluteString ?? "")") {
            image = nil
            guard let url else { return }
            image = await LittleSpudMusicArtworkCache.shared.image(
                for: url,
                cacheKey: cacheKey
            )
        }
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.37, green: 0.22, blue: 0.16), palette.panelRaised, Color(red: 0.09, green: 0.15, blue: 0.16)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: symbol)
                .font(.system(size: max(14, size * 0.18)))
                .foregroundStyle(palette.text.opacity(0.75))
        }
    }
}


private struct MusicTransportButton: View {
    @Environment(\.taterPalette) private var palette
    let symbol: String
    let label: String
    let size: CGFloat
    var prominent = false
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(prominent ? palette.accent2 : .clear)
                if isLoading {
                    ProgressView()
                        .tint(prominent ? palette.background : palette.text)
                        .scaleEffect(size >= 48 ? 0.82 : 0.68)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: prominent ? 18 : 14, weight: .bold))
                        .foregroundStyle(prominent ? palette.background : palette.muted)
                }
            }
            .frame(width: size, height: size)
        }
        .buttonStyle(MusicTransportPressStyle())
        .accessibilityLabel(isLoading ? "Playback command in progress" : label)
    }
}

private struct MusicTransportPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

private struct MusicTrackRow: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let track: LittleSpudMusicTrack

    private var isCurrent: Bool {
        model.musicCurrentTrack?.id == track.id
    }

    var body: some View {
        Button {
            model.playMusic(track)
        } label: {
            HStack(spacing: 12) {
                MusicArtworkView(
                    url: model.musicArtworkURL(for: track),
                    cacheKey: model.musicArtworkCacheKey(for: track),
                    size: 44,
                    cornerRadius: 11,
                    symbol: isCurrent ? "waveform" : "music.note"
                )

                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title)
                        .font(AppTheme.font(12))
                        .foregroundStyle(palette.text)
                        .lineLimit(1)
                    Text(track.subtitle.isEmpty ? track.genre : track.subtitle)
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                }
                Spacer(minLength: 6)
                if !track.durationDisplay.isEmpty {
                    Text(track.durationDisplay)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(palette.muted)
                }
                Image(systemName: "play.fill")
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.accent2)
            }
            .padding(12)
            .background(palette.panel, in: RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isCurrent ? palette.accent.opacity(0.55) : palette.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(model.musicLoading || model.selectedMusicTargets.isEmpty)
    }
}

private struct MusicErrorBanner: View {
    @Environment(\.taterPalette) private var palette
    let message: String
    let retry: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(palette.danger)
            Text(message)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Retry", action: retry)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.accent2)
        }
        .padding(12)
        .background(palette.danger.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct MusicLoadingView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 12) {
            ProgressView()
                .tint(palette.accent2)
            Text("Loading music from Tater…")
                .font(AppTheme.font(12))
                .foregroundStyle(palette.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 52)
    }
}

private struct MusicEmptyView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "music.note.list")
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(palette.accent2)
            Text("No music found.")
                .font(AppTheme.font(15))
            Text("Connect and scan a library in Music Core, or try another search.")
                .font(AppTheme.font(12))
                .multilineTextAlignment(.center)
                .foregroundStyle(palette.muted)
                .padding(.horizontal, 18)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 50)
    }
}

private func homeCategorySymbol(_ category: LittleSpudHomeCategory) -> String {
    switch category.id {
    case "light":
        return category.state == "off" ? "lightbulb" : "lightbulb.fill"
    case "fan":
        return "fan.fill"
    case "switch":
        return "switch.2"
    case "plug":
        return "powerplug.fill"
    case "garage_door":
        return ["open", "opening"].contains(category.state) ? "door.garage.open" : "door.garage.closed"
    case "cover":
        return ["open", "opening"].contains(category.state) ? "rectangle.compress.vertical" : "rectangle.expand.vertical"
    case "entry_sensor":
        return "rectangle.portrait.and.arrow.right"
    case "lock":
        return category.state == "unlocked" ? "lock.open.fill" : "lock.fill"
    case "motion":
        return "figure.walk.motion"
    case "camera":
        return "camera.fill"
    case "leak":
        return "drop.triangle.fill"
    case "climate":
        return homeHVACModeSymbol(category.hvacMode)
    case "temperature":
        return "thermometer.medium"
    case "humidity":
        return "humidity.fill"
    case "illuminance":
        return "sun.max.fill"
    case "energy":
        return "bolt.fill"
    case "battery":
        return "battery.75"
    case "media_player":
        return "speaker.wave.2.fill"
    case "presence":
        return "person.crop.circle.fill"
    case "network_device":
        return "wifi"
    default:
        return "sensor.fill"
    }
}

private func homeCategoryColor(_ category: LittleSpudHomeCategory, palette: TaterPalette) -> Color {
    if category.id == "leak" && ["leak_detected", "wet", "active"].contains(category.state) {
        return palette.danger
    }
    if category.id == "entry_sensor" && category.summary.lowercased().contains("open") && !category.summary.lowercased().contains("all closed") {
        return palette.danger
    }
    if category.id == "climate" {
        return category.hvacMode == "off" ? palette.muted : palette.accent2
    }
    if category.state == "on" || category.state == "open" || category.state == "unlocked" || category.state == "mixed" {
        return palette.accent2
    }
    if category.readOnly {
        return palette.green
    }
    return palette.muted
}

private func homeHVACModeSymbol(_ mode: String) -> String {
    switch mode.lowercased() {
    case "heat", "heating":
        return "flame.fill"
    case "cool", "cooling":
        return "snowflake"
    case "auto", "automatic":
        return "a.circle.fill"
    case "off":
        return "power"
    case "fan", "fan_only":
        return "fan.fill"
    default:
        return "thermometer.medium"
    }
}

private func homeTemperatureDisplay(_ value: Double?, unit: String) -> String {
    guard let value else { return "—" }
    let rounded = value.rounded()
    let number = abs(value - rounded) < 0.05
        ? String(Int(rounded))
        : String(format: "%.1f", value)
    return "\(number)°\(unit == "C" ? "C" : "F")"
}

private func homeConvertTemperature(
    _ value: Double,
    from sourceUnit: String,
    to targetUnit: String
) -> Double {
    let source = sourceUnit.uppercased() == "C" ? "C" : "F"
    let target = targetUnit.uppercased() == "C" ? "C" : "F"
    guard source != target else { return value }
    return target == "C"
        ? (value - 32) * 5 / 9
        : value * 9 / 5 + 32
}

private func homeFirstNumber(_ text: String) -> Double? {
    let token = text.split { character in
        !(character.isNumber || character == "." || character == "-")
    }.first
    return token.flatMap { Double($0) }
}

private func homePoweredOnCount(_ category: LittleSpudHomeCategory) -> Int {
    if let onCount = category.onCount {
        return max(0, onCount)
    }
    if category.state == "on" {
        return max(1, category.count)
    }
    if category.state == "mixed" {
        return max(1, Int(homeFirstNumber(category.summary) ?? 1))
    }
    return 0
}

private func homeOpenCount(_ category: LittleSpudHomeCategory) -> Int {
    if let openCount = category.openCount {
        return max(0, openCount)
    }
    if ["open", "opening"].contains(category.state) {
        return max(1, category.count)
    }
    let summary = category.summary.lowercased()
    if summary.contains("open") && !summary.contains("closed") {
        return max(1, Int(homeFirstNumber(summary) ?? 1))
    }
    return 0
}

private func homeOverviewStats(
    _ rooms: [LittleSpudHomeRoom],
    temperaturePreference: LittleSpudTemperatureUnitPreference,
    outdoorRoomIDs: Set<String>,
    palette: TaterPalette
) -> [HomeOverviewStat] {
    var lightsOn = 0
    var fansOn = 0
    var doorsOpen = 0
    var unlocked = 0
    var leakDetected = false
    var motionDetected = false
    var lightContributors: [HomeOverviewContributor] = []
    var fanContributors: [HomeOverviewContributor] = []
    var doorContributors: [HomeOverviewContributor] = []
    var lockContributors: [HomeOverviewContributor] = []
    var leakContributors: [HomeOverviewContributor] = []
    var motionContributors: [HomeOverviewContributor] = []
    var thermostatReferences: [HomeOverviewThermostatReference] = []
    var temperatures: [(
        roomID: String,
        roomName: String,
        value: Double,
        unit: String,
        sourceName: String,
        location: LittleSpudTemperatureRoomLocation
    )] = []
    var thermostatTemperatureUnit: String?
    var humidityValues: [(
        roomID: String,
        roomName: String,
        value: Double,
        sourceName: String
    )] = []

    for room in rooms {
        for category in room.categories {
            switch category.id {
            case "light":
                let onCount = homePoweredOnCount(category)
                lightsOn += onCount
                let value = onCount == 0
                    ? "All off"
                    : "\(onCount) of \(max(onCount, category.count)) on"
                lightContributors.append(
                    HomeOverviewContributor(
                        id: "lights-\(room.id)",
                        roomName: room.name,
                        sourceName: homeCategorySourceName(category, singular: "light"),
                        reportedValue: value,
                        usedValue: value,
                        controlRoomID: room.id,
                        controlCategoryID: category.id
                    )
                )
            case "fan":
                let onCount = homePoweredOnCount(category)
                fansOn += onCount
                if onCount > 0 {
                    let value = "\(onCount) of \(max(onCount, category.count)) on"
                    fanContributors.append(
                        HomeOverviewContributor(
                            id: "fans-\(room.id)",
                            roomName: room.name,
                            sourceName: homeCategorySourceName(category, singular: "fan"),
                            reportedValue: value,
                            usedValue: value
                        )
                    )
                }
            case "garage_door", "entry_sensor":
                let openCount = homeOpenCount(category)
                doorsOpen += openCount
                if openCount > 0 {
                    let value = "\(openCount) open"
                    doorContributors.append(
                        HomeOverviewContributor(
                            id: "doors-\(room.id)-\(category.id)",
                            roomName: room.name,
                            sourceName: homeCategorySourceName(
                                category,
                                singular: category.id == "garage_door"
                                    ? "garage door"
                                    : "door/window sensor"
                            ),
                            reportedValue: value,
                            usedValue: value,
                            controlRoomID: room.id,
                            controlCategoryID: category.id
                        )
                    )
                }
            case "lock":
                let unlockedCount: Int
                if category.state == "unlocked" {
                    unlockedCount = max(1, category.count)
                } else if category.state == "mixed" {
                    unlockedCount = max(1, Int(homeFirstNumber(category.summary) ?? 1))
                } else {
                    unlockedCount = 0
                }
                unlocked += unlockedCount
                if unlockedCount > 0 {
                    let value = "\(unlockedCount) unlocked"
                    lockContributors.append(
                        HomeOverviewContributor(
                            id: "locks-\(room.id)",
                            roomName: room.name,
                            sourceName: homeCategorySourceName(category, singular: "lock"),
                            reportedValue: value,
                            usedValue: value,
                            controlRoomID: room.id,
                            controlCategoryID: category.id
                        )
                    )
                }
            case "leak":
                let value = category.summary.lowercased()
                let active = value.contains("leak detected") || ["wet", "active"].contains(category.state)
                leakDetected = leakDetected || active
                if active {
                    leakContributors.append(
                        HomeOverviewContributor(
                            id: "leak-\(room.id)",
                            roomName: room.name,
                            sourceName: homeCategorySourceName(category, singular: "leak sensor"),
                            reportedValue: "Alert",
                            usedValue: "Alert",
                            controlRoomID: room.id,
                            controlCategoryID: category.id
                        )
                    )
                }
            case "motion":
                let active = category.summary.lowercased().contains("motion detected")
                motionDetected = motionDetected || active
                if active {
                    motionContributors.append(
                        HomeOverviewContributor(
                            id: "motion-\(room.id)",
                            roomName: room.name,
                            sourceName: homeCategorySourceName(category, singular: "motion sensor"),
                            reportedValue: "Active",
                            usedValue: "Active"
                        )
                    )
                }
            default:
                break
            }
        }

        if let temperature = room.categories.first(where: { $0.id == "temperature" }),
           let value = temperature.currentTemperature {
            temperatures.append(
                (
                    room.id,
                    room.name,
                    value,
                    temperature.temperatureUnit,
                    homeMeasurementSourceName(temperature, measurement: "temperature"),
                    outdoorRoomIDs.contains(room.id) ? .outdoor : .indoor
                )
            )
        } else if let climate = room.categories.first(where: { $0.id == "climate" }),
                  let value = climate.currentTemperature {
            temperatures.append(
                (
                    room.id,
                    room.name,
                    value,
                    climate.temperatureUnit,
                    "Thermostat",
                    outdoorRoomIDs.contains(room.id) ? .outdoor : .indoor
                )
            )
        }
        if thermostatTemperatureUnit == nil,
           let climate = room.categories.first(where: { $0.id == "climate" }),
           climate.currentTemperature != nil {
            thermostatTemperatureUnit = climate.temperatureUnit
        }
        if let climate = room.categories.first(where: {
            $0.id == "climate"
                && $0.controlType == "thermostat"
                && !$0.readOnly
        }) {
            thermostatReferences.append(
                HomeOverviewThermostatReference(
                    roomID: room.id,
                    roomName: room.name,
                    categoryID: climate.id
                )
            )
        }

        if let humidity = room.categories.first(where: { $0.id == "humidity" }),
           let value = homeFirstNumber(humidity.summary) {
            humidityValues.append(
                (
                    room.id,
                    room.name,
                    value,
                    homeMeasurementSourceName(humidity, measurement: "humidity")
                )
            )
        }
    }

    var stats: [HomeOverviewStat] = []
    if leakDetected {
        stats.append(HomeOverviewStat(id: "leak", value: "Alert", label: "leak detected", symbol: "drop.triangle.fill", color: palette.danger, contributors: leakContributors))
    }
    if doorsOpen > 0 {
        stats.append(HomeOverviewStat(id: "doors", value: "\(doorsOpen)", label: doorsOpen == 1 ? "door open" : "doors open", symbol: "door.left.hand.open", color: palette.danger, contributors: doorContributors))
    }
    if unlocked > 0 {
        stats.append(HomeOverviewStat(id: "locks", value: "\(unlocked)", label: unlocked == 1 ? "door unlocked" : "doors unlocked", symbol: "lock.open.fill", color: palette.danger, contributors: lockContributors))
    }
    if lightsOn > 0 {
        stats.append(HomeOverviewStat(id: "lights", value: "\(lightsOn)", label: lightsOn == 1 ? "light on" : "lights on", symbol: "lightbulb.fill", color: palette.accent2, contributors: lightContributors))
    }
    if fansOn > 0 {
        stats.append(HomeOverviewStat(id: "fans", value: "\(fansOn)", label: fansOn == 1 ? "fan on" : "fans on", symbol: "fan.fill", color: palette.accent2, contributors: fanContributors))
    }
    if motionDetected {
        stats.append(HomeOverviewStat(id: "motion", value: "Active", label: "motion detected", symbol: "figure.walk.motion", color: palette.accent2, contributors: motionContributors))
    }
    if let firstTemperature = temperatures.first {
        let automaticUnit = thermostatTemperatureUnit == "C"
            ? "C"
            : thermostatTemperatureUnit == "F"
                ? "F"
                : (firstTemperature.unit == "C" ? "C" : "F")
        let targetUnit = temperaturePreference.resolvedUnit(reportedUnit: automaticUnit)
        for location in LittleSpudTemperatureRoomLocation.allCases {
            let includedTemperatures = temperatures.filter {
                $0.location == location
            }
            guard !includedTemperatures.isEmpty else { continue }

            let converted = includedTemperatures.map { reading in
                homeConvertTemperature(
                    reading.value,
                    from: reading.unit,
                    to: targetUnit
                )
            }
            let average = converted.reduce(0, +) / Double(converted.count)
            let contributors = temperatures.map { reading in
                let usedValue = homeConvertTemperature(
                    reading.value,
                    from: reading.unit,
                    to: targetUnit
                )
                return HomeOverviewContributor(
                    id: "temperature-\(reading.roomID)",
                    roomName: reading.roomName,
                    sourceName: reading.sourceName,
                    reportedValue: homeTemperatureDisplay(
                        reading.value,
                        unit: reading.unit
                    ),
                    usedValue: homeTemperatureDisplay(
                        usedValue,
                        unit: targetUnit
                    ),
                    temperatureLocation: reading.location,
                    included: reading.location == location
                )
            }
            stats.append(
                HomeOverviewStat(
                    id: "temperature-\(location.rawValue)",
                    value: homeTemperatureDisplay(average, unit: targetUnit),
                    label: location == .indoor ? "inside average" : "outside average",
                    symbol: location == .indoor ? "house.fill" : "sun.max.fill",
                    color: location == .indoor ? palette.green : palette.accent2,
                    contributors: contributors,
                    thermostats: location == .indoor ? thermostatReferences : []
                )
            )
        }
    }
    if !humidityValues.isEmpty {
        let average = humidityValues.map { $0.value }.reduce(0, +) / Double(humidityValues.count)
        let contributors = humidityValues.map { reading in
            let value = "\(Int(reading.value.rounded()))%"
            return HomeOverviewContributor(
                id: "humidity-\(reading.roomID)",
                roomName: reading.roomName,
                sourceName: reading.sourceName,
                reportedValue: value,
                usedValue: value
            )
        }
        stats.append(
            HomeOverviewStat(
                id: "humidity",
                value: "\(Int(average.rounded()))%",
                label: "average humidity",
                symbol: "humidity.fill",
                color: palette.green,
                contributors: contributors
            )
        )
    }
    return stats
}

private func homeMeasurementSourceName(
    _ category: LittleSpudHomeCategory,
    measurement: String
) -> String {
    if category.id == "climate" {
        return "Thermostat"
    }
    let count = max(1, category.count)
    let sensorLabel = "\(count) \(measurement) sensor\(count == 1 ? "" : "s")"
    return count > 1 ? "\(sensorLabel) · room average" : sensorLabel
}

private func homeCategorySourceName(
    _ category: LittleSpudHomeCategory,
    singular: String
) -> String {
    let count = max(1, category.count)
    return "\(count) \(singular)\(count == 1 ? "" : "s")"
}

private struct EmptyChatView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "message.badge.waveform")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(palette.accent2)
            Text("Pocket Tater, ready.")
                .font(AppTheme.font(15))
            Text("Messages from this device arrive at your Spud Hub with your paired identity.")
                .font(AppTheme.font(12))
                .multilineTextAlignment(.center)
                .foregroundStyle(palette.muted)
                .padding(.horizontal, 18)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 54)
    }
}

private struct EmptyNotificationsView: View {
    @Environment(\.taterPalette) private var palette
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "bell.badge")
                .font(AppTheme.font(30))
                .foregroundStyle(palette.accent2)
                .frame(width: 58, height: 58)
                .background(palette.accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 16))
            .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("Tater’s keeping watch.")
                    .font(AppTheme.font(15))
                Text("Alerts will land here in their own tidy stack, separate from chat.")
                    .font(AppTheme.font(12))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(palette.muted)
                    .padding(.horizontal, 12)
            }

            Label("No new alerts", systemImage: "checkmark.circle.fill")
                .font(AppTheme.font(10))
                .foregroundStyle(palette.green)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(palette.green.opacity(0.1), in: Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 34)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(palette.line, lineWidth: 1)
        )
    }
}

private struct MessageBubble: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    let message: LittleSpudMessage
    let completed: Bool

    private var isUser: Bool { message.role == .user }
    private var isSystem: Bool { message.role == .system }
    private var isPending: Bool { message.kind == "pending" }
    private var isStreaming: Bool { message.kind == "streaming" }
    private var hasText: Bool { !message.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 48) }
            VStack(alignment: isUser ? .trailing : .leading, spacing: 7) {
                if isPending {
                    ThinkingBubbleContent(assistantName: model.assistantDisplayName)
                } else if hasText {
                    StreamingMessageText(
                        content: message.content,
                        isStreaming: isStreaming
                    )
                        .font(AppTheme.font(12))
                        .textSelection(.enabled)
                        .foregroundStyle(isUser ? palette.onAccent : palette.text)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 11)
                        .background(background, in: messageShape)
                        .overlay(
                            messageShape
                                .stroke(
                                    completed
                                        ? palette.accent2.opacity(0.95)
                                        : isStreaming
                                            ? palette.accent2.opacity(0.42)
                                            : isUser ? Color.clear : palette.line,
                                    lineWidth: completed ? 2 : 1
                                )
                        )
                        .scaleEffect(completed ? 1.015 : 1)
                        .animation(.spring(response: 0.28, dampingFraction: 0.55), value: completed)
                }
                MediaAttachmentGrid(attachments: mediaAttachments)
            }
            .frame(maxWidth: 360, alignment: isUser ? .trailing : .leading)
            if !isUser { Spacer(minLength: 48) }
        }
        .frame(maxWidth: .infinity)
    }

    private var messageShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: isUser ? 12 : 4,
            bottomLeadingRadius: 12,
            bottomTrailingRadius: isUser ? 4 : 12,
            topTrailingRadius: 12
        )
    }

    private var mediaAttachments: [LittleSpudAttachment] {
        dedupeAttachments(message.attachments + linkedMediaAttachments)
    }

    private var senderLabel: String {
        guard !isUser else { return message.label }
        let label = message.role == .assistant ? model.assistantDisplayName : message.label
        return "\(label) · \(message.createdAt.formatted(date: .omitted, time: .shortened))"
    }

    private var linkedMediaAttachments: [LittleSpudAttachment] {
        guard message.role == .assistant || message.role == .system else { return [] }
        let patterns = [
            #"https?://[^\s<>()]+"#,
            #"\]\((/[^)\s]+)\)"#
        ]
        var matches: [String] = []
        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(message.content.startIndex..<message.content.endIndex, in: message.content)
            for match in regex.matches(in: message.content, range: range) {
                let captureIndex = match.numberOfRanges > 1 ? 1 : 0
                guard let swiftRange = Range(match.range(at: captureIndex), in: message.content) else { continue }
                matches.append(String(message.content[swiftRange]).trimmingCharacters(in: CharacterSet(charactersIn: "),.")))
            }
        }
        return matches.compactMap { mediaAttachment(from: $0) }
    }

    private func mediaAttachment(from value: String) -> LittleSpudAttachment? {
        let lower = value.lowercased()
        let type: String
        if lower.range(of: #"\.(png|jpe?g|gif|webp)(\?|#|$)"#, options: .regularExpression) != nil {
            type = "image/remote"
        } else if lower.range(of: #"\.(mp4|webm|mov)(\?|#|$)"#, options: .regularExpression) != nil {
            type = "video/remote"
        } else if lower.range(of: #"\.(mp3|wav|ogg|m4a)(\?|#|$)"#, options: .regularExpression) != nil {
            type = "audio/remote"
        } else {
            return nil
        }
        let previewURL = spudLinkMediaURL(value)
        guard !previewURL.isEmpty else { return nil }
        return LittleSpudAttachment(
            id: previewURL,
            name: URL(string: value)?.lastPathComponent.isEmpty == false ? URL(string: value)?.lastPathComponent ?? "attachment" : "attachment",
            type: type,
            size: 0,
            previewUrl: previewURL,
            dataUrl: ""
        )
    }

    private func spudLinkMediaURL(_ value: String) -> String {
        let raw = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return "" }
        let absolute = raw.hasPrefix("/") && model.session != nil ? "\(model.session?.hubUrl ?? "")\(raw)" : raw
        guard
            var components = URLComponents(string: absolute),
            let path = components.url?.path,
            isSpudLinkAPIPath(path),
            let token = model.session?.token,
            !token.isEmpty
        else {
            return absolute
        }
        var queryItems = components.queryItems ?? []
        queryItems.removeAll { $0.name == "token" }
        queryItems.append(URLQueryItem(name: "token", value: token))
        components.queryItems = queryItems
        return components.url?.absoluteString ?? absolute
    }

    private func isSpudLinkAPIPath(_ path: String) -> Bool {
        path.hasPrefix("/api/spudlink/") || path.contains("/api/spudlink/")
    }

    private func dedupeAttachments(_ attachments: [LittleSpudAttachment]) -> [LittleSpudAttachment] {
        var seen = Set<String>()
        var result: [LittleSpudAttachment] = []
        for item in attachments {
            let key = [item.id, item.previewUrl, item.dataUrl, item.name, item.type].joined(separator: "|")
            guard !seen.contains(key) else { continue }
            seen.insert(key)
            result.append(item)
        }
        return result
    }

    private var background: Color {
        if isUser { return palette.accent2 }
        if isSystem { return palette.panel }
        if message.kind == "tool_notice" { return palette.panel.opacity(0.82) }
        return palette.panel
    }
}

private struct StreamingMessageText: View {
    @Environment(\.taterPalette) private var palette
    let content: String
    let isStreaming: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cursorVisible = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            Text(content)
            if isStreaming {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(palette.accent2)
                    .frame(width: 5, height: 16)
                    .opacity(reduceMotion || cursorVisible ? 0.95 : 0.2)
                    .accessibilityHidden(true)
            }
        }
        .onAppear {
            animateCursorIfNeeded()
        }
        .onChange(of: isStreaming) { _ in
            animateCursorIfNeeded()
        }
    }

    private func animateCursorIfNeeded() {
        guard isStreaming else {
            cursorVisible = false
            return
        }
        guard !reduceMotion else {
            cursorVisible = true
            return
        }
        cursorVisible = false
        withAnimation(.easeInOut(duration: 0.52).repeatForever(autoreverses: true)) {
            cursorVisible = true
        }
    }
}

private struct NotificationMediaCaption {
    let title: String
    let detail: String
}

private struct MediaAttachmentGrid: View {
    @Environment(\.taterPalette) private var palette
    let attachments: [LittleSpudAttachment]
    var notificationCaption: NotificationMediaCaption? = nil
    @State private var showsAllAttachments = false

    private var compact: Bool { notificationCaption != nil }

    private var visibleAttachments: [LittleSpudAttachment] {
        compact && !showsAllAttachments ? Array(attachments.prefix(1)) : attachments
    }

    var body: some View {
        if !attachments.isEmpty {
            VStack(spacing: 8) {
                ForEach(visibleAttachments) { attachment in
                    MediaAttachmentCard(attachment: attachment, notificationCaption: notificationCaption)
                }
                if compact && attachments.count > 1 {
                    Button {
                        showsAllAttachments.toggle()
                    } label: {
                        Text(showsAllAttachments ? "Show fewer attachments" : "View \(attachments.count - 1) more")
                            .font(AppTheme.font(10))
                            .foregroundStyle(palette.accent2)
                            .frame(maxWidth: .infinity, minHeight: 36, alignment: .leading)
                            .padding(.horizontal, 12)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private enum MediaAttachmentKind: Equatable {
    case image
    case video
    case audio
    case file
}

private func routedSpudLinkMediaURLs(
    _ storedValue: String,
    session: LittleSpudSession?
) -> [URL] {
    let raw = storedValue.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !raw.isEmpty else { return [] }
    guard
        let session,
        let stored = URLComponents(string: raw),
        stored.percentEncodedPath.contains("/api/spudlink/")
    else {
        return URL(string: raw).map { [$0] } ?? []
    }

    let path = stored.percentEncodedPath
    var queryItems = stored.queryItems ?? []
    queryItems.removeAll { $0.name == "token" }
    queryItems.append(URLQueryItem(name: "token", value: session.token))

    var seen = Set<String>()
    var urls: [URL] = []
    for baseValue in [session.hubUrl, session.homeHubUrl, session.awayHubUrl] {
        let base = baseValue.trimmingCharacters(in: CharacterSet(charactersIn: "/").union(.whitespacesAndNewlines))
        guard !base.isEmpty, var candidate = URLComponents(string: "\(base)/\(path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))") else {
            continue
        }
        candidate.queryItems = queryItems
        guard let url = candidate.url, seen.insert(url.absoluteString).inserted else { continue }
        urls.append(url)
    }
    if urls.isEmpty, let fallback = stored.url {
        urls.append(fallback)
    }
    return urls
}

private struct MediaAttachmentCard: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    let attachment: LittleSpudAttachment
    let notificationCaption: NotificationMediaCaption?

    private var remoteURLs: [URL] {
        routedSpudLinkMediaURLs(attachment.previewUrl, session: model.session)
    }

    private var remoteURL: URL? {
        remoteURLs.first
    }

    private var imageFromDataURL: UIImage? {
        guard attachment.dataUrl.hasPrefix("data:"), let comma = attachment.dataUrl.firstIndex(of: ",") else { return nil }
        let payload = String(attachment.dataUrl[attachment.dataUrl.index(after: comma)...])
        guard let data = Data(base64Encoded: payload) else { return nil }
        return UIImage(data: data)
    }

    private var mediaKind: MediaAttachmentKind {
        let lowerType = attachment.type.lowercased()
        if lowerType.hasPrefix("image/") { return .image }
        if lowerType.hasPrefix("video/") { return .video }
        if lowerType.hasPrefix("audio/") { return .audio }
        if attachment.dataUrl.lowercased().hasPrefix("data:video/") { return .video }

        let probes = [attachment.name.lowercased(), attachment.previewUrl.lowercased()]
        if probes.contains(where: { $0.range(of: #"\.(mp4|m4v|webm|mov)(\?|#|$)"#, options: .regularExpression) != nil }) {
            return .video
        }
        if attachment.dataUrl.lowercased().hasPrefix("data:image/") { return .image }
        if attachment.dataUrl.lowercased().hasPrefix("data:audio/") { return .audio }
        if probes.contains(where: { $0.range(of: #"\.(png|jpe?g|gif|webp)(\?|#|$)"#, options: .regularExpression) != nil }) {
            return .image
        }
        if probes.contains(where: { $0.range(of: #"\.(mp3|wav|ogg|m4a|aac|flac)(\?|#|$)"#, options: .regularExpression) != nil }) {
            return .audio
        }
        return .file
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if mediaKind == .image {
                if let notificationCaption {
                    NotificationPhotoPreviewView(urls: remoteURLs, suppliedImage: imageFromDataURL, caption: notificationCaption)
                } else {
                    imageBody
                }
            } else if mediaKind == .video, let notificationCaption {
                NotificationVideoPreviewView(
                    urls: remoteURLs,
                    suppliedSnapshot: imageFromDataURL,
                    expiresAt: attachment.expiresAt,
                    caption: notificationCaption
                )
            } else if mediaKind == .video, let remoteURL {
                InlineVideoPlayerView(url: remoteURL, height: 190)
            } else if mediaKind == .audio, let remoteURL {
                InlineAudioPlayerView(
                    url: remoteURL,
                    title: attachment.displayName,
                    subtitle: [attachment.type, formattedSize].filter { !$0.isEmpty }.joined(separator: " / ")
                )
            } else {
                fileBody
            }
            if mediaKind != .audio && notificationCaption == nil {
                Text(attachment.displayName)
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
        }
        .padding(8)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(palette.line, lineWidth: 1)
        )
    }

    @ViewBuilder
    private var imageBody: some View {
        if let imageFromDataURL {
            Image(uiImage: imageFromDataURL)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else if let remoteURL {
            AsyncImage(url: remoteURL) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFit()
                case .failure:
                    fileBody
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 120)
                @unknown default:
                    EmptyView()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
        } else {
            fileBody
        }
    }

    @ViewBuilder
    private var fileBody: some View {
        if let remoteURL {
            Link(destination: remoteURL) {
                mediaRow
            }
        } else {
            mediaRow
        }
    }

    private var mediaRow: some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .foregroundStyle(palette.accent2)
            VStack(alignment: .leading, spacing: 2) {
                Text(attachment.displayName)
                    .font(AppTheme.font(10))
                    .foregroundStyle(palette.text)
                    .lineLimit(1)
                Text([attachment.type, formattedSize].filter { !$0.isEmpty }.joined(separator: " / "))
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private var iconName: String {
        if attachment.type.hasPrefix("audio/") { return "waveform" }
        if attachment.type.hasPrefix("video/") { return "play.rectangle" }
        return "doc"
    }

    private var formattedSize: String {
        guard attachment.size > 0 else { return "" }
        if attachment.size < 1024 { return "\(attachment.size) B" }
        let kb = Double(attachment.size) / 1024
        if kb < 1024 { return String(format: "%.1f KB", kb) }
        return String(format: "%.1f MB", kb / 1024)
    }
}

private struct NotificationPhotoPreviewView: View {
    @Environment(\.taterPalette) private var palette
    let urls: [URL]
    let suppliedImage: UIImage?
    let caption: NotificationMediaCaption

    private struct PresentedPhoto: Identifiable {
        let id = UUID()
        let image: Image
    }

    @State private var failedURLs = Set<URL>()
    @State private var photo: PresentedPhoto?

    var body: some View {
        Group {
            if let suppliedImage {
                thumbnail(Image(uiImage: suppliedImage))
            } else if let url = urls.first(where: { !failedURLs.contains($0) }) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        thumbnail(image)
                    case .failure:
                        ProgressView().task { _ = failedURLs.insert(url) }
                    default:
                        ProgressView()
                    }
                }
                .id(url)
            } else if !urls.isEmpty {
                Button("Photo unavailable · Retry") { failedURLs.removeAll() }
                    .buttonStyle(.plain)
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.accent2)
            } else {
                Text("Photo unavailable")
                    .font(AppTheme.font(11))
                    .foregroundStyle(palette.muted)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 132)
        .background(.black, in: RoundedRectangle(cornerRadius: 8))
        .fullScreenCover(item: $photo) { photo in
            FullScreenNotificationPhotoView(image: photo.image, caption: caption)
        }
    }

    private func thumbnail(_ image: Image) -> some View {
        Button {
            photo = PresentedPhoto(image: image)
        } label: {
            GeometryReader { geometry in
                image.resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(.black.opacity(0.7), in: Circle())
                    .padding(8)
                    .accessibilityHidden(true)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("View full photo")
    }
}

private struct FullScreenNotificationPhotoView: View {
    let image: Image
    let caption: NotificationMediaCaption
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NotificationZoomViewport(label: "Notification photo") {
            image.resizable().scaledToFit()
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            NotificationMediaHeader(caption: caption, closeLabel: "Close photo") { dismiss() }
        }
        .background { Color.black.ignoresSafeArea() }
    }
}

private struct NotificationMediaHeader: View {
    @Environment(\.taterPalette) private var palette
    let caption: NotificationMediaCaption
    let closeLabel: String
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ViewThatFits(in: .vertical) {
                captionText.fixedSize(horizontal: false, vertical: true)
                ScrollView { captionText }
            }
            .frame(maxWidth: .infinity, maxHeight: 112, alignment: .topLeading)
            .padding(.vertical, 6)

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(.white.opacity(0.12), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(closeLabel)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(palette.panel)
    }

    private var captionText: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(caption.title)
                .font(AppTheme.font(14))
                .foregroundStyle(palette.text)
                .accessibilityAddTraits(.isHeader)
            if !caption.detail.isEmpty {
                Text(caption.detail)
                    .font(AppTheme.font(12))
                    .foregroundStyle(palette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct NotificationVideoPreviewView: View {
    @Environment(\.taterPalette) private var palette
    let urls: [URL]
    let suppliedSnapshot: UIImage?
    let expiresAt: Date?
    let caption: NotificationMediaCaption

    @State private var extractedSnapshot: UIImage?
    @State private var resolvedURL: URL?
    @State private var loadingSnapshot = false
    @State private var showsFullScreenVideo = false

    private var snapshot: UIImage? {
        suppliedSnapshot ?? extractedSnapshot
    }

    private var playbackURLs: [URL] {
        guard let resolvedURL else { return urls }
        return [resolvedURL] + urls.filter { $0 != resolvedURL }
    }

    private var unavailable: Bool {
        urls.isEmpty || expiresAt.map { $0 <= Date() } == true
    }

    var body: some View {
        Button {
            guard !unavailable else { return }
            showsFullScreenVideo = true
        } label: {
            ZStack {
                Color.black

                if let snapshot {
                    GeometryReader { geometry in
                        Image(uiImage: snapshot)
                            .resizable()
                            .scaledToFill()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .clipped()
                    }
                } else if unavailable {
                    VStack(spacing: 7) {
                        Image(systemName: "video.slash")
                            .font(AppTheme.font(28))
                        Text("Video unavailable or expired")
                            .font(AppTheme.font(10))
                    }
                    .foregroundStyle(.white.opacity(0.82))
                } else if loadingSnapshot {
                    ProgressView()
                        .tint(.white)
                        .offset(y: 42)
                }

                if !unavailable {
                    Image(systemName: "play.circle.fill")
                        .font(AppTheme.font(44))
                        .foregroundStyle(palette.accent2)
                        .shadow(color: .black.opacity(0.65), radius: 5)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 132)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .disabled(unavailable)
        .accessibilityLabel(unavailable ? "Video unavailable or expired" : "Play video clip")
        .task(id: urls) {
            await loadSnapshotIfNeeded()
        }
        .fullScreenCover(isPresented: $showsFullScreenVideo) {
            FullScreenNotificationVideoView(urls: playbackURLs, expiresAt: expiresAt, caption: caption)
        }
    }

    private func loadSnapshotIfNeeded() async {
        resolvedURL = nil
        extractedSnapshot = nil
        guard !unavailable, suppliedSnapshot == nil else { return }
        loadingSnapshot = true
        defer { loadingSnapshot = false }
        for url in urls {
            guard !Task.isCancelled else { return }
            let asset = AVURLAsset(url: url)
            do {
                guard try await asset.load(.isPlayable) else { continue }
                resolvedURL = url
                let image = await Task.detached(priority: .utility) {
                    let generator = AVAssetImageGenerator(asset: asset)
                    generator.appliesPreferredTrackTransform = true
                    generator.maximumSize = CGSize(width: 1280, height: 1280)
                    guard let cgImage = try? generator.copyCGImage(at: .zero, actualTime: nil) else {
                        return nil as UIImage?
                    }
                    return UIImage(cgImage: cgImage)
                }.value
                guard !Task.isCancelled else { return }
                if let image {
                    extractedSnapshot = image
                    return
                }
            } catch {
                continue
            }
        }
    }
}

private struct FullScreenNotificationVideoView: View {
    let urls: [URL]
    let expiresAt: Date?
    let caption: NotificationMediaCaption

    @Environment(\.dismiss) private var dismiss
    @State private var player: AVPlayer?
    @State private var playingURL: URL?
    @State private var failedURLs = Set<URL>()
    @State private var unavailable = false
    @State private var retryNonce = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let player {
                ZoomableNotificationVideo(player: player) {
                    if let playingURL { failedURLs.insert(playingURL) }
                    retryNonce += 1
                }
                .id(ObjectIdentifier(player))
            } else if unavailable {
                VStack(spacing: 12) {
                    Image(systemName: "video.slash")
                        .font(AppTheme.font(38))
                    Text("Video unavailable or expired")
                        .font(AppTheme.font(15))
                    Button("Retry") {
                        failedURLs.removeAll()
                        retryNonce += 1
                    }
                    .buttonStyle(.borderedProminent)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            NotificationMediaHeader(caption: caption, closeLabel: "Close video") { dismiss() }
        }
        .task(id: retryNonce) {
            await startPlayback()
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
    }

    private func startPlayback() async {
        player?.pause()
        player = nil
        playingURL = nil
        unavailable = false
        if let expiresAt, expiresAt <= Date() {
            unavailable = true
            return
        }
        for url in urls where !failedURLs.contains(url) {
            guard !Task.isCancelled else { return }
            let asset = AVURLAsset(url: url)
            do {
                guard try await asset.load(.isPlayable) else { continue }
                guard !Task.isCancelled else { return }
                let nextPlayer = AVPlayer(playerItem: AVPlayerItem(asset: asset))
                playingURL = url
                player = nextPlayer
                nextPlayer.play()
                return
            } catch {
                continue
            }
        }
        unavailable = true
    }
}

private struct InlineVideoPlayerView: View {
    let url: URL
    var height: CGFloat = 190
    @State private var player: AVPlayer?

    var body: some View {
        Group {
            if let player {
                VideoPlayer(player: player)
            } else {
                ProgressView()
                .frame(maxWidth: .infinity, minHeight: height)
            }
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .onAppear {
            configurePlayer()
        }
        .onDisappear {
            player?.pause()
        }
        .onChange(of: url) { _ in
            player?.pause()
            player = nil
            configurePlayer()
        }
    }

    private func configurePlayer() {
        guard player == nil else { return }
        player = AVPlayer(url: url)
    }
}

private struct InlineAudioPlayerView: View {
    @Environment(\.taterPalette) private var palette
    let url: URL
    let title: String
    let subtitle: String

    @State private var player: AVPlayer?
    @State private var timeObserver: Any?
    @State private var finishObserver: NSObjectProtocol?
    @State private var isPlaying = false

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    togglePlayback()
                } label: {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 16, weight: .bold))
                        .frame(width: 38, height: 38)
                        .foregroundStyle(palette.background)
                        .background(palette.accent2, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isPlaying ? "Pause audio" : "Play audio")

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppTheme.font(10))
                        .foregroundStyle(palette.text)
                        .lineLimit(1)
                    Text(subtitle.isEmpty ? "Audio" : subtitle)
                        .font(AppTheme.font(9))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)
            }

            AudioWaveformView(active: isPlaying)
        }
        .padding(10)
        .background(palette.panel, in: RoundedRectangle(cornerRadius: 8))
        .onAppear {
            configurePlayer()
        }
        .onDisappear {
            cleanupPlayer()
        }
        .onChange(of: url) { _ in
            cleanupPlayer()
            configurePlayer()
        }
    }

    private func togglePlayback() {
        configurePlayer()
        guard let player else { return }
        if isPlaying {
            player.pause()
            isPlaying = false
            return
        }

        isPlaying = true
        let selectedPlayer = player
        Task { @MainActor in
            do {
                try await LittleSpudAudioSessionCoordinator.shared.activate(.inlinePlayback)
                guard self.player === selectedPlayer, isPlaying else { return }
                selectedPlayer.play()
            } catch {
                guard self.player === selectedPlayer else { return }
                isPlaying = false
            }
        }
    }

    private func configurePlayer() {
        guard player == nil else { return }
        let item = AVPlayerItem(url: url)
        let nextPlayer = AVPlayer(playerItem: item)
        player = nextPlayer
        addTimeObserver(to: nextPlayer)
        finishObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            isPlaying = false
            nextPlayer.seek(to: .zero)
        }
    }

    private func addTimeObserver(to player: AVPlayer) {
        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { _ in
            isPlaying = player.timeControlStatus == .playing
        }
    }

    private func cleanupPlayer() {
        if let timeObserver, let player {
            player.removeTimeObserver(timeObserver)
        }
        if let finishObserver {
            NotificationCenter.default.removeObserver(finishObserver)
        }
        player?.pause()
        player = nil
        timeObserver = nil
        finishObserver = nil
        isPlaying = false
    }

}

private struct AudioWaveformView: View {
    @Environment(\.taterPalette) private var palette
    let active: Bool
    @State private var animate = false

    private let heights: [CGFloat] = [7, 15, 10, 22, 13, 18, 8, 20, 12, 16, 9, 19, 11, 15]

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .fill((active ? palette.accent2 : palette.muted).opacity(active ? 0.95 : 0.42))
                    .frame(
                        width: 3,
                        height: active ? (animate ? heights[index] : max(5, heights[heights.count - 1 - index] * 0.55)) : 5
                    )
                    .animation(
                        active
                            ? .easeInOut(duration: 0.42)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.035)
                            : .easeOut(duration: 0.16),
                        value: animate
                    )
            }
        }
        .frame(maxWidth: .infinity, minHeight: 24, alignment: .leading)
        .onAppear {
            animate = active
        }
        .onChange(of: active) { playing in
            animate = playing
        }
    }
}

private struct TypingBubble: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(model.assistantDisplayName)
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
                ThinkingBubbleContent(assistantName: model.assistantDisplayName)
            }
            .frame(maxWidth: 360, alignment: .leading)
            Spacer(minLength: 48)
        }
    }
}

private struct ThinkingBubbleContent: View {
    @Environment(\.taterPalette) private var palette
    let assistantName: String
    @State private var animate = false

    var body: some View {
        HStack(spacing: 8) {
            Text("\(assistantName) is thinking")
                .font(AppTheme.font(13))
            HStack(spacing: 4) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(palette.accent2)
                        .frame(width: 5, height: 5)
                        .opacity(animate ? 1 : 0.35)
                        .animation(
                            .easeInOut(duration: 0.55)
                                .repeatForever()
                                .delay(Double(index) * 0.12),
                            value: animate
                        )
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 8))
        .onAppear { animate = true }
    }
}

private struct Composer: View {
    @Environment(\.taterPalette) private var palette
    @EnvironmentObject private var model: LittleSpudViewModel
    var focused: FocusState<Bool>.Binding
    @State private var showAttachmentOptions = false
    @State private var showPhotoLibrary = false
    @State private var showCamera = false
    @State private var selectedPhotoItem: PhotosPickerItem?

    var body: some View {
        VStack(spacing: 8) {
            if !model.speechStatus.isEmpty {
                StatusLine(text: model.speechStatus, kind: model.speechStatus == "No speech recognized." ? "" : "ok")
                    .padding(.horizontal, 4)
            }
            if !model.pendingAttachments.isEmpty {
                PendingAttachmentStrip(attachments: model.pendingAttachments) { id in
                    model.removePendingAttachment(id: id)
                }
            }
            HStack(alignment: .center, spacing: 7) {
                Button {
                    focused.wrappedValue = false
                    showAttachmentOptions = true
                } label: {
                    Image(systemName: model.pendingAttachments.isEmpty ? "plus" : "photo.on.rectangle.angled")
                        .font(.system(size: 18, weight: .bold))
                        .frame(width: 38, height: 38)
                        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .foregroundStyle(palette.muted)
                .disabled(model.session == nil)
                .accessibilityLabel("Attach image")

                TextField("Message \(model.assistantDisplayName)", text: $model.draft, axis: .vertical)
                    .focused(focused)
                    .font(AppTheme.font(12))
                    .lineLimit(1...5)
                    .textInputAutocapitalization(.sentences)
                    .autocorrectionDisabled(false)
                    .padding(.horizontal, 2)
                    .padding(.vertical, 8)

                Button {
                    if model.canSend {
                        focused.wrappedValue = false
                        model.sendMessage()
                    } else {
                        model.toggleVoiceInput()
                    }
                } label: {
                    Image(systemName: model.canSend ? "arrow.up" : model.isVoiceSubmitting ? "waveform" : model.isVoiceRecording ? "mic.fill" : "mic")
                        .font(AppTheme.font(16))
                        .frame(width: 38, height: 38)
                        .foregroundStyle(palette.onAccent)
                        .background(palette.accent2, in: RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .disabled(!model.canSend && !model.canUseVoiceInput)
            }
            .padding(8)
            .background(palette.panel, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.line, lineWidth: 1))
        }
        .confirmationDialog("Attach image", isPresented: $showAttachmentOptions, titleVisibility: .visible) {
            Button("Choose Photo") {
                showPhotoLibrary = true
            }
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Take Photo") {
                    showCamera = true
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .photosPicker(isPresented: $showPhotoLibrary, selection: $selectedPhotoItem, matching: .images)
        .onChange(of: selectedPhotoItem) { item in
            loadSelectedPhoto(item)
        }
        .sheet(isPresented: $showCamera) {
            CameraCaptureSheet { image in
                if let image {
                    model.addImageAttachment(image, suggestedName: "little-spud-camera.jpg")
                }
                showCamera = false
            }
            .ignoresSafeArea()
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(palette.background)
    }

    private func loadSelectedPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            do {
                guard let data = try await item.loadTransferable(type: Data.self), let image = UIImage(data: data) else {
                    await MainActor.run {
                        model.speechStatus = "Image could not be attached."
                        selectedPhotoItem = nil
                    }
                    return
                }
                await MainActor.run {
                    model.addImageAttachment(image, suggestedName: "little-spud-photo.jpg")
                    selectedPhotoItem = nil
                }
            } catch {
                await MainActor.run {
                    model.speechStatus = "Image could not be attached."
                    selectedPhotoItem = nil
                }
            }
        }
    }
}

private struct PendingAttachmentStrip: View {
    let attachments: [LittleSpudAttachment]
    let onRemove: (String) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(attachments) { attachment in
                    PendingAttachmentChip(attachment: attachment) {
                        onRemove(attachment.id)
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

private struct PendingAttachmentChip: View {
    @Environment(\.taterPalette) private var palette
    let attachment: LittleSpudAttachment
    let onRemove: () -> Void

    private var image: UIImage? {
        guard attachment.dataUrl.hasPrefix("data:"), let comma = attachment.dataUrl.firstIndex(of: ",") else { return nil }
        let payload = String(attachment.dataUrl[attachment.dataUrl.index(after: comma)...])
        guard let data = Data(base64Encoded: payload) else { return nil }
        return UIImage(data: data)
    }

    var body: some View {
        HStack(spacing: 8) {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "photo")
                        .font(AppTheme.font(16))
                        .foregroundStyle(palette.accent2)
                }
            }
            .frame(width: 42, height: 42)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 1) {
                Text(attachment.displayName)
                    .font(AppTheme.font(10))
                    .lineLimit(1)
                Text(formattedSize)
                    .font(AppTheme.font(9))
                    .foregroundStyle(palette.muted)
            }
            .frame(maxWidth: 150, alignment: .leading)

            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .frame(width: 24, height: 24)
            }
            .buttonStyle(PlainButtonStyle())
            .foregroundStyle(palette.text)
            .background(Color.white.opacity(0.08), in: Circle())
            .accessibilityLabel("Remove attachment")
        }
        .padding(6)
        .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(palette.line, lineWidth: 1)
        )
    }

    private var formattedSize: String {
        if attachment.size < 1024 { return "\(attachment.size) B" }
        let kb = Double(attachment.size) / 1024
        if kb < 1024 { return String(format: "%.1f KB", kb) }
        return String(format: "%.1f MB", kb / 1024)
    }
}

private struct CameraCaptureSheet: UIViewControllerRepresentable {
    let onComplete: (UIImage?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onComplete: onComplete)
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let onComplete: (UIImage?) -> Void

        init(onComplete: @escaping (UIImage?) -> Void) {
            self.onComplete = onComplete
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onComplete(nil)
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            onComplete(info[.originalImage] as? UIImage)
        }
    }
}

private struct FieldRow: View {
    @Environment(\.taterPalette) private var palette
    let title: String
    @Binding var text: String
    let placeholder: String
    var keyboard: UIKeyboardType = .default
    var axis: Axis = .horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title)
                .font(AppTheme.font(10))
                .foregroundStyle(palette.muted)
            TextField(placeholder, text: $text, axis: axis)
                .keyboardType(keyboard)
                .textInputAutocapitalization(keyboard == .URL ? .never : .words)
                .autocorrectionDisabled(keyboard == .URL)
                .lineLimit(axis == .vertical ? 2...5 : 1...1)
                .padding(.horizontal, 13)
                .padding(.vertical, 12)
                .background(palette.panelRaised, in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(palette.line, lineWidth: 1)
                )
        }
    }
}

private struct StatusLine: View {
    @Environment(\.taterPalette) private var palette
    let text: String
    let kind: String

    var body: some View {
        Text(text)
            .font(AppTheme.font(10))
            .foregroundStyle(kind == "error" ? palette.danger : kind == "ok" ? palette.green : palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.taterPalette) private var palette
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.font(12))
            .foregroundStyle(palette.onAccent)
            .padding(.horizontal, 16)
            .frame(height: 40)
            .background(palette.accent2.opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 9))
    }
}

private struct SecondaryIconButtonStyle: ButtonStyle {
    @Environment(\.taterPalette) private var palette
    var active = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.font(17))
            .foregroundStyle(active ? palette.background : palette.muted)
            .background((active ? palette.accent2 : palette.panel).opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 11))
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(palette.line, lineWidth: 1))
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.taterPalette) private var palette
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.font(12))
            .foregroundStyle(palette.text)
            .padding(.horizontal, 16)
            .frame(height: 40)
            .background(palette.panelRaised.opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(palette.line, lineWidth: 1)
            )
    }
}

private struct SendButtonStyle: ButtonStyle {
    @Environment(\.taterPalette) private var palette
    let enabled: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(enabled ? palette.onAccent : palette.muted)
            .background((enabled ? palette.accent : palette.panelRaised).opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 10))
    }
}
