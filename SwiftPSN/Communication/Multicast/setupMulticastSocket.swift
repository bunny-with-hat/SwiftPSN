//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

public enum SocketError: LocalizedError {
  case creationFail
  case enableLoopbackFail
  case reuseOptionFail(String)
  case bindingFail
  case multicastGroupFail
  case setupFail
  
  public var errorDescription: String? {
    switch self {
      case .creationFail:
        "Failed to create socket"
      case .enableLoopbackFail:
        "Failed to enable multicast loopback"
      case .reuseOptionFail(let reason):
        "Failed to set reuse option: \(reason)"
      case .bindingFail:
        "Failed to bind socket"
      case .multicastGroupFail:
        "Failed to join multicast group"
      case .setupFail:
        "Failed to setup"
    }
  }
  
  public var recoverySuggestion: String? {
    "Check your network settings"
  }
  
}


// TODO: MAKE THIS MORE MANAGEABLE AND LESS TRIGGER HAPPY (!!!)

func setupMulticastSocket(urlUdp : String, portUdp : String) throws -> Int32 {
  let multicastAddress = urlUdp
  let multicastPort: UInt16 = UInt16(portUdp) ?? 0
  // Create a UDP socket
  let socketFileDescriptor = socket(AF_INET, SOCK_DGRAM, 0)
  guard socketFileDescriptor != -1 else {
    print("Failed to create socket")
    throw SocketError.creationFail
   // exit(1)
  }
  // Enable multicast loopback
  var loop: UInt32 = 1
  guard setsockopt(socketFileDescriptor, IPPROTO_IP, IP_MULTICAST_LOOP, &loop, socklen_t(MemoryLayout<UInt32>.size)) != -1 else {
    print("Failed to enable multicast loopback")
    throw SocketError.enableLoopbackFail
   // exit(1)
  }
  
  var reuseFlag: Int32 = 1
  let reuseOption = withUnsafePointer(to: &reuseFlag) { ptr in
    return UnsafeRawPointer(ptr).assumingMemoryBound(to: Int32.self)
  }
  
  if setsockopt(socketFileDescriptor, SOL_SOCKET, SO_REUSEPORT, reuseOption, socklen_t(MemoryLayout<Int32>.size)) == -1 {
    print("Error setting SO_REUSEPORT: \(String(describing: strerror(errno)))")
    throw SocketError.reuseOptionFail("SO_REUSEPORT \(String(describing: strerror(errno)))")
   // return -1
  }
  
  if setsockopt(socketFileDescriptor, SOL_SOCKET, SO_REUSEADDR, reuseOption, socklen_t(MemoryLayout<Int32>.size)) == -1 {
    print("Error setting SO_REUSEADDR: \(String(describing: strerror(errno)))")
    throw SocketError.reuseOptionFail("SO_REUSEADDR \(String(describing: strerror(errno)))")
  //  return -1
  }
  
  // Bind the socket to a specific address and port
  var socketAddress = sockaddr_in()
  socketAddress.sin_len = __uint8_t(MemoryLayout<sockaddr_in>.size)
  socketAddress.sin_family = sa_family_t(AF_INET)
  socketAddress.sin_port = multicastPort.bigEndian
  socketAddress.sin_addr.s_addr = CFSwapInt32HostToBig(INADDR_ANY)
  
  try withUnsafePointer(to: &socketAddress) { pointer in
    let bindResult = pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { addrPointer in
      bind(socketFileDescriptor, addrPointer, socklen_t(MemoryLayout<sockaddr_in>.size))
    }
    guard bindResult != -1 else {
      print("Failed to bind socket")
      throw SocketError.bindingFail
   //   exit(1)
    }
  }
  
  // Join the multicast group
  var multicastRequest = ip_mreq()
  multicastRequest.imr_multiaddr.s_addr = inet_addr(multicastAddress)
  multicastRequest.imr_interface.s_addr = CFSwapInt32HostToBig(INADDR_ANY)
  
  guard setsockopt(socketFileDescriptor, IPPROTO_IP, IP_ADD_MEMBERSHIP, &multicastRequest, socklen_t(MemoryLayout<ip_mreq>.size)) != -1 else {
    print("Failed to join multicast group")
    throw SocketError.multicastGroupFail
   // exit(1)
  }

 
  return socketFileDescriptor
}
