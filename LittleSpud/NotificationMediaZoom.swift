import AVFoundation
import SwiftUI
import UIKit

struct NotificationZoomViewport<Content: View>: View {
    let label: String
    @ViewBuilder let content: () -> Content

    @State private var scale: CGFloat = 1
    @State private var offset = CGSize.zero
    @State private var fittedSize = CGSize.zero
    private let maximumScale: CGFloat = 4

    var body: some View {
        GeometryReader { viewport in
            ZStack(alignment: .topTrailing) {
                content()
                    .background {
                        GeometryReader { media in
                            Color.clear.preference(key: NotificationMediaSizeKey.self, value: media.size)
                        }
                    }
                    .frame(width: viewport.size.width, height: viewport.size.height)
                    .scaleEffect(scale)
                    .offset(x: offset.width, y: offset.height)
                    .frame(width: viewport.size.width, height: viewport.size.height)
                    .clipped()
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)

                // Keep the gesture surface fixed even when the media is scaled or off-center.
                NotificationZoomGestures { anchor, pan, magnification in
                    apply(anchor: anchor, pan: pan, magnification: magnification, viewport: viewport.size)
                }
                .frame(width: viewport.size.width, height: viewport.size.height)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(label)
                .accessibilityAction(named: Text("Zoom in")) {
                    apply(
                        anchor: CGPoint(x: viewport.size.width / 2, y: viewport.size.height / 2),
                        pan: .zero, magnification: 1.5, viewport: viewport.size
                    )
                }
                .accessibilityAction(named: Text("Reset zoom"), reset)

                if scale > 1 {
                    Button("Reset zoom", action: reset)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .background(.black.opacity(0.75), in: Capsule())
                        .padding(8)
                }
            }
            .onChange(of: viewport.size) { _ in reset() }
        }
        .onPreferenceChange(NotificationMediaSizeKey.self) { size in
            if size.width > 0, size.height > 0, fittedSize != size {
                fittedSize = size
                reset()
            }
        }
    }

    private func apply(anchor: CGPoint, pan: CGSize, magnification: CGFloat, viewport: CGSize) {
        let nextScale = min(maximumScale, max(1, scale * magnification))
        guard nextScale > 1 else {
            reset()
            return
        }

        // Keep the point beneath the pinch stationary, apart from the fingers' pan.
        let ratio = nextScale / scale
        let x = anchor.x - viewport.width / 2
        let y = anchor.y - viewport.height / 2
        // Pan within the extra area created by zooming the fitted media, even
        // on an axis with letterboxing. The original fitted rect stays covered.
        let width = fittedSize.width > 0 ? fittedSize.width : viewport.width
        let height = fittedSize.height > 0 ? fittedSize.height : viewport.height
        let maxX = width * (nextScale - 1) / 2
        let maxY = height * (nextScale - 1) / 2
        offset = CGSize(
            width: min(maxX, max(-maxX, x + (offset.width - x) * ratio + pan.width)),
            height: min(maxY, max(-maxY, y + (offset.height - y) * ratio + pan.height))
        )
        scale = nextScale
    }

    private func reset() {
        scale = 1
        offset = .zero
    }
}

private struct NotificationMediaSizeKey: PreferenceKey {
    static let defaultValue = CGSize.zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        let size = nextValue()
        if size.width > 0, size.height > 0 { value = size }
    }
}

private struct NotificationZoomGestures: UIViewRepresentable {
    let onTransform: (CGPoint, CGSize, CGFloat) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pinch(_:)))
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pan(_:)))
        pan.maximumNumberOfTouches = 2
        pinch.delegate = context.coordinator
        pan.delegate = context.coordinator
        context.coordinator.pinchRecognizer = pinch
        view.addGestureRecognizer(pinch)
        view.addGestureRecognizer(pan)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        context.coordinator.parent = self
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: NotificationZoomGestures
        weak var pinchRecognizer: UIPinchGestureRecognizer?
        private var pinchCenter: CGPoint?

        init(_ parent: NotificationZoomGestures) { self.parent = parent }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool { true }

        @objc func pinch(_ recognizer: UIPinchGestureRecognizer) {
            let center = recognizer.location(in: recognizer.view)
            switch recognizer.state {
            case .began:
                pinchCenter = center
                parent.onTransform(center, .zero, recognizer.scale)
                recognizer.scale = 1
            case .changed:
                let previous = pinchCenter ?? center
                pinchCenter = center
                let pan = CGSize(width: center.x - previous.x, height: center.y - previous.y)
                parent.onTransform(previous, pan, recognizer.scale)
                recognizer.scale = 1
            default:
                pinchCenter = nil
            }
        }

        @objc func pan(_ recognizer: UIPanGestureRecognizer) {
            guard recognizer.state == .began || recognizer.state == .changed else { return }
            let translation = recognizer.translation(in: recognizer.view)
            recognizer.setTranslation(.zero, in: recognizer.view)
            // The pinch already handles movement of its centroid. Use the pan
            // recognizer as soon as the pinch ends, including with a finger still down.
            if pinchRecognizer?.state == .began || pinchRecognizer?.state == .changed { return }
            parent.onTransform(.zero, CGSize(width: translation.x, height: translation.y), 1)
        }
    }
}

struct ZoomableNotificationVideo: View {
    let player: AVPlayer
    let onFailure: () -> Void

    @Environment(\.scenePhase) private var scenePhase
    @State private var aspectRatio: CGFloat = 16.0 / 9.0
    @State private var elapsed: Double = 0
    @State private var duration: Double = 0
    @State private var playing = true
    @State private var scrubbing = false
    @State private var seekPosition: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            NotificationZoomViewport(label: "Notification video") {
                NotificationVideoSurface(player: player)
                    .aspectRatio(aspectRatio, contentMode: .fit)
            }

            HStack(spacing: 12) {
                Button(action: togglePlayback) {
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(playing ? "Pause" : "Play")

                Slider(
                    value: Binding(get: { scrubbing ? seekPosition : elapsed }, set: { position in
                        if scrubbing { seekPosition = position } else { seek(to: position) }
                    }),
                    in: 0...(duration > 0 ? duration : 1),
                    onEditingChanged: { editing in
                        if editing { seekPosition = elapsed }
                        scrubbing = editing
                        if !editing { seek(to: seekPosition) }
                    }
                )
                .disabled(duration <= 0)
                .accessibilityLabel("Video progress")

                Text(timeLabel(scrubbing ? seekPosition : elapsed) + " / " + timeLabel(duration))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.8))
            }
            .foregroundStyle(.white)
            .tint(.orange)
            .padding(.horizontal, 12)
            .background(.white.opacity(0.10))
        }
        .task(id: ObjectIdentifier(player)) {
            while !Task.isCancelled {
                if player.currentItem?.status == .failed {
                    onFailure()
                    return
                }
                refreshPlayback()
                do { try await Task.sleep(nanoseconds: 200_000_000) } catch { return }
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase != .active { player.pause() }
        }
    }

    private func refreshPlayback() {
        if let size = player.currentItem?.presentationSize, size.width > 0, size.height > 0 {
            aspectRatio = size.width / size.height
        }
        let total = player.currentItem?.duration.seconds ?? 0
        duration = total.isFinite && total > 0 ? total : 0
        let current = player.currentTime().seconds
        if !scrubbing, current.isFinite { elapsed = min(duration, max(0, current)) }
        playing = player.timeControlStatus != .paused
    }

    private func togglePlayback() {
        if player.timeControlStatus != .paused {
            player.pause()
            playing = false
        } else {
            if duration > 0, elapsed >= duration - 0.2 { seek(to: 0) }
            player.play()
            playing = true
        }
    }

    private func seek(to position: Double) {
        elapsed = position
        player.seek(to: CMTime(seconds: position, preferredTimescale: 600))
    }

    private func timeLabel(_ seconds: Double) -> String {
        let rounded = Int(seconds.rounded(.down))
        return String(format: "%d:%02d", rounded / 60, rounded % 60)
    }
}

private struct NotificationVideoSurface: UIViewRepresentable {
    let player: AVPlayer

    final class Surface: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }

    func makeUIView(context: Context) -> Surface {
        let view = Surface()
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }

    func updateUIView(_ view: Surface, context: Context) {
        if view.playerLayer.player !== player { view.playerLayer.player = player }
    }

    static func dismantleUIView(_ view: Surface, coordinator: ()) { view.playerLayer.player = nil }
}
