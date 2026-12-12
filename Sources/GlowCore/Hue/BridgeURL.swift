import Foundation

func bridgeURL(host: String) throws -> URL {
    guard let url = URL(string: "https://\(host)") else { throw HueError.invalidHost(host) }
    return url
}
