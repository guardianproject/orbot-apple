//
//  OnceContinuation.swift
//  Orbot
//
//  Created by Benjamin Erhart on 04.12.26.
//  Copyright © 2026 Guardian Project. All rights reserved.
//

import Foundation

class OneTimeContinuation<T, E: Error> {

	private var continuation: CheckedContinuation<T, E>?

	init(_ continuation: CheckedContinuation<T, E>) {
		self.continuation = continuation
	}

	func resume(returning value: T) {
		continuation?.resume(returning: value)
		continuation = nil
	}

	func resume(throwing error: E) {
		continuation?.resume(throwing: error)
		continuation = nil
	}

	func resume(with result: Result<T, E>) {
		continuation?.resume(with: result)
		continuation = nil
	}
}
