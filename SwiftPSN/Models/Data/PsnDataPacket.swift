//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

struct SetOfTrackers {
  var trackers: [PsnTrackerData]
  
  var totalDataSize: Int {
    var size: Int = 0
    for tracker in trackers {
      size += tracker.chunkBytes.count
    }
    return size
  }
}

// Generate Multiple Frames if Necessary
public func generateDataPackets(timestamp: UInt64, trackers: [PsnTrackerData], frameId: UInt8) -> [PsnDataPacket] {
  var retArr: [PsnDataPacket] = []
  
  var remainingTrackers: [PsnTrackerData] = trackers
  var trackerArray: [[PsnTrackerData]] = []
  
  while !remainingTrackers.isEmpty {
    
    let (newSet, trackerCount) = createTrackerArray(remainingTrackers)
    trackerArray.append(newSet.trackers)
    remainingTrackers = Array(remainingTrackers.dropFirst(trackerCount))
    
  }
  
  let totalFrameCount: UInt8 = UInt8(trackerArray.count)
//  var frameId: UInt8 = 1
  
  for trackers in trackerArray {
    let packetInfo = PsnInfo(timestamp: timestamp, frame_id: frameId, frame_packet_count: totalFrameCount)
    retArr.append(PsnDataPacket(info: packetInfo, trackers: trackers))
  }
  
  return retArr
}


func createTrackerArray(_ remainingTrackers: [PsnTrackerData]) -> (SetOfTrackers, Int) {
  
  var newSet: SetOfTrackers = SetOfTrackers(trackers: [])
  var trackerCount = 1
  while newSet.totalDataSize < 1450 {
    for someTracker in remainingTrackers {
      if someTracker.chunkBytes.count + newSet.totalDataSize <= 1450 {
        newSet.trackers.append(someTracker)
        trackerCount += 1
      } else {
        break
      }
    }
    break
  }
  
  return (newSet, trackerCount)
  
}

public class PsnDataPacket: PSNElement {
  public var info: PsnInfo
  public var trackers: [PsnTrackerData]
  
  // INITIALISE FOR SENDING
  public init(initialTime: Date, trackers: [PsnTrackerData], frameId: UInt8) {
    self.info = PsnInfo(timestamp: getTimestamp(initial: initialTime, current: Date()), frame_id: frameId, frame_packet_count: UInt8(1))
    self.trackers = trackers
  }
  
  // INITIALISE FROM RECEIVING
  public init(info: PsnInfo, trackers: [PsnTrackerData]) {
    self.info = info
    self.trackers = trackers
  }
  
  public var data: Data {
    
    var totalPacketData: [UInt8] = []
    
    // TRACKERS
    var trackerListData: [UInt8] = []
    
    for tracker in trackers {
      trackerListData.append(contentsOf: tracker.chunkBytes)
    }
    
    
    // TRACKER LIST
    var trackerData: [UInt8] = []
    
    var trackerListID: UInt16 = UInt16(0x0001).littleEndian
    let listIdArray = withUnsafeBytes(of: &trackerListID, Array.init)
    trackerData.append(contentsOf: listIdArray)
    
    let trackerDataCount = trackerListData.count
    var trackerDataLength = UInt16(trackerDataCount).littleEndian
    trackerDataLength |= UInt16(1).littleEndian << 15
    let trackerDataLengthArr = withUnsafeBytes(of: &trackerDataLength, Array.init)
    
    trackerData.append(contentsOf: trackerDataLengthArr)
    trackerData.append(contentsOf: trackerListData)
    
    
    // HEADER
    let headerDataArray: [UInt8] = info.chunkBytes
    
    
    // ROOT CHUNK
    var infoPacketId = UInt16(0x6755).littleEndian
    let packetIdData = withUnsafeBytes(of: &infoPacketId, Array.init)
    totalPacketData.append(contentsOf: packetIdData)
    
    var totalPacketLength: UInt16 = UInt16(trackerData.count + headerDataArray.count).littleEndian
    totalPacketLength |= UInt16(1).littleEndian << 15
    let packetLengthData = withUnsafeBytes(of: &totalPacketLength, Array.init)
    totalPacketData.append(contentsOf: packetLengthData)
    
    totalPacketData.append(contentsOf: headerDataArray)
    totalPacketData.append(contentsOf: trackerData)
    
    // print("total data count: \(totalPacketData.count)")
    return Data(totalPacketData)
  }
}


