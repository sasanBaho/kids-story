//
//  ValidatedText.swift
//  Kids Story App
//
//  Created by Sasan Baho on 2025-07-14.
//

import Foundation

@propertyWrapper
struct ValidatedText {
    private var text: String
    private let rules: [ValidationRule]

    var wrappedValue: String {
        get { text }
        set { text = newValue }
    }

    var projectedValue: (isValid: Bool, errorMessage: String?) {
        for rule in rules {
            if !rule.validate(text) {
                return (false, rule.errorMessage)
            }
        }
        return (true, nil)
    }

    init(wrappedValue: String, rules: [ValidationRule]) {
        self.text = wrappedValue
        self.rules = rules
    }
}
