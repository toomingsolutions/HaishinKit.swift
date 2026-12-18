import Foundation
import Testing

@testable import RTCHaishinKit

/// Run these optimized too (`swift test -c release -Xswiftc -enable-testing`): the strings were freed early only there.
@Suite struct RTCConfigurationTests {
    private let servers = [
        "stun:stun.example.com:3478",
        "turn:" + String(repeating: "a", count: 128) + ":" + String(repeating: "b", count: 128) + "@turn.example.com:3478?transport=udp"
    ]

    @Test func cStringArrayIsValidInsideTheBody() {
        let copies = servers.withCStringArray { pointers in
            (0..<servers.count).map { pointers[$0].map { String(cString: $0) } ?? "" }
        }
        #expect(copies == servers)
        #expect([String]().withCStringArray { _ in true })
    }

    @Test func createsAConnectionWithIceServers() throws {
        let connection = try RTCPeerConnection(RTCConfiguration(iceServers: servers))
        connection.close()
    }
}
