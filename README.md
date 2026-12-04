# SwiftPSN
SwiftPSN is an open-source Swift-based tool for working with [PosiStageNet](https://posistage.net) data. It exists because I was too stubborn to learn how to bridge the existing C++ implementation. 

Contains methods and data types for parsing Data to and from the basic structures outlined in the PSN specification, as well as for creating packets for transmitting PSN and parsing incoming streams of PSN data. *The specific method by which you actually receive and transmit these packets over a network is not the primary aim of this tool.*

Zero AI has been used in any of this - this is 100% natural stupidity.

### Getting Started
Included is a very basic example of a class which uses the [Network](https://developer.apple.com/documentation/network) framework to receive and broadcast UDP messages.

### Project Status and Contributing
I developed this specifically for the [PSN Wizard](https://psnwizard.com) app, and it does pretty much exactly what I needed. There's no active ongoing development happening, but if someone with a stronger foundation in computer science than me would like to contribute, drop me an email at [hello@psnwizard.com](mailto:hello@psnwizard.com).

### License
MIT license - see the LICENSE file for details.
