import Accessibility
import SwiftUI
import SwiftData
import BeerCoasterCore
import WatchKit

enum NightRoute: Hashable {
    case picker
    case drinks
    case info
}

struct TonightView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Query private var drinkTypes: [DrinkType]
    @State private var now = Date()
    @State private var path: [NightRoute] = []
    /// Name of the drink that was just logged. While set, the home screen offers Undo.
    @State private var loggedName: String?
    @State private var logToken = 0

    let store: NightStore

    var body: some View {
        NavigationStack(path: $path) {
            TimelineView(.periodic(from: .now, by: 180)) { context in
                let displayNow = max(now, context.date)
                if let status = store.status(at: displayNow, drinkTypes: drinkTypes) {
                    home(status)
                } else {
                    DrinkPickerView(onPick: log)
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) {
                                NavigationLink(value: NightRoute.info) {
                                    Label("About the Estimate", systemImage: "info")
                                        .foregroundStyle(.white)
                                }
                                // The app tint would fill the whole button and hide the icon.
                                .tint(Color.white.opacity(0.2))
                            }
                        }
                }
            }
            .navigationDestination(for: NightRoute.self) { route in
                switch route {
                case .picker:
                    DrinkPickerView(onPick: log)
                case .drinks:
                    SessionDrinksView(store: store, now: $now) {
                        loggedName = nil
                        path = []
                    }
                case .info:
                    DisclaimerView()
                }
            }
        }
        .onAppear { now = Date() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = Date() }
        }
        .onChange(of: path) { _, newPath in
            // Leaving the home screen ends the quick Undo; the drink list has its own.
            if !newPath.isEmpty { loggedName = nil }
        }
        .task(id: logToken) {
            guard loggedName != nil else { return }
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            loggedName = nil
        }
    }

    // MARK: - Home

    private func home(_ status: NightStatus) -> some View {
        // Tighter on small watches; scrolls only with large text sizes. No title, because the
        // estimate needs the space next to the clock.
        ViewThatFits(in: .vertical) {
            homeContent(status, numberSize: 50, spacing: 6)
            homeContent(status, numberSize: 40, spacing: 4)
            ScrollView { homeContent(status, numberSize: 40, spacing: 4) }
        }
    }

    private func homeContent(_ status: NightStatus, numberSize: CGFloat, spacing: CGFloat) -> some View {
        VStack(spacing: spacing) {
            NavigationLink(value: NightRoute.drinks) {
                estimate(status, numberSize: numberSize)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.estimate")
            .accessibilityHint("Shows tonight\u{2019}s drinks")

            Spacer(minLength: 0)

            if let loggedName {
                Label("\(loggedName) logged", systemImage: "checkmark")
                    .font(.headline)
                    .foregroundStyle(Color.accentAmber)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .overlay(Capsule().strokeBorder(Color.accentAmber, lineWidth: 1.5))
                Button(action: undo) {
                    buttonLabel("Undo")
                }
                .buttonStyle(HomeButtonStyle(isPrimary: false))
                .accessibilityIdentifier("home.undo")
            } else {
                if let last = status.lastDrink {
                    Button {
                        log(last)
                    } label: {
                        Label("Another \(last.inlineName)", systemImage: last.symbolName)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .buttonStyle(HomeButtonStyle(isPrimary: true))
                }
                NavigationLink(value: NightRoute.picker) {
                    buttonLabel("Other Drink")
                }
                .buttonStyle(HomeButtonStyle(isPrimary: status.lastDrink == nil))
                .accessibilityIdentifier("home.other")
            }
        }
    }

    private func estimate(_ status: NightStatus, numberSize: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Text(status.perMille, format: .number.precision(.fractionLength(1)))
                    .font(.system(size: numberSize, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: "‰")
                        .font(.title3)
                    Text("estimate")
                        .font(.footnote)
                }
                .foregroundStyle(.secondary)
            }
            HStack(spacing: 4) {
                Text(DurationFormat.clearLabel(hours: status.metabolism.remainingMetabolismHours))
                    .minimumScaleFactor(0.7)
                Image(systemName: "chevron.right")
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func buttonLabel(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    // MARK: - Actions

    private func log(_ drink: DrinkType) {
        store.log(drink: drink)
        let name = drink.displayName
        loggedName = name
        logToken += 1
        now = Date()
        path = []
        WKInterfaceDevice.current().play(.success)
        AccessibilityNotification.Announcement(String(localized: "\(name) logged")).post()
    }

    private func undo() {
        store.undoLastLog()
        loggedName = nil
        now = Date()
        WKInterfaceDevice.current().play(.click)
    }
}

/// Full-width capsule with at least a 44 pt touch target.
private struct HomeButtonStyle: ButtonStyle {
    let isPrimary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(isPrimary ? Color.black : Color.white)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(isPrimary ? Color.accentAmber : Color.white.opacity(0.17), in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}
