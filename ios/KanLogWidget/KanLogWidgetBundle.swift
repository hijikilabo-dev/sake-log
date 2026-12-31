import ActivityKit
import SwiftUI
import WidgetKit

@main
struct KanLogWidgetBundle: WidgetBundle {
    var body: some Widget { DrinkingLiveActivity() }
}

private let forest = Color(red: 0.06, green: 0.21, blue: 0.16)
private let gold = Color(red: 0.91, green: 0.76, blue: 0.42)

/// A button that opens the app, which records it (KanLogApp.onOpenURL).
private struct ActionLink: View {
    let title: String
    let action: String
    var filled = false

    var body: some View {
        Link(destination: URL(string: "kanlog://\(action)")!) {
            Text(title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(filled ? forest : .white)
                .background(filled ? gold : Color.white.opacity(0.16), in: Capsule())
        }
    }
}

private struct CanSymbol: View {
    var body: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 3, y: 6.5))
                path.addCurve(to: CGPoint(x: 1, y: 10), control1: CGPoint(x: 2, y: 8), control2: CGPoint(x: 1, y: 8.5))
                path.addLine(to: CGPoint(x: 1, y: 21))
                path.addCurve(to: CGPoint(x: 15, y: 21), control1: CGPoint(x: 1, y: 25.5), control2: CGPoint(x: 15, y: 25.5))
                path.addLine(to: CGPoint(x: 15, y: 10))
                path.addCurve(to: CGPoint(x: 13, y: 6.5), control1: CGPoint(x: 15, y: 8.5), control2: CGPoint(x: 14, y: 8))
                path.addEllipse(in: CGRect(x: 2.25, y: 4.6, width: 11.5, height: 3.1))
            }
            .stroke(gold, style: StrokeStyle(lineWidth: 1.35, lineJoin: .round))

            // The raised tab has a cutout and a rounded hinge, as on the app icon.
            Path { path in
                path.move(to: CGPoint(x: 3.9, y: 3.35))
                path.addCurve(to: CGPoint(x: 7.7, y: 1.7), control1: CGPoint(x: 2.4, y: 0.55), control2: CGPoint(x: 6.6, y: -0.65))
                path.addLine(to: CGPoint(x: 9.7, y: 5.9))
                path.addQuadCurve(to: CGPoint(x: 6.1, y: 6.1), control: CGPoint(x: 7.3, y: 7.4))
                path.closeSubpath()
                path.addEllipse(in: CGRect(x: 4.4, y: 1.2, width: 2.6, height: 2.4))
            }
            .fill(gold, style: FillStyle(eoFill: true))

            Path { path in
                path.addEllipse(in: CGRect(x: 9, y: 2.3, width: 2, height: 2))
                path.addEllipse(in: CGRect(x: 10.3, y: 0.85, width: 3, height: 3.3))
                path.addEllipse(in: CGRect(x: 12.4, y: 2.3, width: 2, height: 2))
                path.addEllipse(in: CGRect(x: 13.6, y: 0, width: 1.4, height: 1.4))
            }
            .fill(gold)
        }
        .frame(width: 16, height: 25)
        .accessibilityLabel("缶")
    }
}

private struct Elapsed: View {
    let since: Date

    var body: some View {
        Text(since, style: .timer).monospacedDigit()
    }
}

private func gramsLabel(_ amount: Double) -> String {
    if amount > 0 && amount < 0.05 { return "0.1g未満" }
    return amount.formatted(.number.precision(.fractionLength(0...1))) + "g"
}

private struct Buttons: View {
    let nextGrams: Double?

    private var addTitle: String {
        guard let nextGrams else { return "銘柄を選ぶ" }
        return "もう1本 +" + gramsLabel(nextGrams)
    }

    var body: some View {
        HStack(spacing: 10) {
            ActionLink(title: addTitle, action: "add", filled: true)
            ActionLink(title: "終わった", action: "finish")
        }
    }
}

private struct PaceView: View {
    let state: DrinkingAttributes.ContentState

    var body: some View {
        if let elapsed = state.elapsedMinutes, let typical = state.typicalMinutes {
            let difference = typical - elapsed
            HStack(spacing: 6) {
                Text("\(state.count)本目まで\(elapsed)分")
                Text("普段は\(typical)分")
                Spacer(minLength: 0)
                Text(difference == 0 ? "同じペース" : "\(abs(difference))分" + (difference > 0 ? "早い" : "遅い"))
                    .fontWeight(.semibold)
                    .foregroundStyle(gold)
            }
            .monospacedDigit()
        } else if let lastAt = state.lastAt {
            HStack(spacing: 6) {
                Text("最後の1本から")
                Elapsed(since: lastAt)
                Spacer()
            }
        }
    }
}

private struct LockScreenView: View {
    let state: DrinkingAttributes.ContentState

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("缶ログ。　飲酒中").font(.headline).foregroundStyle(gold)
                Spacer()
                HStack(spacing: 4) {
                    Text("経過")
                    Elapsed(since: state.startedAt)
                }
                .font(.subheadline)
                .lineLimit(1)
            }
            HStack(alignment: .firstTextBaseline) {
                Text("\(state.count)本").font(.title2.bold())
                Spacer()
                if let grams = state.grams {
                    Text("純アルコール").font(.subheadline)
                    Text(gramsLabel(grams)).font(.title2.bold()).monospacedDigit()
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            PaceView(state: state)
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Buttons(nextGrams: state.nextGrams)
        }
        .padding(14)
        .foregroundStyle(.white)
    }
}

struct DrinkingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DrinkingAttributes.self) { context in
            LockScreenView(state: context.state)
                .activityBackgroundTint(forest)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Text("飲酒中").font(.headline).foregroundStyle(gold)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.count)本").font(.headline)
                }
                DynamicIslandExpandedRegion(.bottom) { Buttons(nextGrams: context.state.nextGrams) }
            } compactLeading: {
                CanSymbol()
            } compactTrailing: {
                Text("\(context.state.count)本").foregroundStyle(gold)
            } minimal: {
                Text("\(context.state.count)").foregroundStyle(gold)
            }
        }
    }
}
