//
//  PSNClient.swift
//  SwiftPSN
//
//  Created by Matilda Koli on 26/06/2025.
//

import Foundation


@objc open class PSNSender: NSObject {
  
  open var address: String {
    didSet {
      _ = client.close()
      client = UDPClient(addr: address, port: port)
    }
  }
  
  open var port: Int {
    didSet {
      _ = client.close()
      client = UDPClient(addr: address, port: port)
    }
  }
  
  var client: UDPClient
  
  public init(address: String, port: Int){
    print("init client")
    self.address = address
    self.port = port
    client = UDPClient(addr: address, port: port)
    client.enableBroadcast()
  }
  
  open func send(_ element: PSNElement){
    let data = element.data
    if data.count > 1500 {
      print("Packet is too large. Must be smaller than 1500 bytes")
    } else {
      let (_, str) = client.send(data:data)
//      if str != "send success" {
//        print(str)
//      }
    }
  }

  deinit {
    _ = client.close()
  }
}
