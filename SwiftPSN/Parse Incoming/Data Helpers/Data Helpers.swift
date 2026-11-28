//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

func getPacketID(_ data: Data) -> UInt16? {
  if data.count > 1 {
    let packetId: UInt16 = uint16Value(data: data)
    return packetId
  } else {
    return nil
  }
}


public func getTimestamp(initial: Date, current: Date) -> UInt64 {
  
  let elapsedComponents = Calendar.current.dateComponents([.second, .nanosecond], from: initial, to: current)
  let secondToMicro = elapsedComponents.second! * 1000000
  let nanoToMicro = Int(lrint(Double(elapsedComponents.nanosecond!)/1000))
  
  let elapsedMicroseconds = secondToMicro + nanoToMicro
  
  return UInt64(elapsedMicroseconds).littleEndian
  
}


func uint64Value(data: Data) -> UInt64 {
  return UInt64(littleEndian: data.withUnsafeBytes { $0.load(as: UInt64.self) })
}

func uint32Value(data: Data) -> UInt32 {
  return UInt32(littleEndian: data.withUnsafeBytes { $0.load(as: UInt32.self) })
}

func uint16Value(data: Data) -> UInt16 {
  return UInt16(littleEndian: data.withUnsafeBytes { $0.load(as: UInt16.self) })
}


func float32Value(_ data: Data) -> Float32 {
  return Float32(bitPattern: UInt32(littleEndian: data.withUnsafeBytes { $0.load(as: UInt32.self) }))
}
