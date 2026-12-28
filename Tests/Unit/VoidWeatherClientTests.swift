import Foundation
import Testing
@testable import VoidForge

private typealias VoidRequestHandler = (URLRequest) throws -> (HTTPURLResponse, Data)

@Suite(.serialized)
struct VoidWeatherClientTests {
  @Test func decodesValidWeatherResponse() async {
    let session = makeSession { request in
      let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
      let json = """
      {"current":{"temperature_2m":27.5,"weather_code":0},"daily":{"temperature_2m_max":[30.0],"temperature_2m_min":[22.0]}}
      """
      return (response, Data(json.utf8))
    }

    let snapshot = await VoidWeatherClient(session: session).refresh(basedOn: .fallback)
    #expect(snapshot?.temperature == 27.5)
    #expect(snapshot?.high == 30)
    #expect(snapshot?.low == 22)
    #expect(snapshot?.weatherCode == 0)
    #expect(snapshot?.locationName == "Kuala Lumpur")
  }

  @Test func rejectsServerErrorResponse() async {
    let session = makeSession { request in
      let response = HTTPURLResponse(url: request.url!, statusCode: 500, httpVersion: nil, headerFields: nil)!
      return (response, Data("{}".utf8))
    }
    let snapshot = await VoidWeatherClient(session: session).refresh(basedOn: .fallback)
    #expect(snapshot == nil)
  }

  @Test func rejectsMalformedJSONResponse() async {
    let session = makeSession { request in
      let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
      return (response, Data("{".utf8))
    }
    let snapshot = await VoidWeatherClient(session: session).refresh(basedOn: .fallback)
    #expect(snapshot == nil)
  }

  @Test func returnsNilForNetworkTimeout() async {
    let session = makeSession { _ in
      throw URLError(.timedOut)
    }
    let snapshot = await VoidWeatherClient(session: session).refresh(basedOn: .fallback)
    #expect(snapshot == nil)
  }

  private func makeSession(handler: @escaping VoidRequestHandler) -> URLSession {
    VoidURLProtocol.handler = handler
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [VoidURLProtocol.self]
    return URLSession(configuration: configuration)
  }
}

private final class VoidURLProtocol: URLProtocol, @unchecked Sendable {
  nonisolated(unsafe) static var handler: VoidRequestHandler?

  override class func canInit(with request: URLRequest) -> Bool {
    true
  }

  override class func canonicalRequest(for request: URLRequest) -> URLRequest {
    request
  }

  override func startLoading() {
    guard let handler = Self.handler else {
      client?.urlProtocol(self, didFailWithError: URLError(.badURL))
      return
    }
    do {
      let (response, data) = try handler(request)
      client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
      client?.urlProtocol(self, didLoad: data)
      client?.urlProtocolDidFinishLoading(self)
    } catch {
      client?.urlProtocol(self, didFailWithError: error)
    }
  }

  override func stopLoading() {}
}
