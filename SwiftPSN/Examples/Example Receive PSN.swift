//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation


class ExamplePSNReceiver: ObservableObject {
  
  let server: PSNReceiver
  
  init() {
      self.server = PSNReceiver()
      self.server.start()
      self.server.delegate = PSNHandler()
  }
}
