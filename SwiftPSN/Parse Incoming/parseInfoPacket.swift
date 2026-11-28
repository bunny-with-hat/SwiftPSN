//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

func parseInfoPacket(_ data: Data) -> PsnInfoPacket? {
  
  var info: PsnInfo?
  var name: String?
  var trackers: [PsnTrackerInfo]?
  
  var remainingData: Data? = data
  
  while remainingData != nil {
    
    let (chunk_id, chunk_buffer, remaining) = parseChunk(remainingData!)
    if chunk_id == 0x0000 {
      // This is the info chunk
      info = parseInfoChunk(chunk_buffer)
      
    } else if chunk_id == 0x0001 {
      // System name chunk
      name = parseSystemNameChunk(chunk_buffer)
      
    } else if chunk_id == 0x0002 {
      // Trackers Info List chunk
      trackers = parseInfoTrackerList(chunk_buffer)
    }
    
    remainingData = remaining
    
  }
  
  if let info, let name {
    return PsnInfoPacket(info: info, name: name, trackers: trackers ?? [])
  } else {
    return nil
  }
}




func parseSystemNameChunk(_ buffer: Data) -> String? {
  
  if let string = String(data: buffer, encoding: .utf8) {
    return string
  } else {
    return nil
  }
  
}


func parseInfoTrackerList(_ buffer: Data) -> [PsnTrackerInfo] {
  
  var newTrackers: [PsnTrackerInfo] = []
  
  var remainingData: Data? = buffer.isEmpty ? nil : buffer
  
  while remainingData != nil {
    
    let (tracker_id, chunk_buffer, remaining) = parseChunk(remainingData!)
    
    let (chunk_id, name_buffer, _) = parseChunk(chunk_buffer)
    
    if chunk_id == 0x0000 {
      let trackerName: String = String(decoding: name_buffer, as: UTF8.self)
      let newTrackerInfo = PsnTrackerInfo(tracker_id: tracker_id, tracker_name: trackerName)
      newTrackers.append(newTrackerInfo)
    }
    
    remainingData = remaining
  }
  
  return newTrackers
}
