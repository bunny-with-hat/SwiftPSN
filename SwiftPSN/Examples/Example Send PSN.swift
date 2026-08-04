//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation
import Combine

public class ExamplePSNSender: ObservableObject {
  
  let client: PSNSender
  
  var startDate: Date
  var serverName: String
  
  var currentInfoFrameId: UInt8 = 0
  var currentDataFrameId: UInt8 = 0
  
  public init(clientIp: String = "127.0.0.1", clientPort: Int = 5004, serverName: String) {
    self.client = PSNSender(address: clientIp, port: clientPort)
    self.startDate = Date()
    self.serverName = serverName
  }
  
  let testInfoTrackers: [PsnTrackerInfo] = [
    PsnTrackerInfo(tracker_id: 1, tracker_name: "Axis 1"),
    PsnTrackerInfo(tracker_id: 2, tracker_name: "Axis 2"),
    PsnTrackerInfo(tracker_id: 3, tracker_name: "Axis 3"),
  ]
  
  var infoTimer: Timer?
  var dataTimer: Timer?
  var dataCount: Float32 = 0
  
  @Published public var isSending: Bool = false
  
  
  public func startSending() {
    self.isSending = true
    infoTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(fireInfoTimer), userInfo: nil, repeats: true)
    dataTimer = Timer.scheduledTimer(timeInterval: 0.05, target: self, selector: #selector(fireDataTimer), userInfo: nil, repeats: true)
    
  }
  
  public func stopSending() {
    self.isSending = false
    self.dataCount = 0
    infoTimer?.invalidate()
    dataTimer?.invalidate()
  }
  
  @objc func fireInfoTimer() {
    let newInfoPacket = PsnInfoPacket(initialTime: startDate, name: serverName, trackers: testInfoTrackers, frameId: currentInfoFrameId)
    if currentInfoFrameId < 255 {
      currentInfoFrameId += 1
    } else {
      currentInfoFrameId = 0
    }
    
    self.client.send(newInfoPacket)
  }
  
  @objc func fireDataTimer() {
    self.dataCount += 0.1
    let newTimestamp = getTimestamp(initial: startDate, current: Date())
    let testDataTrackers: [PsnTrackerData] = [
      PsnTrackerData(tracker_id: UInt16(1), pos: PsnVector3(x: 0.0 + self.dataCount), speed: PsnVector3(x: 0.1), timestamp: newTimestamp),
      
      PsnTrackerData(tracker_id: UInt16(2), pos: PsnVector3(x: 0.0 + 2*self.dataCount), speed: PsnVector3(x: 0.2), timestamp: newTimestamp),
      
      PsnTrackerData(tracker_id: UInt16(3), pos: PsnVector3(x: 0.0 + 3*self.dataCount), speed: PsnVector3(x: 0.3), timestamp: newTimestamp)
    ]
    let newDataPacket = PsnDataPacket(initialTime: startDate, trackers: testDataTrackers, frameId: currentDataFrameId)
    
    if currentDataFrameId < 255 {
      currentDataFrameId += 1
    } else {
      currentDataFrameId = 0
    }
    
    self.client.send(newDataPacket)
  }
  
}
