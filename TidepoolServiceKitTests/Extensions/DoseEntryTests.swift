//
//  DoseEntryTests.swift
//  TidepoolServiceKitTests
//
//  Created by Darin Krauss on 2/7/22.
//  Copyright © 2022 LoopKit Authors. All rights reserved.
//

import Foundation

import XCTest
import Foundation
import LoopKit
import TidepoolKit
import LoopAlgorithm
@testable import TidepoolServiceKit

class DoseEntryDataTests: XCTestCase {
    let hostIdentifier = "com.apple.dt.xctest.tool"
    let hostVersion = "1.0.0"

    func testDataBasal() {
        let doseEntry = DoseEntry(type: .basal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:25:23Z")!,
                                  value: 0.75,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .novolog,
                                  automatic: true,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "deliveryType" : "automated",
    "duration" : 1500000,
    "id" : "f839af02f6832d7c81d636dbbbadbc01",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "NovoLog"
      }
    },
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/automated",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "deliveredUnits" : 0.75,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "rate" : 2,
    "scheduleName" : "Default",
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    func testDataBolusManuallyEntered() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: false,
                                  manuallyEntered: true)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "dose" : {
      "total" : 4.25,
      "units" : "Units"
    },
    "formulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Apidra"
      }
    },
    "id" : "ad1a320c554f491bc2a3287def00dd1b",
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:insulin",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "duration" : 30000,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "insulin"
  }
]
"""
        )
    }

    func testDataBolusManualImmutable() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: false,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "expectedNormal" : 4.25,
    "id" : "8a53d0b7449ffefe549acf2b664365f3",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Apidra"
      }
    },
    "normal" : 3.5,
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:bolus/normal",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "duration" : 30000,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "subType" : "normal",
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "bolus"
  }
]
"""
        )
    }

    func testDataBolusManualMutable() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: false,
                                  manuallyEntered: false,
                                  isMutable: true)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "annotations" : [
      {
        "code" : "bolus/mutable"
      }
    ],
    "id" : "8a53d0b7449ffefe549acf2b664365f3",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Apidra"
      }
    },
    "normal" : 4.25,
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:bolus/normal",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "duration" : 30000,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "subType" : "normal",
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "bolus"
  }
]
"""
        )
    }

    func testDataBolusAutomaticImmutable() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: true,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "expectedNormal" : 4.25,
    "id" : "1ee0e82b79f29ca633f5b369f4ff8e1c",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Apidra"
      }
    },
    "normal" : 3.5,
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:bolus/automated",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "duration" : 30000,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "subType" : "automated",
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "bolus"
  }
]
"""
        )
    }

    func testDataBolusAutomaticMutable() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: true,
                                  manuallyEntered: false,
                                  isMutable: true)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "annotations" : [
      {
        "code" : "bolus/mutable"
      }
    ],
    "id" : "1ee0e82b79f29ca633f5b369f4ff8e1c",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Apidra"
      }
    },
    "normal" : 4.25,
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:bolus/automated",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "duration" : 30000,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "subType" : "automated",
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "bolus"
  }
]
"""
        )
    }

    func testDataResume() {
        let doseEntry = DoseEntry(type: .resume,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  value: 0,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Resume Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: nil,
                                  automatic: true,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[

]
"""
        )
    }
    func testDataSuspend() {
        let doseEntry = DoseEntry(type: .suspend,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  value: 0,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Suspend Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  automatic: true,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "deliveryType" : "suspend",
    "duration" : 1800000,
    "id" : "49f79400d814f64d3a4ff60078de89a1",
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/suspend",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "suppressed" : {
      "deliveryType" : "scheduled",
      "rate" : 2,
      "scheduleName" : "Default",
      "type" : "basal"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    func testDataTempBasalManualImmutable() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  automatic: false,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "deliveryType" : "temp",
    "duration" : 1200000,
    "expectedDuration" : 1800000,
    "id" : "e30f6c68b7a21590622c6dcf9fa57f95",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Fiasp"
      }
    },
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/temp",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "deliveredUnits" : 0.5,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "rate" : 1.5,
    "suppressed" : {
      "deliveryType" : "scheduled",
      "rate" : 2,
      "scheduleName" : "Default",
      "type" : "basal"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    func testDataTempBasalManualMutable() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  automatic: false,
                                  manuallyEntered: false,
                                  isMutable: true)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "annotations" : [
      {
        "code" : "basal/unknown-duration"
      }
    ],
    "deliveryType" : "temp",
    "duration" : 0,
    "id" : "e30f6c68b7a21590622c6dcf9fa57f95",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Fiasp"
      }
    },
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/temp",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "deliveredUnits" : 0.5,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "rate" : 1.5,
    "suppressed" : {
      "deliveryType" : "scheduled",
      "rate" : 2,
      "scheduleName" : "Default",
      "type" : "basal"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    func testDataTempBasalAutomaticImmutable() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  manuallyEntered: false)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "deliveryType" : "automated",
    "duration" : 1200000,
    "expectedDuration" : 1800000,
    "id" : "f839af02f6832d7c81d636dbbbadbc01",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Fiasp"
      }
    },
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/automated",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "deliveredUnits" : 0.5,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "rate" : 1.5,
    "scheduleName" : "Default",
    "suppressed" : {
      "deliveryType" : "scheduled",
      "rate" : 2,
      "scheduleName" : "Default",
      "type" : "basal"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    func testDataTempBasalAutomaticMutable() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  manuallyEntered: false,
                                  isMutable: true)
        let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: hostIdentifier, hostVersion: hostVersion)
        XCTAssertEqual(String(data: try! Self.encoder.encode(data), encoding: .utf8), """
[
  {
    "annotations" : [
      {
        "code" : "basal/unknown-duration"
      }
    ],
    "deliveryType" : "automated",
    "duration" : 1200000,
    "expectedDuration" : 1800000,
    "id" : "f839af02f6832d7c81d636dbbbadbc01",
    "insulinFormulation" : {
      "simple" : {
        "actingType" : "rapid",
        "brand" : "Fiasp"
      }
    },
    "origin" : {
      "id" : "ab0a722d639669875017a899a5214677:basal/automated",
      "name" : "com.apple.dt.xctest.tool",
      "type" : "application",
      "version" : "1.0.0"
    },
    "payload" : {
      "deliveredUnits" : 0.5,
      "syncIdentifier" : "18CF3948-0B3D-4B12-8BFE-14986B0E6784"
    },
    "rate" : 1.5,
    "scheduleName" : "Default",
    "suppressed" : {
      "deliveryType" : "scheduled",
      "rate" : 2,
      "scheduleName" : "Default",
      "type" : "basal"
    },
    "time" : "2020-01-02T03:00:23.000Z",
    "type" : "basal"
  }
]
"""
        )
    }

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder.tidepool
        encoder.outputFormatting.insert(.prettyPrinted)
        return encoder
    }()

    private static let dateFormatter = ISO8601DateFormatter()
}

class DoseEntrySelectorTests: XCTestCase {
    func testSelectorBasalAutomatic() {
        let doseEntry = basalDoseEntry(automatic: true)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:basal/automated"))])
    }

    func testSelectorBasalManual() {
        let doseEntry = basalDoseEntry(automatic: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:basal/scheduled"))])
    }

    func testSelectorBasalMatchesUploadedDatum() {
        for automatic in [true, false, nil] {
            let doseEntry = basalDoseEntry(automatic: automatic)
            let data = doseEntry.data(for: "2B03D96C-6F5D-4140-99CD-80C3E64D6011", hostIdentifier: "com.apple.dt.xctest.tool", hostVersion: "1.0.0")
            XCTAssertEqual(doseEntry.selectors.map { $0.origin?.id }, data.map { $0.origin?.id }, "automatic: \(String(describing: automatic))")
        }
    }

    private func basalDoseEntry(automatic: Bool?) -> DoseEntry {
        DoseEntry(type: .basal,
                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:25:23Z")!,
                  value: 0.75,
                  unit: .units,
                  decisionId: nil,
                  deliveredUnits: nil,
                  description: "Test Basal Dose",
                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                  insulinType: .novolog,
                  automatic: automatic,
                  manuallyEntered: false)
    }

    func testSelectorBolusManuallyEntered() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: false,
                                  manuallyEntered: true)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:insulin"))])
    }

    func testSelectorBolusManual() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: false,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:bolus/normal"))])
    }

    func testSelectorBolusAutomatic() {
        let doseEntry = DoseEntry(type: .bolus,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:00:53Z")!,
                                  value: 4.25,
                                  unit: .units,
                                  decisionId: nil,
                                  deliveredUnits: 3.5,
                                  description: "Test Bolus Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: .apidra,
                                  automatic: true,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:bolus/automated"))])
    }

    func testSelectorResume() {
        let doseEntry = DoseEntry(type: .resume,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  value: 0,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Resume Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: nil,
                                  insulinType: nil,
                                  automatic: true,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [])
    }

    func testSelectorSuspend() {
        let doseEntry = DoseEntry(type: .suspend,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:30:23Z")!,
                                  value: 0,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: nil,
                                  description: "Test Suspend Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  automatic: true,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:basal/suspend"))])
    }

    func testSelectorTempBasalManual() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  automatic: false,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:basal/temp"))])
    }

    func testSelectorTempBasalAutomatic() {
        let doseEntry = DoseEntry(type: .tempBasal,
                                  startDate: Self.dateFormatter.date(from: "2020-01-02T03:00:23Z")!,
                                  endDate: Self.dateFormatter.date(from: "2020-01-02T03:20:23Z")!,
                                  value: 1.5,
                                  unit: .unitsPerHour,
                                  decisionId: nil,
                                  deliveredUnits: 0.5,
                                  description: "Test Temp Basal Dose",
                                  syncIdentifier: "18CF3948-0B3D-4B12-8BFE-14986B0E6784",
                                  scheduledBasalRate: LoopQuantity(unit: .internationalUnitsPerHour, doubleValue: 2.0),
                                  insulinType: .fiasp,
                                  manuallyEntered: false)
        XCTAssertEqual(doseEntry.selectors, [TDatum.Selector(origin: TDatum.Selector.Origin(id: "ab0a722d639669875017a899a5214677:basal/automated"))])
    }

    func testOverlayAutomationHistory_NoAutomationHistory() {
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: Date(), endDate: Date().addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let result = doses.overlayAutomationHistory([])

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].automatic, true) // Default to true when no automation history
    }

    func testOverlayAutomationHistory_SingleAutomationPeriod() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(3600), value: false)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].automatic, false)
    }

    func testOverlayAutomationHistory_MultipleAutomationPeriods() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(1800), value: false),
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(1800), endDate: now.addingTimeInterval(3600), value: true)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].automatic, false)
        XCTAssertEqual(result[1].automatic, true)
    }

    func testOverlayAutomationHistory_PartialOverlap() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(1800), endDate: now.addingTimeInterval(4800), value: false)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].automatic, true)
        XCTAssertEqual(result[1].automatic, false)
    }


    func testOverlayAutomationHistory_NonBasalDoses() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .bolus, startDate: now, endDate: now.addingTimeInterval(300), value: 2.0, unit: .unitsPerHour, decisionId: nil, automatic: nil, manuallyEntered: false, isMutable: false),
            DoseEntry(type: .basal, startDate: now.addingTimeInterval(300), endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(3600), value: false)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertNil(result[0].automatic) // Bolus dose should remain unchanged
        XCTAssertEqual(result[1].automatic, false)
    }

    func testOverlayAutomationHistory_PreexistingAutomationFlag() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, automatic: true, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(3600), value: false)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].automatic, true) // Should not change preexisting automation flag
    }

    func testOverlayAutomationHistory_DeliveredUnitsAdjustment() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, deliveredUnits: 1.0, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: false)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(1800), value: false),
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(1800), endDate: now.addingTimeInterval(3600), value: true)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].deliveredUnits!, 0.5, accuracy: 0.001)
        XCTAssertEqual(result[0].automatic, false)
        XCTAssertEqual(result[1].deliveredUnits!, 0.5, accuracy: 0.001)
        XCTAssertEqual(result[1].automatic, true)
    }

    func testOverlayAutomationHistory_MutableDose() {
        let now = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, deliveredUnits: 1.0, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: true)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(1800), value: false),
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(1800), endDate: now.addingTimeInterval(3600), value: true)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].deliveredUnits!, 0.5, accuracy: 0.001)
        XCTAssertEqual(result[0].automatic, false)
        XCTAssertEqual(result[0].duration, TimeInterval(minutes: 30))
        XCTAssertFalse(result[0].isMutable)
        XCTAssertEqual(result[1].deliveredUnits!, 0.5, accuracy: 0.001)
        XCTAssertEqual(result[1].automatic, true)
        XCTAssertEqual(result[1].duration, TimeInterval(minutes: 30))
        XCTAssertTrue(result[1].isMutable)
    }

    // LOOP-5321: closed loop turned off while a scheduled basal is in progress
    func testOverlayAutomationHistory_MutableDoseStartedBeforeAutomationDisabled() {
        let toggle = Date()
        let doses: [DoseEntry] = [
            DoseEntry(type: .basal, startDate: toggle.addingTimeInterval(-2), endDate: toggle.addingTimeInterval(.hours(3)), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "BasalRateSchedule test", automatic: nil, manuallyEntered: false, isMutable: true)
        ]
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: toggle.addingTimeInterval(-2), endDate: toggle, value: true),
            AbsoluteScheduleValue(startDate: toggle, endDate: toggle.addingTimeInterval(.hours(3)), value: false)
        ]

        let result = doses.overlayAutomationHistory(automationHistory)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].automatic, true)
        XCTAssertEqual(result[0].endDate, toggle)
        XCTAssertFalse(result[0].isMutable)
        XCTAssertEqual(result[1].automatic, false)
        XCTAssertEqual(result[1].startDate, toggle)
        XCTAssertTrue(result[1].isMutable)
    }

    // Segments uploaded while a dose is mutable must keep their identity once it is finalized, so the backend updates them in place
    func testOverlayAutomationHistory_MutableDoseSegmentsMatchFinalizedDose() {
        let now = Date()
        let automationHistory: [AbsoluteScheduleValue<Bool>] = [
            AbsoluteScheduleValue(startDate: now, endDate: now.addingTimeInterval(1200), value: true),
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(1200), endDate: now.addingTimeInterval(2400), value: false),
            AbsoluteScheduleValue(startDate: now.addingTimeInterval(2400), endDate: now.addingTimeInterval(3600), value: true)
        ]
        let mutableDose = DoseEntry(type: .basal, startDate: now, endDate: now.addingTimeInterval(3600), value: 1.0, unit: .unitsPerHour, decisionId: nil, syncIdentifier: "test", automatic: nil, manuallyEntered: false, isMutable: true)
        var finalizedDose = mutableDose
        finalizedDose.isMutable = false
        finalizedDose.deliveredUnits = 1.0

        let mutableResult = [mutableDose].overlayAutomationHistory(automationHistory)
        let finalizedResult = [finalizedDose].overlayAutomationHistory(automationHistory)

        XCTAssertEqual(mutableResult.count, 3)
        XCTAssertEqual(mutableResult.map { $0.syncIdentifier }, finalizedResult.map { $0.syncIdentifier })
        XCTAssertEqual(mutableResult.map { $0.startDate }, finalizedResult.map { $0.startDate })
        XCTAssertEqual(mutableResult.map { $0.automatic }, finalizedResult.map { $0.automatic })
        XCTAssertEqual(mutableResult.map { $0.isMutable }, [false, false, true])
    }


    private static let dateFormatter = ISO8601DateFormatter()
}
