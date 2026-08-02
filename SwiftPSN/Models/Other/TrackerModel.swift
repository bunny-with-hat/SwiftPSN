//
//  TrackerModel.swift
//  SwiftPSN
//
//  Created by Matilda Koli on 02/07/2025.
//

import Foundation

public class TrackerModel {
  
  var tracker_id: UInt16
  var tracker_name: String?
  var pos: PsnVector3?
  var speed: PsnVector3?
  var ori: PsnVector3?
  var accel: PsnVector3?
  var trgtpos: PsnVector3?
  var status: Float32 = 0
  var timestamp: UInt64 = 0
  
  // INTIALISE FROM PsnTrackerInfo
  public init(trackerInfo: PsnTrackerInfo) {
    self.tracker_id = trackerInfo.tracker_id
    self.tracker_name = trackerInfo.tracker_name
  }
  
  // INITIALISE FROM PsnTracker
  public init(tracker: PsnTrackerData) {
    self.tracker_id = tracker.tracker_id
    self.pos = tracker.pos
    self.accel = tracker.accel
    self.speed = tracker.speed
    self.ori = tracker.ori
    self.trgtpos = tracker.trgtpos
    self.status = tracker.status
    self.timestamp = tracker.timestamp
  }
  
  var myPsnTrackerInfo: PsnTrackerInfo {
    return PsnTrackerInfo(tracker_id: self.tracker_id, tracker_name: self.tracker_name ?? "(no name)")
  }
  
  var myPsnTracker: PsnTrackerData {
    return PsnTrackerData(tracker_id: self.tracker_id, pos: self.pos, speed: self.speed, ori: self.ori, accel: self.accel, trgtpos: self.trgtpos, status: self.status, timestamp: self.timestamp)
  }
  
}
