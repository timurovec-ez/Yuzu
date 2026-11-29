import Foundation
import Network

public final class LatencyTester {
    public static let shared = LatencyTester()
    
    /// Tests latency of a single node using TCP connection handshake
    public func testNode(_ node: ProxyNode) async -> Int? {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        return await withCheckedContinuation { continuation in
            let endpoint = NWEndpoint.hostPort(
                host: NWEndpoint.Host(node.server),
                port: NWEndpoint.Port(rawValue: UInt16(node.port)) ?? 443
            )
            
            let params = NWParameters.tcp
            let connection = NWConnection(to: endpoint, using: params)
            var hasResponded = false
            
            let timeoutWorkItem = DispatchWorkItem {
                if !hasResponded {
                    hasResponded = true
                    connection.cancel()
                    continuation.resume(returning: nil)
                }
            }
            
            DispatchQueue.global().asyncAfter(
                deadline: .now() + IyokanConstants.defaultDelayTimeoutSeconds,
                execute: timeoutWorkItem
            )
            
            connection.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    if !hasResponded {
                        hasResponded = true
                        timeoutWorkItem.cancel()
                        let elapsed = CFAbsoluteTimeGetCurrent() - startTime
                        let ms = Int(elapsed * 1000.0)
                        connection.cancel()
                        continuation.resume(returning: max(1, ms))
                    }
                case .failed, .cancelled:
                    if !hasResponded {
                        hasResponded = true
                        timeoutWorkItem.cancel()
                        continuation.resume(returning: nil)
                    }
                default:
                    break
                }
            }
            
            connection.start(queue: .global())
        }
    }
    
    /// Tests latency of multiple nodes in parallel
    public func testNodes(_ nodes: [ProxyNode], onUpdate: @escaping (UUID, Int?) -> Void) async {
        await withTaskGroup(of: (UUID, Int?).self) { group in
            for node in nodes {
                group.addTask {
                    let delay = await self.testNode(node)
                    return (node.id, delay)
                }
            }
            
            for await (nodeId, delay) in group {
                await MainActor.run {
                    onUpdate(nodeId, delay)
                }
            }
        }
    }
}
