import Foundation
import Testing

@testable import AnnotatorNativeCore

struct SecurityTests {
    @Test func idsMatchTheServerGrammar() {
        #expect(Annotation.isValidID("abc-1"))
        #expect(Annotation.isValidID("a"))
        #expect(!Annotation.isValidID("../secret"))
        #expect(!Annotation.isValidID("foo/bar"))
        #expect(!Annotation.isValidID(""))
        #expect(!Annotation.isValidID("-abc"))
    }

    @Test func debuggingPortComesFromTheLaunchFlag() {
        #expect(DevToolsLaunch.port(in: ["App", "--remote-debugging-port", "9222"]) == 9222)
        #expect(DevToolsLaunch.port(in: ["App", "--remote-debugging-port=9333"]) == 9333)
        #expect(DevToolsLaunch.port(in: ["App", "--remote-debugging-port=nope"]) == nil)
        #expect(DevToolsLaunch.port(in: ["App", "--inspect=9222"]) == nil)
        #expect(DevToolsLaunch.port(in: ["App", "--remote-debugging-port"]) == nil)
    }

    @Test func debuggerSocketStaysOnTheLaunchedPort() {
        #expect(DebuggerEndpoint.socket(from: "ws://127.0.0.1:9222/devtools/page/1", port: 9222) != nil)
        #expect(DebuggerEndpoint.socket(from: "ws://localhost:9222/devtools/page/1", port: 9222) != nil)
        #expect(DebuggerEndpoint.socket(from: "wss://[::1]:9222/devtools/page/1", port: 9222) != nil)
        #expect(DebuggerEndpoint.socket(from: "ws://evil.example:9222/devtools/page/1", port: 9222) == nil)
        #expect(DebuggerEndpoint.socket(from: "ws://127.0.0.1:9333/devtools/page/1", port: 9222) == nil)
        #expect(DebuggerEndpoint.socket(from: "http://127.0.0.1:9222/json", port: 9222) == nil)
    }

    @Test func loopbackHTTPRejectsRemoteAndMalformedURLs() {
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1:49152/hit-test") != nil)
        #expect(ServiceURL.loopbackHTTP("http://localhost:49152/hit-test") != nil)
        #expect(ServiceURL.loopbackHTTP("http://[::1]:49152/hit-test") != nil)
        #expect(ServiceURL.loopbackHTTP("https://127.0.0.1:8443/hit-test") != nil)
        #expect(ServiceURL.loopbackHTTP("http://example.com/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("https://example.com/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://192.168.1.20:8080/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.2:8080/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1.evil.test:8080/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1@evil.test/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://user:pass@127.0.0.1:8080/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1:8080/hit-test?x=1") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1:8080/hit-test?") == nil)
        #expect(ServiceURL.loopbackHTTP("http://127.0.0.1:8080/hit-test#frag") == nil)
        #expect(ServiceURL.loopbackHTTP("file:///tmp/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("ws://127.0.0.1:8080/hit-test") == nil)
        #expect(ServiceURL.loopbackHTTP("") == nil)
    }

    @Test func domDropsSecretAttributes() throws {
        #expect(DOMInfo.redact(#"<input type="password" value="secret" src='x'>"#) == #"<input type="password">"#)
        let info = AXElementInfo(role: "AXSecureTextField", value: "hunter2")
        #expect(info.value == nil)
        let shown = AXElementInfo(role: "AXTextField", value: "hello")
        #expect(shown.value == "hello")
        #expect(try DOMInfo.decode(String(repeating: "x", count: 65_537)) == nil)
    }
}
