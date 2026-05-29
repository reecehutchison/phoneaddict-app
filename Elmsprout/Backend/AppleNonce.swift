//
//  AppleNonce.swift
//  Elmsprout
//
//  Sign In with Apple requires a nonce on the request and the SAME
//  nonce (raw, unhashed) when exchanging the id token with Supabase.
//  Apple wants the SHA-256 of the nonce on the request side.
//

import Foundation
import CryptoKit

enum AppleNonce {
    /// URL-safe random string. Apple recommends ~32 characters.
    static func random(length: Int = 32) -> String {
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        while result.count < length {
            let byte = UInt8.random(in: 0...UInt8.max)
            if Int(byte) < charset.count {
                result.append(charset[Int(byte)])
            }
        }
        return result
    }

    static func sha256(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
