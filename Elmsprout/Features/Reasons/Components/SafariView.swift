//
//  SafariView.swift
//  Elmsprout
//
//  Wraps SFSafariViewController so external resources open IN-APP via Safari
//  instead of launching the YouTube/Reddit/etc. native app (which would expose
//  the user back to the algorithms they're quitting).
//

import SwiftUI
import SafariServices

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        let vc = SFSafariViewController(url: url, configuration: config)
        vc.preferredControlTintColor = UIColor(Color.accentColor)
        return vc
    }

    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
