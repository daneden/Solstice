//
//  PolarDaylightTests.swift
//  SolsticeTests
//

import CoreLocation
import Foundation
@testable import Solstice
import Testing

struct PolarDaylightTests {
	private func solar(latitude: Double, longitude: Double, month: Int, day: Int) throws -> NTSolar {
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = .gmt
		let date = try #require(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12)))
		let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
		return try #require(NTSolar(for: date, coordinate: coordinate, timeZone: .gmt))
	}

	/// Refraction and the sun's radius bring the midnight sun to about 65.7°, short of the polar circle itself.
	@Test("Midnight sun just outside the polar circles lasts all day", arguments: [
		(66.04, -17.34, 6), // Húsavík, Iceland
		(-66.04, 110.0, 12),
	])
	func midnightSunOutsidePolarCircle(latitude: Double, longitude: Double, month: Int) throws {
		let solar = try solar(latitude: latitude, longitude: longitude, month: month, day: 21)

		#expect(solar.sunrise == nil)
		#expect(solar.daylightDuration == .twentyFourHours)
		#expect(solar.safeSunrise == solar.endOfDay)
		#expect(solar.safeSunset == solar.endOfDay)
	}

	@Test("Tromsø has no daylight in December and no night in June")
	func insideArcticCircle() throws {
		#expect(try solar(latitude: 69.65, longitude: 18.96, month: 12, day: 21).daylightDuration == 0)
		#expect(try solar(latitude: 69.65, longitude: 18.96, month: 6, day: 21).daylightDuration == .twentyFourHours)
	}
}
