//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation


public class PsnInfoPacket: PSNElement {
  public var info: PsnInfo
  public var name: String
  public var trackers: [PsnTrackerInfo]
  
  // TODO: MY FRAME ID!!!!!
  
  // INITIALISE FOR SENDING
  public init(initialTime: Date, name: String, trackers: [PsnTrackerInfo], frameId: UInt8) {
    self.info = PsnInfo(timestamp: getTimestamp(initial: initialTime, current: Date()), frame_id: frameId, frame_packet_count: UInt8(1))
    self.name = name
    self.trackers = trackers
  }
  
  // INITIALISE FOR RECEIVING
  public init(info: PsnInfo, name: String, trackers: [PsnTrackerInfo]) {
    self.info = info
    self.name = name
    self.trackers = trackers
  }
  
  
  public var data: Data {
    
    var totalPacketData: [UInt8] = []
    
    var trackerListData: [UInt8] = []
    
    for tracker in trackers {
      trackerListData.append(contentsOf: tracker.chunkBytes)
    }
    
    var trackerInfoData: [UInt8] = []
    
    var trackerListID: UInt16 = UInt16(0x0002).littleEndian
    let listIdArray = withUnsafeBytes(of: &trackerListID, Array.init)
    trackerInfoData.append(contentsOf: listIdArray)
    
    let trackerDataCount = trackerListData.count
    var encodedNameLength = UInt16(trackerDataCount).littleEndian
    encodedNameLength |= UInt16(1).littleEndian << 15
    let nameLengthArray = withUnsafeBytes(of: &encodedNameLength, Array.init)
    
    trackerInfoData.append(contentsOf: nameLengthArray)
    trackerInfoData.append(contentsOf: trackerListData)
    
    var infoSystemNameData: [UInt8] = []
    
    // let systemNameStr = "TestingSwiftPSN"
    let encodedSystemName = name.data(using: .utf8)!
    var systemNameLength = UInt16(encodedSystemName.count).littleEndian
    let sysNameLengthData = withUnsafeBytes(of: &systemNameLength, Array.init)
    
    var systemNameId: UInt16 = UInt16(0x0001).littleEndian
    let systemNameIdData = withUnsafeBytes(of: &systemNameId, Array.init)
    
    infoSystemNameData.append(contentsOf: systemNameIdData)
    infoSystemNameData.append(contentsOf: sysNameLengthData)
    infoSystemNameData.append(contentsOf: encodedSystemName)
    
    
    let headerDataArray: [UInt8] = info.chunkBytes
    
    var infoPacketId = UInt16(0x6756).littleEndian
    let packetIdData = withUnsafeBytes(of: &infoPacketId, Array.init)
    totalPacketData.append(contentsOf: packetIdData)
    
    var totalPacketLength: UInt16 = UInt16(trackerInfoData.count + infoSystemNameData.count + headerDataArray.count).littleEndian
    totalPacketLength |= UInt16(1).littleEndian << 15
    let packetLengthData = withUnsafeBytes(of: &totalPacketLength, Array.init)
    totalPacketData.append(contentsOf: packetLengthData)
    
    totalPacketData.append(contentsOf: headerDataArray)
    totalPacketData.append(contentsOf: infoSystemNameData)
    totalPacketData.append(contentsOf: trackerInfoData)
    
    // print("total data count: \(totalPacketData.count)")
    return Data(totalPacketData)
    
  }
}
