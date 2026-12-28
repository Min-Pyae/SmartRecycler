//
//  MediaWikiHTTP.swift
//  SmartRecycler
//

import Foundation

enum MediaWikiHTTP {

    static let userAgent = "SmartRecycler/1.0 (iOS; recycling education app)"

    static func data(from url: URL, completion: @escaping (Data?) -> Void) {
        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: request) { data, _, _ in
            completion(data)
        }.resume()
    }

    static func jsonObject(from url: URL, completion: @escaping ([String: Any]?) -> Void) {
        data(from: url) { data in
            guard let data,
                  let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(nil)
                return
            }
            completion(object)
        }
    }
}