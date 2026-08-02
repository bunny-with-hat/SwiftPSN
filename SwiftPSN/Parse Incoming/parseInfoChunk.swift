//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

func parseInfoChunk(_ buffer: Data) -> PsnInfo? {
  
  if buffer.count > 11 {
    
    let timestampData = buffer[0...7]
    let timestamp: UInt64 = uint64Value(data: timestampData)
    
    let vHigh: UInt8 = UInt8(buffer[8])
    let vLow: UInt8 = UInt8(buffer[9])
    let frameId: UInt8 = UInt8(buffer[10])
    let framePacketCount: UInt8 = UInt8(buffer[11])
    
    return PsnInfo(timestamp: timestamp, version_high: vHigh, version_low: vLow, frame_id: frameId, frame_packet_count: framePacketCount)
    
  } else {
    print("info chunk not enough data")
    return nil
  }
  
}
