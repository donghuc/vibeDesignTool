import SwiftUI

/// `-serveDir <folder>`: stay running and show screen files on request (see ServeMode.swift).
/// `-screenFile <path>`: show one screen file.
/// Neither: show the token specimen.
///
/// `-readyFile <path>`: when the screen has appeared, the Player writes one line to
/// that file, so a script knows when to take the screenshot and whether loading worked.
struct ContentView: View {
    var body: some View {
        if let folder = UserDefaults.standard.string(forKey: "serveDir") {
            ServeView(directory: folder)
        } else if let path = UserDefaults.standard.string(forKey: "screenFile") {
            LoadedScreen(path: path)
        } else {
            TokenSpecimenView()
        }
    }
}

struct LoadedScreen: View {
    let path: String
    private let result: Result<ScreenFile, Error>

    init(path: String) {
        self.path = path
        self.result = Result(catching: {
            try ScreenFile.load(path: path)
        })
    }

    var body: some View {
        content
            .onAppear(perform: reportReady)
    }

    @ViewBuilder private var content: some View {
        switch result {
        case .success(let file):
            ScreenView(file: file)
        case .failure(let error):
            VStack(alignment: .leading, spacing: 8) {
                Text("Cannot show screen file")
                    .font(.system(size: 16, weight: .semibold))
                Text(path)
                    .font(.system(size: 11))
                Text(error.localizedDescription)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.red)
            }
            .padding(16)
        }
    }

    private func reportReady() {
        guard let readyPath = UserDefaults.standard.string(forKey: "readyFile") else { return }
        let line: String
        switch result {
        case .success(let file):
            line = "ok screen=\(file.screen) state=\(file.state) topLevelNodes=\(file.body.count)"
                + " icons=\(file.icons.icons.count) iconsMissing=\(file.missingIcons.joined(separator: ","))"
        case .failure(let error):
            line = "error \(error.localizedDescription)"
        }
        try? (line + "\n").write(toFile: readyPath, atomically: true, encoding: .utf8)
    }
}

#Preview {
    ContentView()
}
