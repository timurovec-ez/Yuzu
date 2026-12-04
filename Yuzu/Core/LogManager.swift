import Foundation
import Combine

public final class LogManager: ObservableObject {
    public static let shared = LogManager()
    
    @Published public var entries: [String] = []
    
    private let queue = DispatchQueue(label: "org.yuzu.app.logmanager", qos: .utility)
    private let maxLines = 400
    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()
    
    private var logFileURL: URL? {
        if let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.org.yuzu.app") {
            return container.appendingPathComponent("yuzu_logs.txt")
        }
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?.appendingPathComponent("yuzu_logs.txt")
    }
    
    private init() {
        reload()
    }
    
    public func log(_ message: String, level: String = "INFO") {
        let timestamp = dateFormatter.string(from: Date())
        let line = "[\(timestamp)] [\(level)] \(message)"
        print(line)
        
        queue.async { [weak self] in
            guard let self = self, let url = self.logFileURL else { return }
            var currentLines: [String] = []
            if let existing = try? String(contentsOf: url, encoding: .utf8) {
                currentLines = existing.components(separatedBy: .newlines).filter { !$0.isEmpty }
            }
            currentLines.append(line)
            if currentLines.count > self.maxLines {
                currentLines = Array(currentLines.suffix(self.maxLines))
            }
            let text = currentLines.joined(separator: "\n") + "\n"
            try? text.write(to: url, atomically: true, encoding: .utf8)
            
            DispatchQueue.main.async {
                self.entries = currentLines
            }
        }
    }
    
    public func reload() {
        queue.async { [weak self] in
            guard let self = self, let url = self.logFileURL else { return }
            let lines: [String]
            if let existing = try? String(contentsOf: url, encoding: .utf8) {
                lines = existing.components(separatedBy: .newlines).filter { !$0.isEmpty }
            } else {
                lines = []
            }
            DispatchQueue.main.async {
                self.entries = lines
            }
        }
    }
    
    public func mergeExtensionLines(_ extLines: [String]) {
        guard !extLines.isEmpty else { return }
        queue.async { [weak self] in
            guard let self = self, let url = self.logFileURL else { return }
            var currentLines: [String] = []
            if let existing = try? String(contentsOf: url, encoding: .utf8) {
                currentLines = existing.components(separatedBy: .newlines).filter { !$0.isEmpty }
            }
            let existingSet = Set(currentLines)
            let newLines = extLines.filter { !existingSet.contains($0) }
            guard !newLines.isEmpty else { return }
            currentLines.append(contentsOf: newLines)
            if currentLines.count > self.maxLines {
                currentLines = Array(currentLines.suffix(self.maxLines))
            }
            let text = currentLines.joined(separator: "\n") + "\n"
            try? text.write(to: url, atomically: true, encoding: .utf8)
            DispatchQueue.main.async {
                self.entries = currentLines
            }
        }
    }
    
    public func clear() {
        queue.async { [weak self] in
            guard let self = self, let url = self.logFileURL else { return }
            try? "".write(to: url, atomically: true, encoding: .utf8)
            DispatchQueue.main.async {
                self.entries = []
            }
        }
    }
    
    public var fullText: String {
        entries.joined(separator: "\n")
    }
}
