# SwiftPSN

SwiftPSN is a small collection of tools for working with [PosiStageNet](https://posistage.net) data using Swift. It exists because I was too stubborn to learn how to bridge the existing C++ implementation. 

Contains methods and data types for parsing Data to and from the basic structures outlined in the PSN specification, as well as for creating packets for transmitting PSN. 

Included is also an example which uses the [Network](https://developer.apple.com/documentation/network) framework to receive and broadcast UDP messages.
