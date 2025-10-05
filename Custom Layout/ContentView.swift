
import SwiftUI

enum StartingPosition {
    case top, right, bottom, left
    case custom(CGFloat)
    
    var angle: CGFloat {
        switch self {
        case .top: return -.pi / 2
        case .right: return 0
        case .bottom: return .pi / 2
        case .left: return .pi
        case .custom(let value): return value
        }
    }
}

struct CircularLayout: Layout {
    var itemSize: CGSize = .init(width: 50, height: 50)
    var radialOffset: CGFloat = 0
    var startingPosition: StartingPosition = .top
    var clockwise: Bool = false
    
    struct CachedData {
        var angles: [CGFloat] = []
        var itemsSize: CGSize = .zero
    }
    typealias Cache = CachedData
    
    func makeCache(subviews: Subviews) -> CachedData {
        CachedData()
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout CachedData) -> CGSize {
        let width = proposal.width ?? 300
        let height = proposal.height ?? 300
        let diameter = min(width, height)
        
        cache.itemsSize = itemSize
        
        let count = max(1, subviews.count)
        let angleIncrement = (2 * .pi) / CGFloat(count)
        let base = startingPosition.angle
        
        cache.angles = (0..<subviews.count).map { index in
            let delta = angleIncrement * CGFloat(index)
            return base + (clockwise ? -delta : delta)
        }
        
        return CGSize(width: diameter, height: diameter)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout CachedData) {
        guard !cache.angles.isEmpty else { return }
        
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let containerRadius = min(bounds.width, bounds.height)/2
        let itemRadius = cache.itemsSize.width / 2
        
        let placementRadius = max(0, containerRadius - itemRadius - radialOffset)
        
        for index in subviews.indices {
            let angle = cache.angles[index]
            let x = center.x + placementRadius * cos(angle)
            let y = center.y + placementRadius * sin(angle)
            
            subviews[index].place(
                at: CGPoint(x: x, y: y),
                anchor: .center,
                proposal: ProposedViewSize(cache.itemsSize)
            )
        }
    }
}

struct ContentView: View {
    @State var redialOffset: CGFloat = -10
    @State var startPosition: StartingPosition = .top
    @State var clockwise: Bool = true
    let symbols = [
        "sun.max", "thermometer", "moon",
        "star", "cloud", "cloud.rain",
        "snow", "wind", "tornado", "hurricane"
    ]
    
    @State var stepper = 10
    
    let itemSize: CGSize = .init(width: 70, height: 70)
    let reduceSizeByPercentage: CGFloat = 0.5 // 50%
    
    var body: some View {
        VStack {
            CircularLayout(itemSize: itemSize, radialOffset: redialOffset, startingPosition: startPosition, clockwise: clockwise) {
                ForEach(0..<stepper, id: \.self) { index in
                    let symbol = symbols[index]
                    
                    Button(action: {}) {
                        Image(systemName: symbol)
                            .resizable()
                            .scaledToFit()
                            .frame(width: itemSize.width * reduceSizeByPercentage, height: itemSize.height * reduceSizeByPercentage)
                            .background(
                                Circle()
                                    .fill(.blue.opacity(0.15))
                                    .frame(width: itemSize.width, height: itemSize.height)
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(width: itemSize.width, height: itemSize.height)
                }
            }
            .frame(width: 300, height: 300)
            .padding(.bottom, 50)
            
            VStack {
                VStack {
                    Stepper("Items Displayed \(stepper)", onIncrement: {
                        if stepper < symbols.count {
                            stepper += 1
                        }
                    }, onDecrement: {
                        if stepper > 1 {
                            stepper -= 1
                        }
                    })
                }
                .padding(10)
                
                VStack(alignment: .leading) {
                    Text("Redial Offset")
                    Slider(value: $redialOffset, in: -10...15, step: 0.01)
                }
                .padding(10)
                VStack {
                    Text("Start Position")
                    HStack {
                        Button("Top") {
                            startPosition = .top
                            
                        }
                        .buttonStyle(.borderedProminent)
                        Button("Bottom") {
                            startPosition = .bottom
                        }
                        .buttonStyle(.borderedProminent)
                        Button("Left") {
                            startPosition = .left
                        }
                        .buttonStyle(.borderedProminent)
                        Button("Right") {
                            startPosition = .right
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                VStack() {
                    Toggle("Clockwise", isOn: $clockwise)
                }
                .padding(10)
            }
        }
    }
}

#Preview {
    ContentView()
}
