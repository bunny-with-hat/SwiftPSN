//
//  SocketError.swift
//  SwiftPSN
//
//  Created by Matilda Koli on 02/08/2026.
//

import Foundation

public enum SocketError: LocalizedError {
  case creationFail
  case enableLoopbackFail
  case reuseOptionFail(String)
  case bindingFail
  case multicastGroupFail
  case broadcastFail
  case sigPipeFail
  case setupFail
  case failedToClose
  case failedToSend
  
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
      case .broadcastFail:
        "Failed to setup broadcast"
      case .sigPipeFail:
        "Failed to set NoSigPipe option"
      case .setupFail:
        "Failed to setup"
      case .failedToClose:
        "Failed to close the client"
      case .failedToSend:
        "Failed to send data"
    }
  }
  
  public var recoverySuggestion: String? {
    "Check your network settings"
  }
  
}
