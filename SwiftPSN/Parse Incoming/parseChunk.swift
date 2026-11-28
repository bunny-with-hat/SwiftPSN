//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

func parseChunk(_ buffer: Data) -> (chunkId: UInt16, chunk_buffer: Data, rest: Data?) {
  
  if buffer.count > 3 {
    
    let idData = buffer.subdata(in: Range(0...1))
    let chunkId: UInt16 = uint16Value(data: idData)
    
    let dataField = buffer.subdata(in: Range(2...3))
    let dataLength: UInt16 = uint16Value(data: dataField) & 0x7FFF
    
    if dataLength + 4 > buffer.count {
      print("chunk length exceeds available data")
      return (0, Data(), nil)
    }

    let chunk_buffer: Data = buffer.subdata(in: 4..<(4+Int(dataLength)))
    var rest: Data?
    
    if dataLength + 4 < buffer.count {
      rest = buffer[(4+Int(dataLength))...]
      rest = buffer.subdata(in: (4+Int(dataLength))..<buffer.count)
    }
    
    return (chunkId, chunk_buffer, rest)
    
  } else {
    print("not enough data in this chunk")
    return (0, Data(), nil)
  }
  
}
