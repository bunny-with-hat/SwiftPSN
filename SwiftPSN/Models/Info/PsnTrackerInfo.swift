//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

public class PsnTrackerInfo {
  
  public var tracker_id: UInt16
  public var tracker_name: String
  
  public init(tracker_id: UInt16, tracker_name: String) {
    self.tracker_id = tracker_id
    self.tracker_name = tracker_name
  }
  
  var chunkBytes: [UInt8] {
    
    var newTrackerData: [UInt8] = []
    
    let encodedTrackerName = tracker_name.data(using: .utf8)!
    let trackerNameLength = encodedTrackerName.count
    
    var idValue = tracker_id.littleEndian
    let idArray = withUnsafeBytes(of: &idValue, Array.init)
    
    newTrackerData.append(contentsOf: idArray)
    
    var shiftedDataLength: UInt16 = UInt16(trackerNameLength + 4).littleEndian
    shiftedDataLength |= UInt16(1).littleEndian << 15
    let dataLengthArray = withUnsafeBytes(of: &shiftedDataLength, Array.init)
    newTrackerData.append(contentsOf: dataLengthArray)
    
    var infoTrackerID: UInt16 = UInt16(0x0000).littleEndian
    let psnIdArray = withUnsafeBytes(of: &infoTrackerID, Array.init)
    newTrackerData.append(contentsOf: psnIdArray)
    
    var shiftedNameLength: UInt16 = UInt16(trackerNameLength).littleEndian
    let nameLengthArray = withUnsafeBytes(of: &shiftedNameLength, Array.init)
    newTrackerData.append(contentsOf: nameLengthArray)
    
    newTrackerData.append(contentsOf: encodedTrackerName)
    
    return newTrackerData
  }
  
}

