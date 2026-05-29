//
//  SupabaseConfig.swift
//  Elmsprout
//
//  Supabase project URL + publishable client key.
//
//  These are safe to embed in the client binary: the publishable key
//  cannot bypass Row Level Security. The `service_role` secret key
//  must NEVER appear in this app.
//

import Foundation

enum SupabaseConfig {
    static let url = "https://yaewxnffatzqtuurhiut.supabase.co"
    static let publishableKey = "sb_publishable_YBUIHboB7_sCL-ixQ_C4hA_N-tQFBsX"
}
