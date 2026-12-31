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
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(filled ? forest : .white)
                .background(filled ? gold : Color.white.opacity(0.16), in: Capsule())
        }
    }
}

private struct CanSymbol: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addEllipse(in: CGRect(x: 2, y: 1, width: 12, height: 5))
        path.move(to: CGPoint(x: 2, y: 3.5))
        path.addLine(to: CGPoint(x: 1, y: 7))
        path.addLine(to: CGPoint(x: 1, y: 18))
        path.addQuadCurve(to: CGPoint(x: 15, y: 18), control: CGPoint(x: 8, y: 21))
        path.addLine(to: CGPoint(x: 15, y: 7))
        path.addLine(to: CGPoint(x: 14, y: 3.5))
        path.move(to: CGPoint(x: 7, y: 3.5))
        path.addLine(to: CGPoint(x: 9, y: 3.5))
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

private struct Elapsed: View {
    let since: Date

    var body: some View {
        Text(since, style: .timer).monospacedDigit()
    }
}

private struct Buttons: View {
    var body: some View {
        HStack(spacing: 10) {
            ActionLink(title: "もう1本", action: "add", filled: true)
            ActionLink(title: "終わった", action: "finish")
        }
    }
}

struct DrinkingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DrinkingAttributes.self) { context in
            VStack(spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text("缶ログ。　飲酒中").font(.headline).foregroundStyle(gold)
                    Spacer()
                    Text("\(context.state.count)本").font(.title2.bold())
                }
                HStack {
                    Text("最初の1本から")
                    Elapsed(since: context.state.startedAt)
                    Spacer()
                }
                .font(.subheadline)
                Buttons()
            }
            .padding(14)
            .foregroundStyle(.white)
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
                DynamicIslandExpandedRegion(.bottom) { Buttons() }
            } compactLeading: {
                CanSymbol()
                    .stroke(gold, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                    .frame(width: 16, height: 21)
                    .accessibilityLabel("缶")
            } compactTrailing: {
                Text("\(context.state.count)本").foregroundStyle(gold)
            } minimal: {
                Text("\(context.state.count)").foregroundStyle(gold)
            }
        }
    }
}
