//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation


public class PsnTrackerData {
  
  public var tracker_id: UInt16
  public var pos: PsnVector3?
  public var speed: PsnVector3?
  public var ori: PsnVector3?
  public var accel: PsnVector3?
  public var trgtpos: PsnVector3?
  public var status: Float32 = 0
  public var timestamp: UInt64 = 0
  
  // INITIALISE FOR SENDING
  public init(tracker_id: UInt16, pos: PsnVector3? = nil, speed: PsnVector3? = nil, ori: PsnVector3? = nil, accel: PsnVector3? = nil, trgtpos: PsnVector3? = nil, status: Float32 = 0, timestamp: UInt64) {
    self.tracker_id = tracker_id
    self.pos = pos
    self.speed = speed
    self.ori = ori
    self.accel = accel
    self.trgtpos = trgtpos
    self.status = status
    self.timestamp = timestamp
  }
  
  
  
  // INITIALISE FROM RECEIVING
  public init(tracker_id: UInt16) {
    self.tracker_id = tracker_id
  }
  
  var chunkBytes: [UInt8] {
    
    var newTrackerData: [UInt8] = []
    
    var idValue = tracker_id.littleEndian
    let idArray = withUnsafeBytes(of: &idValue, Array.init)
    newTrackerData.append(contentsOf: idArray)
    
    var trackerValues: [UInt8] = []
    
    let posChunk = vectorChunk(chunkId: 0x0000, vector: self.pos)
    trackerValues.append(contentsOf: posChunk)
    let speedChunk = vectorChunk(chunkId: 0x0001, vector: self.speed)
    trackerValues.append(contentsOf: speedChunk)
    let oriChunk = vectorChunk(chunkId: 0x0002, vector: self.ori)
    trackerValues.append(contentsOf: oriChunk)
    
    // STATUS
    var statusId = UInt16(0x0003).littleEndian
    let statusIdArr = withUnsafeBytes(of: &statusId, Array.init)
    trackerValues.append(contentsOf: statusIdArr)
    
    var statusLen = UInt16(4).littleEndian
    let statusLenArr = withUnsafeBytes(of: &statusLen, Array.init)
    trackerValues.append(contentsOf: statusLenArr)
    
    var statusValue = self.status.bitPattern.littleEndian
    let statusValueArr = withUnsafeBytes(of: &statusValue, Array.init)
    trackerValues.append(contentsOf: statusValueArr)
    
    let accelChunk = vectorChunk(chunkId: 0x0004, vector: self.accel)
    trackerValues.append(contentsOf: accelChunk)
    let trgtposChunk = vectorChunk(chunkId: 0x0005, vector: self.trgtpos)
    trackerValues.append(contentsOf: trgtposChunk)
    
    // TIMESTAMP
    var timeId = UInt16(0x0006).littleEndian
    let timeIdArr = withUnsafeBytes(of: &timeId, Array.init)
    trackerValues.append(contentsOf: timeIdArr)
    
    var timeLen = UInt16(8).littleEndian
    let timeLenArr = withUnsafeBytes(of: &timeLen, Array.init)
    trackerValues.append(contentsOf: timeLenArr)
    
    var time = timestamp.littleEndian
    let timeData = withUnsafeBytes(of: &time, Array.init)
    trackerValues.append(contentsOf: timeData)
    
    // BACK TO MAIN
    var trackerDataCount = UInt16(trackerValues.count).littleEndian
    let dataCountArr = withUnsafeBytes(of: &trackerDataCount, Array.init)
    newTrackerData.append(contentsOf: dataCountArr)
    
    newTrackerData.append(contentsOf: trackerValues)
    
    return newTrackerData
  }
  
}
