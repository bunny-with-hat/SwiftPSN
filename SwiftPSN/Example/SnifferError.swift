//
//  SnifferError.swift
//  SwiftPSN
//
//  Created by Matilda Koli on 03/08/2026.
//


import Foundation
import Network

public enum SnifferError: LocalizedError {
  case hostPortFail
  case multicastGroupFail
  case sendFail(NWError)
  
  public var errorDescription: String? {
    switch self {
      case .hostPortFail:
        "Invalid host port"
      case .multicastGroupFail:
        "Failed to join multicast group"
      case .sendFail(let nwError):
        "Failed to send message: \(nwError.localizedDescription)"
    }
  }
  
  public var recoverySuggestion: String? {
    switch self {
      case .hostPortFail:
        "Port number must be greater than 0"
      case .multicastGroupFail, .sendFail(_):
        "Check your network settings"
    }
    
  }
}