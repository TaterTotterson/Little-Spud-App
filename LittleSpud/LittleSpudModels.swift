import Foundation
import SwiftUI

enum AppTheme {
    static func font(_ size: CGFloat) -> Font {
        .custom("TrebuchetMS", size: size)
    }
}

enum TaterTheme: String, CaseIterable, Identifiable {
    case tater, light = "tater-light", blueberry, mint, grape, strawberry
    var id: String { rawValue }
    var title: String { self == .light ? "Tater Light" : rawValue.capitalized }
    var isLight: Bool { self == .light }
    var palette: TaterPalette {
        switch self {
        case .tater: return .init(background: 0x111213, soft: 0x151617, panel: 0x1A1B1D, raised: 0x202225, strong: 0x26292D, line: 0x2A2C30, text: 0xF1EEE8, muted: 0xA8A096, accent: 0xD65A1F, highlight: 0xF08345)
        case .light: return .init(background: 0xF5F3EF, soft: 0xEEECE7, panel: 0xFFFFFF, raised: 0xF7F6F3, strong: 0xEEECE7, line: 0xDDD8D0, text: 0x292622, muted: 0x6D665D, accent: 0xAE4316, highlight: 0xAE4316, green: 0x277348, danger: 0xB93445, onAccent: 0xFFFFFF, isLight: true)
        case .blueberry: return .init(background: 0x0B1019, soft: 0x101824, panel: 0x151D29, raised: 0x1B2635, strong: 0x223246, line: 0x29394E, text: 0xEDF5FF, muted: 0x9CABBF, accent: 0x4285F4, highlight: 0x70B7FF, onAccent: 0x0B1019)
        case .mint: return .init(background: 0x0A1210, soft: 0x101B18, panel: 0x14201C, raised: 0x182923, strong: 0x20352E, line: 0x29443A, text: 0xEDF8F4, muted: 0x97AAA3, accent: 0x32B58D, highlight: 0x67D6B1, onAccent: 0x0A1210)
        case .grape: return .init(background: 0x120E19, soft: 0x1A1423, panel: 0x21192C, raised: 0x292036, strong: 0x352944, line: 0x47385A, text: 0xF6F0FF, muted: 0xAEA0BD, accent: 0x9B6CF4, highlight: 0xC18AFF, onAccent: 0x120E19)
        case .strawberry: return .init(background: 0x160E13, soft: 0x21151C, panel: 0x281A22, raised: 0x30202A, strong: 0x3E2935, line: 0x533746, text: 0xFFF1F6, muted: 0xB8A0AA, accent: 0xE75F91, highlight: 0xFF8FB6, onAccent: 0x160E13)
        }
    }
}

struct TaterPalette: Equatable {
    let background, backgroundSoft, panel, panelRaised, panelStrong, line, text, muted, accent, accent2, green, danger, onAccent: Color
    let isLight: Bool

    init(background: UInt32, soft: UInt32, panel: UInt32, raised: UInt32, strong: UInt32, line: UInt32,
         text: UInt32, muted: UInt32, accent: UInt32, highlight: UInt32, green: UInt32 = 0x4FD18C,
         danger: UInt32 = 0xFF5C5C, onAccent: UInt32 = 0x211207, isLight: Bool = false) {
        func rgb(_ hex: UInt32) -> Color {
            Color(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
        }
        self.background = rgb(background); backgroundSoft = rgb(soft); self.panel = rgb(panel)
        panelRaised = rgb(raised); panelStrong = rgb(strong); self.line = rgb(line)
        self.text = rgb(text); self.muted = rgb(muted); self.accent = rgb(accent); accent2 = rgb(highlight)
        self.green = rgb(green); self.danger = rgb(danger); self.onAccent = rgb(onAccent); self.isLight = isLight
    }
}

private struct TaterPaletteKey: EnvironmentKey {
    static let defaultValue = TaterTheme.tater.palette
}

extension EnvironmentValues {
    var taterPalette: TaterPalette {
        get { self[TaterPaletteKey.self] }
        set { self[TaterPaletteKey.self] = newValue }
    }
}

enum LittleSpudRole: String, Codable {
    case user
    case assistant
    case system
}

enum LittleSpudConnectionRoute: String, Codable {
    case home
    case away
    case unknown
}

enum LittleSpudLane: String, Codable {
    case notifications
    case chat
    case home
    case music
    case satChat
    case cameras
    case settings
}

struct LittleSpudSatChatParticipant: Identifiable, Equatable {
    var id: String
    var name: String
    var room: String
    var board: String
    var audio: Bool
    var video: Bool
    var busy: Bool
}

struct LittleSpudSatChatCall: Equatable {
    var id: String
    var state: String
    var mode: String
    var callerName: String
    var targetName: String
}

struct LittleSpudSatChatSnapshot: Equatable {
    var participants: [LittleSpudSatChatParticipant]
    var call: LittleSpudSatChatCall?

    static let empty = LittleSpudSatChatSnapshot(participants: [], call: nil)
}

enum LittleSpudTemperatureUnitPreference: String, CaseIterable, Identifiable {
    case automatic
    case fahrenheit
    case celsius

    var id: String { rawValue }

    var title: String {
        switch self {
        case .automatic:
            return "Auto"
        case .fahrenheit:
            return "°F"
        case .celsius:
            return "°C"
        }
    }

    var description: String {
        switch self {
        case .automatic:
            return "Use the thermostat's unit when available."
        case .fahrenheit:
            return "Show temperatures in Fahrenheit."
        case .celsius:
            return "Show temperatures in Celsius."
        }
    }

    func resolvedUnit(reportedUnit: String) -> String {
        switch self {
        case .automatic:
            return reportedUnit.uppercased() == "C" ? "C" : "F"
        case .fahrenheit:
            return "F"
        case .celsius:
            return "C"
        }
    }
}

enum LittleSpudTemperatureRoomLocation: String, CaseIterable, Identifiable {
    case indoor
    case outdoor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .indoor:
            return "Inside"
        case .outdoor:
            return "Outside"
        }
    }
}

struct LittleSpudSession: Codable, Equatable {
    var hubUrl: String
    var homeHubUrl: String
    var awayHubUrl: String
    var activeRoute: LittleSpudConnectionRoute
    var token: String
    var userName: String
    var deviceName: String
    var nodeName: String
    var hubName: String
    var hubMode: String
    var assistantName: String
    var toolsEnabled: Bool?
    var pairedAt: Date
    var lastSeenAt: Date

    var displayNodeName: String {
        nodeName.isEmpty ? "\(userName) on \(deviceName)" : nodeName
    }

    var displayRoute: LittleSpudConnectionRoute {
        activeRoute == .unknown ? route(for: hubUrl) : activeRoute
    }

    var isDemo: Bool {
        hubUrl == "demo://little-spud" || token == "little-spud-demo-token"
    }

    func route(for url: String) -> LittleSpudConnectionRoute {
        let clean = url.trimmingCharacters(in: CharacterSet(charactersIn: "/").union(.whitespacesAndNewlines))
        if !homeHubUrl.isEmpty && clean == homeHubUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/").union(.whitespacesAndNewlines)) {
            return .home
        }
        if !awayHubUrl.isEmpty && clean == awayHubUrl.trimmingCharacters(in: CharacterSet(charactersIn: "/").union(.whitespacesAndNewlines)) {
            return .away
        }
        return .unknown
    }

    init(
        hubUrl: String,
        homeHubUrl: String = "",
        awayHubUrl: String = "",
        activeRoute: LittleSpudConnectionRoute = .unknown,
        token: String,
        userName: String,
        deviceName: String,
        nodeName: String,
        hubName: String,
        hubMode: String,
        assistantName: String = "Tater",
        toolsEnabled: Bool?,
        pairedAt: Date,
        lastSeenAt: Date
    ) {
        self.hubUrl = hubUrl
        self.homeHubUrl = homeHubUrl
        self.awayHubUrl = awayHubUrl
        self.activeRoute = activeRoute
        self.token = token
        self.userName = userName
        self.deviceName = deviceName
        self.nodeName = nodeName
        self.hubName = hubName
        self.hubMode = hubMode
        self.assistantName = assistantName
        self.toolsEnabled = toolsEnabled
        self.pairedAt = pairedAt
        self.lastSeenAt = lastSeenAt
    }

    enum CodingKeys: String, CodingKey {
        case hubUrl
        case homeHubUrl
        case awayHubUrl
        case activeRoute
        case token
        case userName
        case deviceName
        case nodeName
        case hubName
        case hubMode
        case assistantName
        case toolsEnabled
        case pairedAt
        case lastSeenAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        hubUrl = try container.decode(String.self, forKey: .hubUrl)
        homeHubUrl = try container.decodeIfPresent(String.self, forKey: .homeHubUrl) ?? ""
        awayHubUrl = try container.decodeIfPresent(String.self, forKey: .awayHubUrl) ?? ""
        activeRoute = try container.decodeIfPresent(LittleSpudConnectionRoute.self, forKey: .activeRoute) ?? .unknown
        token = try container.decode(String.self, forKey: .token)
        userName = try container.decode(String.self, forKey: .userName)
        deviceName = try container.decode(String.self, forKey: .deviceName)
        nodeName = try container.decode(String.self, forKey: .nodeName)
        hubName = try container.decode(String.self, forKey: .hubName)
        hubMode = try container.decode(String.self, forKey: .hubMode)
        assistantName = try container.decodeIfPresent(String.self, forKey: .assistantName) ?? "Tater"
        toolsEnabled = try container.decodeIfPresent(Bool.self, forKey: .toolsEnabled)
        pairedAt = try container.decode(Date.self, forKey: .pairedAt)
        lastSeenAt = try container.decode(Date.self, forKey: .lastSeenAt)

        if homeHubUrl.isEmpty && awayHubUrl.isEmpty {
            homeHubUrl = hubUrl
            activeRoute = .home
        } else if activeRoute == .unknown {
            activeRoute = route(for: hubUrl)
        }
    }
}

struct LittleSpudAttachment: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var type: String
    var size: Int
    var previewUrl: String
    var dataUrl: String
    var expiresAt: Date? = nil

    var displayName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "attachment" : name
    }
}

struct LittleSpudMessage: Codable, Identifiable, Equatable {
    var id: String
    var role: LittleSpudRole
    var content: String
    var createdAt: Date
    var kind: String?
    var attachments: [LittleSpudAttachment]
    var notificationTitle: String?
    var notificationBody: String?
    var notificationPriority: String?
    var notificationSource: String?
    var notificationSourceEventID: String?
    var notificationUnread: Bool

    init(
        id: String,
        role: LittleSpudRole,
        content: String,
        createdAt: Date,
        kind: String?,
        attachments: [LittleSpudAttachment] = [],
        notificationTitle: String? = nil,
        notificationBody: String? = nil,
        notificationPriority: String? = nil,
        notificationSource: String? = nil,
        notificationSourceEventID: String? = nil,
        notificationUnread: Bool = false
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.createdAt = createdAt
        self.kind = kind
        self.attachments = attachments
        self.notificationTitle = notificationTitle
        self.notificationBody = notificationBody
        self.notificationPriority = notificationPriority
        self.notificationSource = notificationSource
        self.notificationSourceEventID = notificationSourceEventID
        self.notificationUnread = notificationUnread
    }

    enum CodingKeys: String, CodingKey {
        case id
        case role
        case content
        case createdAt
        case kind
        case attachments
        case notificationTitle
        case notificationBody
        case notificationPriority
        case notificationSource
        case notificationSourceEventID
        case notificationUnread
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        role = try container.decode(LittleSpudRole.self, forKey: .role)
        content = try container.decode(String.self, forKey: .content)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        kind = try container.decodeIfPresent(String.self, forKey: .kind)
        attachments = try container.decodeIfPresent([LittleSpudAttachment].self, forKey: .attachments) ?? []
        notificationTitle = try container.decodeIfPresent(String.self, forKey: .notificationTitle)
        notificationBody = try container.decodeIfPresent(String.self, forKey: .notificationBody)
        notificationPriority = try container.decodeIfPresent(String.self, forKey: .notificationPriority)
        notificationSource = try container.decodeIfPresent(String.self, forKey: .notificationSource)
        notificationSourceEventID = try container.decodeIfPresent(String.self, forKey: .notificationSourceEventID)
        notificationUnread = try container.decodeIfPresent(Bool.self, forKey: .notificationUnread) ?? false
    }

    var awarenessEventID: String? {
        let explicitSource = notificationSource?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
        let explicitID = notificationSourceEventID?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if explicitSource == "awareness_core", !explicitID.isEmpty {
            return explicitID
        }
        for attachment in attachments {
            let name = attachment.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.lowercased().hasPrefix("awareness-") else { continue }
            let stem = (name as NSString).deletingPathExtension
            let candidate = String(stem.dropFirst("awareness-".count))
            if candidate.count >= 8, !["camera", "doorbell"].contains(candidate.lowercased()) {
                return candidate
            }
        }
        return nil
    }

    var notificationDisplayBody: String {
        notificationBodyParts.body
    }

    var notificationFaceIDSummary: String? {
        let summary = notificationBodyParts.faceID
        return summary.isEmpty ? nil : summary
    }

    private var notificationBodyParts: (body: String, faceID: String) {
        let explicitBody = notificationBody?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let rawBody: String
        if !explicitBody.isEmpty {
            rawBody = explicitBody
        } else if let divider = content.range(of: "\n\n") {
            rawBody = String(content[divider.upperBound...])
        } else {
            rawBody = content
        }
        var bodyLines: [String] = []
        var faceSummary = ""
        for line in rawBody.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.lowercased().hasPrefix("face id:") {
                faceSummary = String(trimmed.dropFirst("Face ID:".count))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "."))
            } else {
                bodyLines.append(line)
            }
        }
        let body = bodyLines
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return (body, faceSummary)
    }

    var label: String {
        switch role {
        case .user:
            return "You"
        case .assistant:
            return kind == "tool_notice" ? "Tater" : "Tater"
        case .system:
            return "Tater"
        }
    }
}

enum LittleSpudNotificationInbox {
    static func retainingRecent(_ notifications: [LittleSpudMessage]) -> [LittleSpudMessage] {
        let sorted = notifications.sorted {
            if $0.createdAt == $1.createdAt { return $0.id < $1.id }
            return $0.createdAt < $1.createdAt
        }
        return Array(sorted.suffix(120))
    }

    static func admitting(_ notification: LittleSpudMessage, into inbox: [LittleSpudMessage]) -> [LittleSpudMessage]? {
        guard !inbox.contains(where: {
            $0.id == notification.id || ($0.kind == "notification" && $0.content == notification.content)
        }) else { return nil }
        let retained = retainingRecent(inbox + [notification])
        // A stale delivery can be older than every retained row. Don't count or publish it.
        return retained.contains(where: { $0.id == notification.id }) ? retained : nil
    }

    static func markingRead(_ inbox: [LittleSpudMessage]) -> [LittleSpudMessage] {
        inbox.map { notification in
            var read = notification
            read.notificationUnread = false
            return read
        }
    }
}

struct PairingInput {
    var hubUrl: String
    var homeHubUrl: String
    var awayHubUrl: String
    var pairUrl: String
    var pairUrls: [String]
    var pairingCode: String
}

struct HubHistoryMessage {
    var id: String
    var role: LittleSpudRole
    var content: String
    var createdAt: Date
    var kind: String?
    var attachments: [LittleSpudAttachment] = []
}

struct HubActiveRun {
    var id: String
    var status: String
    var phase: String
    var text: String
    var startedAt: Date
    var updatedAt: Date
}

struct HubSyncState {
    var messages: [HubHistoryMessage]
    var activeRuns: [HubActiveRun]
    var assistantName: String
}

struct HubNotification {
    var id: String
    var title: String
    var message: String
    var createdAt: Date
    var priority: String
    var attachments: [LittleSpudAttachment] = []
    var source: String = ""
    var sourceEventID: String = ""

    var content: String {
        if !title.isEmpty && !message.isEmpty {
            return "\(title)\n\n\(message)"
        }
        return title.isEmpty ? message : title
    }
}

struct LittleSpudHomeSnapshot: Equatable {
    var rooms: [LittleSpudHomeRoom]
    var generatedAt: Date
    var brief: LittleSpudHomeBrief? = nil
    var cacheAgeSeconds: Double = 0

    static let empty = LittleSpudHomeSnapshot(rooms: [], generatedAt: .distantPast)

    var readingsUpdatedAt: Date {
        generatedAt.addingTimeInterval(-cacheAgeSeconds)
    }
}

struct LittleSpudHomeBrief: Equatable {
    var text: String
    var updatedAt: Date?
    var sections: [LittleSpudHomeBriefSection]
}

struct LittleSpudHomeBriefSection: Identifiable, Equatable {
    var id: String
    var title: String
    var text: String
}

struct LittleSpudHomeRoom: Identifiable, Equatable {
    var id: String
    var name: String
    var deviceCount: Int
    var summary: [String]
    var categories: [LittleSpudHomeCategory]

    var sensors: [LittleSpudHomeCategory] {
        categories.filter { $0.readOnly && $0.id != "camera" }
    }

    var controls: [LittleSpudHomeCategory] {
        categories.filter { !$0.readOnly }
    }

    var cameras: LittleSpudHomeCategory? {
        categories.first { $0.id == "camera" }
    }
}

struct LittleSpudCameraPreview: Identifiable, Equatable {
    var id: String
    var label: String
}

struct LittleSpudLightColor: Equatable {
    let red: Int
    let green: Int
    let blue: Int

    var channels: [Int] { [red, green, blue] }
}

extension LittleSpudLightColor {
    init?(channels: [Int]) {
        guard channels.count == 3, channels.allSatisfy({ (0...255).contains($0) }),
              channels.contains(where: { $0 > 0 }) else { return nil }
        self.init(red: channels[0], green: channels[1], blue: channels[2])
    }
}

struct LittleSpudHomeCategory: Identifiable, Equatable {
    var id: String
    var name: String
    var count: Int
    var state: String
    var summary: String
    var controlType: String
    var availableActions: [String]
    var controllable: Bool
    var readOnly: Bool
    var supportsBrightness: Bool
    var brightness: Double?
    var onCount: Int? = nil
    var openCount: Int? = nil
    var currentTemperature: Double? = nil
    var targetTemperature: Double? = nil
    var temperatureUnit: String = "F"
    var hvacMode: String = ""
    var availableHVACModes: [String] = []
    var minimumTemperature: Double? = nil
    var maximumTemperature: Double? = nil
    var temperatureStep: Double? = nil
    var cameraPreviews: [LittleSpudCameraPreview] = []
    var colorLightCount: Int = 0
    var rgbColor: LittleSpudLightColor? = nil
    var whiteLightCount: Int = 0
    var minColorTempKelvin: Int = 2700
    var maxColorTempKelvin: Int = 6500
    var colorTempKelvin: Int? = nil

    func supports(_ action: String) -> Bool {
        availableActions.contains(action)
    }
}

struct LittleSpudMusicProvider: Identifiable, Equatable {
    var id: String
    var label: String
    var connected: Bool
    var active: Bool
    var localPlayback: Bool
}

struct LittleSpudMusicTrack: Identifiable, Equatable {
    var id: String
    var title: String
    var artist: String
    var albumArtist: String
    var album: String
    var genre: String
    var durationSeconds: Double
    var durationDisplay: String
    var provider: String
    var artworkURL: String

    var displayArtist: String {
        artist.isEmpty ? albumArtist : artist
    }

    var subtitle: String {
        [displayArtist, album]
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .joined(separator: " · ")
    }

    /// A stable identity shared by every song on an album. Tracks without
    /// album metadata deliberately fall back to their artwork URL or track ID.
    var artworkCacheKey: String {
        let cleanAlbum = Self.normalizeArtworkIdentity(album)
        if !cleanAlbum.isEmpty {
            let cleanProvider = Self.normalizeArtworkIdentity(provider)
            let cleanArtist = Self.normalizeArtworkIdentity(
                albumArtist.isEmpty ? displayArtist : albumArtist
            )
            return "album:\(cleanProvider):\(cleanArtist):\(cleanAlbum)"
        }
        let cleanArtwork = artworkURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanArtwork.isEmpty {
            return "artwork:\(cleanArtwork)"
        }
        return "track:\(Self.normalizeArtworkIdentity(provider)):\(id)"
    }

    private static func normalizeArtworkIdentity(_ value: String) -> String {
        value
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }
}

struct LittleSpudMusicRecommendation: Identifiable, Equatable {
    var id: String
    var name: String
    var description: String
    var tracks: [LittleSpudMusicTrack]
    var artworkURL: String
}

struct LittleSpudMusicContinuation: Equatable {
    var tracks: [LittleSpudMusicTrack]
    var stationName: String
    var source: String
}

struct LittleSpudMusicTarget: Identifiable, Equatable {
    var id: String
    var label: String
    var kind: String
    var description: String = ""
    var airplayBridgeTarget: String = ""
    var transportMode: String = ""
    var transportOptions: [String] = []

    var isLocal: Bool {
        kind == "local" || id == "little_spud:local"
    }

    var isAirPlayBridge: Bool {
        kind == "airplay_bridge" || id.hasPrefix("airplay:")
    }

    var hasAutomaticAirPlayRoute: Bool {
        !airplayBridgeTarget.isEmpty || transportOptions.contains("airplay")
    }

    var systemImage: String {
        if isLocal { return "iphone" }
        if isAirPlayBridge { return "airplayaudio" }
        if kind == "satellite" { return "hifispeaker.fill" }
        return "hifispeaker.2.fill"
    }

    var routeSummary: String {
        if isLocal { return "Plays on this device" }
        if isAirPlayBridge { return "AirPlay Bridge · synchronized by Tater" }
        if hasAutomaticAirPlayRoute {
            switch transportMode {
            case "native":
                return "Native Sonos route"
            case "airplay":
                return "AirPlay Bridge route"
            default:
                return "Automatic · AirPlay when grouped with Tater sats"
            }
        }
        if kind == "satellite" { return "Tater synchronized player" }
        return description.isEmpty ? "Music Core playback destination" : description
    }
}

struct LittleSpudMusicPlayerState: Equatable {
    var status: String
    var provider: String
    var current: LittleSpudMusicTrack?
    var targets: [String]
    var queueCount: Int
    var queueIndex: Int
    var queue: [LittleSpudMusicTrack]
    var shuffle: Bool
    var repeatMode: String
    var continuousRadio: Bool
    var radioName: String
    var positionSeconds: Double
    var durationSeconds: Double
    var seekable: Bool
    var volumePercent: Int

    static let idle = LittleSpudMusicPlayerState(
        status: "idle",
        provider: "",
        current: nil,
        targets: [],
        queueCount: 0,
        queueIndex: -1,
        queue: [],
        shuffle: false,
        repeatMode: "off",
        continuousRadio: false,
        radioName: "",
        positionSeconds: 0,
        durationSeconds: 0,
        seekable: false,
        volumePercent: 75
    )
}

struct LittleSpudMusicSnapshot: Equatable {
    var available: Bool
    var provider: LittleSpudMusicProvider?
    var providers: [LittleSpudMusicProvider]
    var tracks: [LittleSpudMusicTrack]
    var trackFeedKind: String
    var trackFeedTitle: String
    var trackFeedSummary: String
    var trackCount: Int
    var artists: [String]
    var albums: [String]
    var genres: [String]
    var recommendations: [LittleSpudMusicRecommendation]
    var recommendationSummary: String
    var recommendationGeneratedAt: Date?
    var targets: [LittleSpudMusicTarget]
    var player: LittleSpudMusicPlayerState
    var syncedAt: Date?

    static let empty = LittleSpudMusicSnapshot(
        available: false,
        provider: nil,
        providers: [],
        tracks: [],
        trackFeedKind: "library",
        trackFeedTitle: "Library",
        trackFeedSummary: "",
        trackCount: 0,
        artists: [],
        albums: [],
        genres: [],
        recommendations: [],
        recommendationSummary: "",
        recommendationGeneratedAt: nil,
        targets: [],
        player: .idle,
        syncedAt: nil
    )
}

struct LittleSpudPersonOption: Identifiable, Hashable {
    var id: String
    var name: String
}

struct LittleSpudPersonSettings: Equatable {
    var linkedPersonID: String
    var linkedPersonName: String
    var people: [LittleSpudPersonOption]

    static let empty = LittleSpudPersonSettings(linkedPersonID: "", linkedPersonName: "", people: [])
}

struct LittleSpudPushRegistration: Codable, Equatable {
    var provider: String
    var app: String
    var environment: String
    var pushDeviceId: String
    var pushSecret: String
    var gatewayUrl: String
    var tokenFingerprint: String
    var registeredAt: Date

    var isComplete: Bool {
        !provider.isEmpty && !pushDeviceId.isEmpty && !pushSecret.isEmpty
    }

    enum CodingKeys: String, CodingKey {
        case provider
        case app
        case environment
        case pushDeviceId
        case pushSecret
        case gatewayUrl
        case relayUrl
        case tokenFingerprint
        case apnsTokenFingerprint
        case registeredAt
    }

    init(
        provider: String,
        app: String,
        environment: String,
        pushDeviceId: String,
        pushSecret: String,
        gatewayUrl: String,
        tokenFingerprint: String,
        registeredAt: Date
    ) {
        self.provider = provider
        self.app = app
        self.environment = environment
        self.pushDeviceId = pushDeviceId
        self.pushSecret = pushSecret
        self.gatewayUrl = gatewayUrl
        self.tokenFingerprint = tokenFingerprint
        self.registeredAt = registeredAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        provider = try container.decode(String.self, forKey: .provider)
        app = try container.decode(String.self, forKey: .app)
        environment = try container.decode(String.self, forKey: .environment)
        pushDeviceId = try container.decode(String.self, forKey: .pushDeviceId)
        pushSecret = try container.decode(String.self, forKey: .pushSecret)
        gatewayUrl = try container.decodeIfPresent(String.self, forKey: .gatewayUrl)
            ?? container.decodeIfPresent(String.self, forKey: .relayUrl)
            ?? ""
        tokenFingerprint = try container.decodeIfPresent(String.self, forKey: .tokenFingerprint)
            ?? container.decodeIfPresent(String.self, forKey: .apnsTokenFingerprint)
            ?? ""
        registeredAt = try container.decode(Date.self, forKey: .registeredAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(provider, forKey: .provider)
        try container.encode(app, forKey: .app)
        try container.encode(environment, forKey: .environment)
        try container.encode(pushDeviceId, forKey: .pushDeviceId)
        try container.encode(pushSecret, forKey: .pushSecret)
        try container.encode(gatewayUrl, forKey: .gatewayUrl)
        try container.encode(tokenFingerprint, forKey: .tokenFingerprint)
        try container.encode(registeredAt, forKey: .registeredAt)
    }
}
