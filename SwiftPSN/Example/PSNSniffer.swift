//
//  PSNSniffer.swift
//  SwiftPSN
//
//  Created by Matilda Koli on 03/08/2026.
//

import Foundation
import Network

public protocol PSNSnifferReceiverDelegate: AnyObject {
  func didReceiveSender(_ msg: NWConnectionGroup.Message)
  func didReceiveInfoPacket(_ infoPacket: PsnInfoPacket)
  func didReceiveDataPacket(_ dataPacket: PsnDataPacket)
}

public protocol PSNSnifferDelegate: AnyObject {
  func handleStateChange(_ newState: NWConnectionGroup.State)
  func handleError(_ error: SnifferError)
}



open class PSNSniffer {
  var address: String
  var port: Int
  open var group: NWConnectionGroup?
  open var delegate: PSNSnifferDelegate?
  open var receiverDelegate: PSNSnifferReceiverDelegate?
  
  public init(address: String = "236.10.10.10", port: Int = 56565) {
    self.address = address
    self.port = port
  }
  
  deinit {
    print("sniffer deinitialising")
  }
  
  public func initialiseGroup(address: String = "236.10.10.10", port: Int = 56565) {
    
    let hostName = NWEndpoint.Host(address)
    guard let hostPort = NWEndpoint.Port(rawValue: UInt16(port)) else {
      print("host port failure")
      self.delegate?.handleError(SnifferError.hostPortFail)
      return
    }
    let endpoint = NWEndpoint.hostPort(host: hostName, port: hostPort)
    
    guard let multicast = try? NWMulticastGroup(for: [endpoint]) else {
      print("multicast group failure")
      self.delegate?.handleError(SnifferError.multicastGroupFail)
      return
    }
    
    let group = NWConnectionGroup(with: multicast, using: .udp)
    
    group.setReceiveHandler(maximumMessageSize: 16384, rejectOversizedMessages: true) { (message, content, isComplete) in
      guard let content, self.receiverDelegate != nil else { return }
      DispatchQueue.global().async{
        self.decodePacket(message, content)
      }
    }
    
    group.stateUpdateHandler = { (newState) in
      self.delegate?.handleStateChange(newState)
    }
    
    self.group = group
    return
  }
  

  public func send(_ element: PSNElement) {
    guard let group = self.group else { return }
    let data = element.data
    if data.count > 1500 {
      print("Packet is too large. Must be smaller than 1500 bytes")
    } else {
      group.send(content: data) { error in
        if let error {
          self.delegate?.handleError(SnifferError.sendFail(error))
        }
      }
    }
  }
  
  func decodePacket(_ msg: NWConnectionGroup.Message, _ data: Data) {
    autoreleasepool{
      
      DispatchQueue.main.async {
        self.receiverDelegate?.didReceiveSender(msg)
      }
      
      guard let _ = getPacketID(data) else {
        print("Could not get packet id")
        return
      }
      
      let (packet_id, packet_buffer, _) = parseChunk(data)
      
      if packet_id == 0x6756 {
        // INFO PACKET
        if let newInfoPacket = parseInfoPacket(packet_buffer) {
          
          DispatchQueue.main.async {
            self.receiverDelegate?.didReceiveInfoPacket(newInfoPacket)
          }
        } else {
          print("Trouble parsing info packet")
        }
      } else if packet_id == 0x6755 {
        // DATA PACKET
        if let newDataPacket = parseDataPacket(packet_buffer) {
          
          DispatchQueue.main.async {
            self.receiverDelegate?.didReceiveDataPacket(newDataPacket)
          }
          
        } else {
          print("Trouble parsing data packet")
        }
      } else {
        print("Received something that doesn't match either packet type")
      }
      
    }
  }
  
}


extension NWConnectionGroup.State {
  
  public var title: String {
    switch self {
      case .setup:
        "Setup"
      case .waiting(let nWError):
        "Waiting: \(nWError.localizedDescription)"
      case .ready:
        "Ready"
      case .failed(let nWError):
        "Failed: \(nWError.localizedDescription)"
      case .cancelled:
        "Cancelled"
      @unknown default:
        "Unknown"
    }
  }
}

