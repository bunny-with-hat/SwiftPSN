//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

class PSNHandler: PSNReceiverDelegate {
  func didReceiveAddress(_ addrData: Data?, _ portNum: UInt16) {
    print("Received sender address data")
  }
  
  func didReceiveInfoPacket(_ infoPacket: PsnInfoPacket) {
    print("Received info packet")
  }
  
  func didReceiveDataPacket(_ dataPacket: PsnDataPacket) {
    print("Received data packet")
  }
  
}

public protocol PSNReceiverDelegate: AnyObject {
  func didReceiveAddress(_ addrData: Data?, _ portNum: UInt16)
  func didReceiveInfoPacket(_ infoPacket: PsnInfoPacket)
  func didReceiveDataPacket(_ dataPacket: PsnDataPacket)
}

extension PSNReceiverDelegate {
  public func didReceiveAddress(_ addrData: Data?, _ portNum: UInt16){}
  public func didReceiveInfoPacket(_ infoPacket: PsnInfoPacket){ }
  public func didReceiveDataPacket(_ dataPacket: PsnDataPacket){ }
}


open class PSNReceiver {
  
  open var delegate: PSNReceiverDelegate?
  open var running = false
  open var socketError: SocketError?
  
  var socketFD: Int32
  let bufferSize = 1500
  
  public init(ip: String = "236.10.10.10", port: String = "56565") {
    do {
      try self.socketFD = setupMulticastSocket(urlUdp: ip, portUdp: port)
      print("Multicast socket set up successfully.")
      self.socketError = nil
      
      run()
    } catch let error as SocketError {
      print("Failed to set up multicast socket: \(error.localizedDescription)")
      self.socketError = error
      self.socketFD = -1
    } catch {
      print("Bigger problem")
      exit(1)
    }
  }
  
  open func start(){
    guard socketError == nil else {
      return
    }
    running = true
  }
  
  open func stop(){
    running = false
  }
  
  func run() {
    DispatchQueue.global().async{
      
      var buffer = [UInt8](repeating: 0, count: self.bufferSize)
      //   var info = sockaddr_storage()
      var src_addr = sockaddr_in()
      var len = socklen_t(MemoryLayout<sockaddr_in>.size)
      
      while true {
        withUnsafeMutablePointer(to: &src_addr, { (pinfo) -> () in
          
          let paddrs = UnsafeMutableRawPointer(pinfo).assumingMemoryBound(to: Darwin.sockaddr.self)
          
          let received = recvfrom(self.socketFD, &buffer, buffer.count, 0, paddrs, &len)
          
          let addrsCharsMaybe = inet_ntoa(pinfo.pointee.sin_addr)
          let portCharsMaybe = pinfo.pointee.sin_port
          
          if self.running {
            if received > 3 {
              let messageData = Data(bytes: buffer, count: received)
              let addrData: Data? = (addrsCharsMaybe == nil) ? nil : Data(bytes: addrsCharsMaybe!, count: 16)
              if let adrString = String(data: addrData!, encoding: .utf8) {
                print("adrString: \(adrString)")
              }
              print("portcharsmaybe: \(portCharsMaybe)")
              let portNumFromBig = UInt16(bigEndian: portCharsMaybe)
              print("port num from big endian: \(portNumFromBig)")
              let portNumFromLittle = UInt16(littleEndian: portCharsMaybe)
              print("port num from little endian: \(portNumFromLittle)")
              self.decodePacket(messageData, addrData, portNumFromBig)
            }
          }
        })
      }
      
    }
  }
  
  func decodePacket(_ data: Data, _ addrData: Data?, _ portNum: UInt16){
    
    autoreleasepool{
      
      DispatchQueue.main.async {
        self.delegate?.didReceiveAddress(addrData, portNum)
      }
      
      guard let _ = getPacketID(data) else {
        print("Could not get packet id")
        return
      }
      
      let (packet_id, packet_buffer, _) = parseChunk(data)
      
      if packet_id == 0x6756 {
        // INFO PACKET
        if let newInfoPacket = parseInfoPacket(packet_buffer) {
          //          print("---- NEW INFO PACKET RECEIVED ----")
          //          print("System Name: \(newInfoPacket.name)")
          //          print("Number of trackers: \(newInfoPacket.trackers.count)")
          //          for tracker in newInfoPacket.trackers {
          //            print("Tracker Name: \(tracker.tracker_name)")
          //          }
          
          DispatchQueue.main.async {
            self.delegate?.didReceiveInfoPacket(newInfoPacket)
          }
        } else {
          print("Trouble parsing info packet")
        }
      } else if packet_id == 0x6755 {
        // DATA PACKET
        if let newDataPacket = parseDataPacket(packet_buffer) {
          //          print("~~~~ NEW DATA PACKET RECEIVED ~~~~")
          //          print("Number of trackers: \(newDataPacket.trackers.count)")
          //          for tracker in newDataPacket.trackers {
          //            print("Tracker ID: \(tracker.tracker_id) - Position: \(String(describing: tracker.pos?.x))")
          //          }
          
          DispatchQueue.main.async {
            self.delegate?.didReceiveDataPacket(newDataPacket)
          }
          
        } else {
          print("Trouble parsing data packet")
        }
      }
      
    }
    
  }
  
}




//open class OldPSNReceiver {
//  
//  open var delegate: PSNReceiverDelegate?
//  open var running = false
//  open var socketError: SocketError?
//  
//  var socketFD: Int32
//  let bufferSize = 1500
//  
//  public init(ip: String = "236.10.10.10", port: String = "56565") {
//    do {
//      try self.socketFD = setupMulticastSocket(urlUdp: ip, portUdp: port)
//      print("Multicast socket set up successfully.")
//      self.socketError = nil
//
//      run()
//    } catch let error as SocketError {
//      print("Failed to set up multicast socket: \(error.localizedDescription)")
//      self.socketError = error
//      self.socketFD = -1
//    } catch {
//      print("Bigger problem")
//      exit(1)
//    }
//  }
//  
//  open func start(){
//    guard socketError == nil else {
//      return
//    }
//    running = true
//  }
//  
//  open func stop(){
//    running = false
//  }
//  
//  func run() {
//    DispatchQueue.global().async{
//      
//      var buffer = [UInt8](repeating: 0, count: self.bufferSize)
//      // Reading message received
////      while true {
////        let bytesRead = recv(self.socketFD, &buffer, buffer.count, 0)
////        if self.running {
////          if bytesRead > 3 {
////            let messageData = Data(bytes: buffer, count: bytesRead)
////            self.decodePacket(messageData)
////          }
////        }
////      }
//      
//      
//      while true {
//        let bytesRead = recv(self.socketFD, &buffer, buffer.count, 0)
//        if self.running {
//          if bytesRead > 3 {
//            let messageData = Data(bytes: buffer, count: bytesRead)
//            self.decodePacket(messageData)
//          }
//        }
//      }
//    }
//  }
//  
//  func decodePacket(_ data: Data){
//    
//    autoreleasepool{
//      
//      DispatchQueue.main.async {
//        self.delegate?.didReceive(data)
//      }
//      
//      guard let _ = getPacketID(data) else {
//        print("Could not get packet id")
//        return
//      }
//      
//      let (packet_id, packet_buffer, _) = parseChunk(data)
//      
//      if packet_id == 0x6756 {
//        // INFO PACKET
//        if let newInfoPacket = parseInfoPacket(packet_buffer) {
////          print("---- NEW INFO PACKET RECEIVED ----")
////          print("System Name: \(newInfoPacket.name)")
////          print("Number of trackers: \(newInfoPacket.trackers.count)")
////          for tracker in newInfoPacket.trackers {
////            print("Tracker Name: \(tracker.tracker_name)")
////          }
//          
//          DispatchQueue.main.async {
//            self.delegate?.didReceiveInfoPacket(newInfoPacket)
//          }
//        } else {
//          print("Trouble parsing info packet")
//        }
//      } else if packet_id == 0x6755 {
//        // DATA PACKET
//        if let newDataPacket = parseDataPacket(packet_buffer) {
////          print("~~~~ NEW DATA PACKET RECEIVED ~~~~")
////          print("Number of trackers: \(newDataPacket.trackers.count)")
////          for tracker in newDataPacket.trackers {
////            print("Tracker ID: \(tracker.tracker_id) - Position: \(String(describing: tracker.pos?.x))")
////          }
//          
//          DispatchQueue.main.async {
//            self.delegate?.didReceiveDataPacket(newDataPacket)
//          }
//           
//        } else {
//          print("Trouble parsing data packet")
//        }
//      }
//      
//    }
//    
//  }
//  
//}
//
