//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

public class PsnInfo {
  public var timestamp: UInt64 // in microseconds - 0.000001 sec
  public var version_high: UInt8 = UInt8(2)
  public var version_low: UInt8 = UInt8(3)
  public var frame_id: UInt8
  public var frame_packet_count: UInt8
  
  public init(timestamp: UInt64, version_high: UInt8 = 2, version_low: UInt8 = 3, frame_id: UInt8, frame_packet_count: UInt8) {
    self.timestamp = timestamp
    self.version_high = version_high
    self.version_low = version_low
    self.frame_id = frame_id
    self.frame_packet_count = frame_packet_count
  }
  
  var chunkBytes: [UInt8] {
    var retArray: [UInt8] = []
    
    var headerId: UInt16 = UInt16(0x0000).littleEndian
    let headerIdData = withUnsafeBytes(of: &headerId, Array.init)
    retArray.append(contentsOf: headerIdData)
    
    var headerLength: UInt16 = UInt16(12).littleEndian
    let headerLengthData = withUnsafeBytes(of: &headerLength, Array.init)
    retArray.append(contentsOf: headerLengthData)
    
    var time = timestamp.littleEndian
    let timeData = withUnsafeBytes(of: &time, Array.init)
    retArray.append(contentsOf: timeData)
    
    retArray.append(version_high.littleEndian)
    retArray.append(version_low.littleEndian)
    retArray.append(frame_id.littleEndian)
    retArray.append(frame_packet_count.littleEndian)
    
    return retArray
  }
  
}
