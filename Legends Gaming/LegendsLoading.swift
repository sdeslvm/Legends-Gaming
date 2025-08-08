import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct LegendsLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        LegendsProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct LegendsBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct LegendsProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        ZStack {
            // Основной фон с градиентом
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#1A1D23").opacity(0.9),
                            Color(hex: "#2D3138").opacity(0.8),
                            Color(hex: "#1A1D23").opacity(0.9),
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: height)

            // Внутренняя тень
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.black.opacity(0.4),
                            Color.clear,
                            Color.black.opacity(0.2),
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: height * 0.6)
                .offset(y: -height * 0.1)

            // Внешняя рамка
            RoundedRectangle(cornerRadius: height / 3)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#4A90E2").opacity(0.3),
                            Color(hex: "#357ABD").opacity(0.5),
                            Color(hex: "#4A90E2").opacity(0.3),
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        }
        .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
        .shadow(color: Color(hex: "#4A90E2").opacity(0.1), radius: 8, x: 0, y: 0)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height
        return ZStack(alignment: .leading) {
            // Основной прогресс с анимированным градиентом
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#4A90E2"),
                            Color(hex: "#357ABD"),
                            Color(hex: "#5BA0F2"),
                            Color(hex: "#4A90E2"),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .overlay(
                    // Анимированные частицы света
                    HStack(spacing: 8) {
                        ForEach(0..<Int(width / 12), id: \.self) { _ in
                            Circle()
                                .fill(Color.white.opacity(0.6))
                                .frame(width: 2, height: 2)
                                .offset(y: CGFloat.random(in: -1...1))
                        }
                    }
                    .animation(
                        Animation.easeInOut(duration: 2.0).repeatForever(autoreverses: true),
                        value: value
                    )
                )

            // Блик движущийся по прогрессу
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.white.opacity(0.7),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height)
                .offset(x: width * 0.7 * value)
                .animation(
                    Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: false),
                    value: value
                )

            // Верхний глянцевый блик
            RoundedRectangle(cornerRadius: height / 3)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.4),
                            Color.white.opacity(0.1),
                            Color.clear,
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: height * 0.4)
                .offset(y: -height * 0.15)
        }
        .shadow(color: Color(hex: "#4A90E2").opacity(0.4), radius: 8, x: 0, y: 2)
        .shadow(color: Color(hex: "#357ABD").opacity(0.6), radius: 4, x: 0, y: 1)
        .animation(.spring(response: 0.6, dampingFraction: 0.8, blendDuration: 0.3), value: value)
    }
}

// MARK: - Превью

#Preview("Vertical") {
    LegendsLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    LegendsLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
