//
//  File.swift
//  SwiftPSN
//
//  Created by Tilly on 01/07/2025.
//

import Foundation

public class PsnVector3 {
  public var x: Float32
  public var y: Float32
  public var z: Float32
  
  public init(x: Float32 = 0, y: Float32 = 0, z: Float32 = 0) {
    self.x = x
    self.y = y
    self.z = z
  }
  
  var string: String {
    return "(\(x), \(y), \(z))"
  }
}

func psnVectorFromData(_ buffer: Data) -> PsnVector3? {
  if buffer.count > 11 {
    let xFloat = float32Value(buffer[0..<4])
    let yFloat = float32Value(buffer[4..<8])
    let zFloat = float32Value(buffer[8..<12])
    
    return PsnVector3(x: xFloat, y: yFloat, z: zFloat)
  } else {
    return nil
  }
}


func vectorChunk(chunkId: UInt16, vector: PsnVector3?) -> [UInt8] {
  
  if let vector {
    var vectorChunkArray: [UInt8] = []
    
    var vectorId: UInt16 = chunkId.littleEndian
    let idArr = withUnsafeBytes(of: &vectorId, Array.init)
    vectorChunkArray.append(contentsOf: idArr)
    
    var vectorDataLength = UInt16(12).littleEndian
    let dataLenArr = withUnsafeBytes(of: &vectorDataLength, Array.init)
    vectorChunkArray.append(contentsOf: dataLenArr)
    
    var xInt = vector.x.bitPattern.littleEndian
    let xArr = withUnsafeBytes(of: &xInt, Array.init)
    vectorChunkArray.append(contentsOf: xArr)
    
    var yInt = vector.y.bitPattern.littleEndian
    let yArr = withUnsafeBytes(of: &yInt, Array.init)
    vectorChunkArray.append(contentsOf: yArr)
    
    var zInt = vector.z.bitPattern.littleEndian
    let zArr = withUnsafeBytes(of: &zInt, Array.init)
    vectorChunkArray.append(contentsOf: zArr)
    
    return vectorChunkArray
  } else {
    return []
  }
  
}
