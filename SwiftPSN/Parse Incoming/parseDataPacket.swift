//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

func parseDataPacket(_ data: Data) -> PsnDataPacket? {
  
  var info: PsnInfo?
  var trackers: [PsnTrackerData]?
  
  var remainingData: Data? = data
  
  while remainingData != nil {
    
    let (chunk_id, chunk_buffer, remaining) = parseChunk(remainingData!)
    
    if chunk_id == 0x0000 {
      // Header Chunk
      info = parseInfoChunk(chunk_buffer)
      
    } else if chunk_id == 0x0001 {
      // Tracker List
      trackers = parseDataTrackerList(chunk_buffer)
      
    }
    
    remainingData = remaining
    
  }
  
  if let info, let trackers {
    return PsnDataPacket(info: info, trackers: trackers)
  } else {
    return nil
  }
}



func parseDataTrackerList(_ buffer: Data) -> [PsnTrackerData] {
  
  var newTrackers: [PsnTrackerData] = []
  
  var remainingData: Data? = buffer.isEmpty ? nil : buffer
  
  while remainingData != nil {
    let (tracker_id, chunk_buffer, remaining) = parseChunk(remainingData!)
    
    let newTracker: PsnTrackerData = PsnTrackerData(tracker_id: tracker_id)
        
    var currentChunkBuffer: Data? = chunk_buffer
    
    while currentChunkBuffer != nil {
      
      let (chunk_id, data_buffer, trackerRemaining) = parseChunk(currentChunkBuffer!)
      
      if data_buffer.count > 0 {
        
        if chunk_id == 0x0000 {
          // Position
          newTracker.pos = psnVectorFromData(data_buffer)
        } else if chunk_id == 0x0001 {
          // Speed
          newTracker.speed = psnVectorFromData(data_buffer)
        } else if chunk_id == 0x0002 {
          // origin
          newTracker.ori = psnVectorFromData(data_buffer)
        } else if chunk_id == 0x0003 {
          // Status
          if data_buffer.count > 3 {
            let statusData = data_buffer[0...3]
            newTracker.status = float32Value(statusData)
          }
        } else if chunk_id == 0x0004 {
          // accel
          newTracker.accel = psnVectorFromData(data_buffer)
        } else if chunk_id == 0x0005 {
          // trgtpos
          newTracker.trgtpos = psnVectorFromData(data_buffer)
        } else if chunk_id == 0x0006 {
          // timestamp
          if data_buffer.count > 7 {
            let timestampData = data_buffer[0...7]
            newTracker.timestamp = uint64Value(data: timestampData)
          }
        }
      }
      currentChunkBuffer = trackerRemaining
      
    }
    newTrackers.append(newTracker)
    //print("\(newTrackers.count)")
    remainingData = remaining
  }
  
  return newTrackers
}
