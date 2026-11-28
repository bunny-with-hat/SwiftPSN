# SwiftPSN

SwiftPSN is a Swift-based tool for working with [PosiStageNet](https://posistage.net) data. It exists because I was too stubborn to learn how to bridge the existing C++ implementation. 

Contains methods and data types for parsing Data to and from the basic structures outlined in the PSN specification, as well as for creating packets for transmitting PSN and parsing incoming streams of PSN data.

**NOTE:** the specific method by which you actually receive and transmit these packets over a network is not the primary aim of this tool. 

### Getting Started
Included is a very basic example of a class which uses the [Network](https://developer.apple.com/documentation/network) framework to receive and broadcast UDP messages.

### Contributing
If someone with a stronger foundation in computer science would like to contribute, drop me an email at [hello@psnwizard.com](mailto:hello@psnwizard.com).

### License
MIT license - see the [LICENSE.md]() file for details.

