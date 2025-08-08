import Foundation
import SwiftUI

struct LegendsEntryScreen: View {
    @StateObject private var loader: LegendsWebLoader

    init(loader: LegendsWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            LegendsWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                LegendsProgressIndicator(value: percent)
            case .failure(let err):
                LegendsErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                LegendsOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct LegendsProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            LegendsLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct LegendsErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct LegendsOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
