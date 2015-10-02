<!--
TODO 
 * Maven, 
 * asych call from server thread, 
 * question: what is protocol/transport and what are its most important implementations?
 * question: what components does the client/server have? Are they provided as library or generated code?
 * question: draw a process diagram about the handling of a method invocation by the server components.
-->

## Overview

Integrating services hosted across a network is often facilitated by Remote Procedure Call or Remote Method Invocation ([RPC / RMI](https://en.wikipedia.org/wiki/Remote_procedure_call)) middleware frameworks. Such frameworks take care of lower-level networking duties, serializing data structures across the wire, and employing a performant and reliable messaging protocol. Thus the part of client and server-side application code that actually needs to be written on a case-by-case basis can focus on application business logic instead, and implement it almost with the ease of a native procedure call within a single program. 

[Apache Thrift](https://thrift.apache.org/) is an open-source multi-platform RMI framework that:

* provides a standard textual file format **.thrift** for the declarative description of services, including
 * named service interfaces,
 * method signatures provided by each interface,
 * rich data structures describing information usable as method arguments, return values or exceptions
 * numerical identifiers to facilitate the evolution of interfaces over time while retaining compatibility. 
* provides server-side and client-side libraries on multiple platforms that serve as communication middleware for RMI.
* code generators for these platforms that derive server stubs and client stubs from the .thrift description, so that 
 * the generated thrift protocol data structures behave as native data structures in each supported programming language,
 * method invocation on the client side is as easy and similar to simple local method invocation as possible,
 * producing service code is a matter of filling in business logic in the handler method.
* is capable of operating under several different setups, such as synchronous and asynchronous network calls or file-based transfer; various protocols; various server-side workload distribution models (thread pools, non-blocking I/O, etc).

The goal of the laboratory exercise is to implement the [running example problem](https://github.com/FTSRG-CSI-2015/csi-lecture-notes/wiki/Running-Example) as a collection of communicating Thrift services. To highlight the cross-platform capabilities of Thrift, one of the tasks of the computational problem should be implemented in a non-JVM language (e.g. Python, C++, etc.), while the rest should be Java services. 

## Features of Apache Thrift

### Interface Description Language (IDL)

The first step in learning the Thrift language should be to read [tutorial.thrift](https://git-wip-us.apache.org/repos/asf?p=thrift.git;a=blob_plain;f=tutorial/tutorial.thrift) (see also the referenced [shared.thrift](https://git-wip-us.apache.org/repos/asf?p=thrift.git;a=blob_plain;f=tutorial/shared.thrift)), a detailed example file (from to the [official thrift tutorial](http://thrift.apache.org/tutorial/)) that showcases various language features. After familiarizing yourself with the basic idea of the language, you can learn more by reading the [Thrift Types overview page](http://thrift.apache.org/docs/types), and inspecting the [grammar](http://thrift.apache.org/docs/idl). 

Some important points are emphasized below.

#### Collections 

Thrift offers set, map, and list containers as parametrizable types. The code generator will map them to appropriate collection types in each supported target language. Thus `map<X,Y>` should usually be preferred to using `set<Z>` (where `Z` is a struct formed of an `X` and a `Y` field), since the resulting map in the generated code will be immediately useable for key-based lookups.

#### Type Synonyms

The thrift language allows type synonyms to be defined using the `typedef` keyword. The newly introduced type names are treated equivalently to their defining type expression. The value of using such type synonyms is that they can improve the clarity of the code by providing self-documentation. 

For example, `map<string,i64>` can be used as a parameter / field / return value type, but it is far less descriptive as the type name `StudentCreditScores`, which is defined as `typedef map<NeptunCode, AwardedCreditScore> StudentCreditScores`

#### Support for Evolution

Thrift, like several other IDL languages, is designed with the eventual evolution of the interface in mind. The general wisdom is that most struct fields should be marked as `optional` (with the possible exception of some absolutely mandatory ID fields); among other benefits (such as being able to dump partially constructed data objects to files), this enables future versions of the service to introduce new fields to the struct and deprecate older, obsolete ones; all the while retaining wire **compatibility** with older version clients and read compatibility with files serialized from previous versions of the struct. 

This level of compatibility requires a unique identifier assigned to each field of the struct to achieve serialization and deserialization compatibility across different versions of the .thrift file. Thrift employs **numerical ID**s (directly specified in the language) instead of simply using the field names as serialization identifiers; this has a number of benefits including a more concise wire format, and resilience to renaming / typo fixing. This is why it is common practice for Thrift IDL files to explicitly specify such numerical IDs as field identifiers and in other places (e.g. method parameters). It is conventional to use a consecutive sequence of ascending natural numbers; but there are use cases where non-consecutive numbers (e.g. hash values or revision codes) are preferred for various reasons.

#### Inheritance and Polymorphism

As explained in the [feature list](http://thrift.apache.org/docs/features), services can **inherit** their methods from base services, extending those with additional operations. Structs, however, do not support inheritance or polymorhism. 

To extend a struct type with new fields, once can simply define a new type that contains an instance of the base struct as one of its fields. Polymorphism can be achieved on a case-by-case basis by explicitly enumerating possibilities in a `union` type (see [description here](http://thrift.apache.org/docs/idl)), or using a combination of optional fields for more complex cases.

#### Rich Data Structures

Structs can contain other structs as fields. Such **composition** allows the creation of rich data structures. Note that if an optional field of an object is not set, no value will be stored in memory, and the field will not appear in serialized form. This saves bandwidth in the wire format, and also enables **recursive data structures**, where a struct type can directly or indirectly contain objects of the same type.

Objects and their contained objects form a strict **containment hierarchy**. This means that cross-references are not supported; the data structures that can be described by Thrift objects are trees (forests) as opposed to arbitrary graphs. One way for representing cross-links would be to use a "foreign key" attribute value at the point of reference that contains some kind of unique identifier of the referenced object; the Thrift framework, however, provides no support for the resolution of such links. 

The strict containment hierarchy is a very common property of various serialization protocols beyond Thrift (see also [JSON](http://www.json.org/), [YAML](http://yaml.org/)). There are alternatives such as [XMI](https://en.wikipedia.org/wiki/XML_Metadata_Interchange) and [RDF](https://en.wikipedia.org/wiki/Resource_Description_Framework) that offer out-of-the-box support for representing graph-like data with cross-links.

### Runtime

#### The Thrift Stack
As explained [here](http://thrift.apache.org/docs/concepts), the communication model of Thrift has numerous customizable layers.

The **TTransport** layer is responsible for transporting the byte stream representations of Thrift messages from the source to the target (client to server or vice versa). One common choice is TCP socket-based transport (e.g. `TSocket` on the client side and `TServerSocket` on the server side). Alternatives include wrapping the byte stream in an HTTP connection. Network transports can be wrapped into a `TFramedTransport` that frames messages with a length indicator (this is required in some configurations). Apart from traditional networking setups, it is also possible to use special transport layers; e.g. `TFileTransport` writes to / reads from files. 

The **TProtocol** layer is responsible for serializing Thrift data structures into byte streams (which are, in turn, delivered using the TTransport), or deserializing the same data structures back from the byte streams. The most commonly used implementation is `TBinaryProtocol`, which transmits data in a binary format, to save on bandwidth and processing time. For purposes of debugging, it may be beneficial to serialize the data structures into a human-readable format instead, using one of the JSON-based TProtocols.

#### The Thrift Client
The client stub is generated from the IDL for each target platform, and can be instantiated by specifying the transport layer and the protocol. After instantiation, the methods exposed by the service can be invoked on the client, as if it was a local method call. 

The role of the generated client is to serialize method arguments using the protocol layer, enclose them in a method invocation message, and have the transport layer delivered the message to the server. When the transport layer fetches the response of the server, the return value / exception is deserialized by the protocol layer, and the client stub can return it to the call site.

See the [Java tutorial](http://thrift.apache.org/tutorial/java) on how to assemble a Thrift client from these parts.

#### The Thrift Server
The role of the Thrift server is to ask the transport layer to listen for incoming messages, decode the byte stream of the message as a method invocation, deserialize method arguments using the protocol layer, invoke the business logic for the method, and then use the protocol layer again to serialize the return value / exception into a byte stream to be sent back using the transport. 

The above workflow is performed by generic **TServer** implementations that must be provided with the knowledge specific to the individual service (such as the signature of methods); this knowledge is contained in a **Processor** class, which is generated from the IDL. The generated Processor can be instantiated using a **Handler**, which provides the actual business logic for the method. The Handler has to be written manually on a case-by-case basis, implementing the platform-specific interface / abstract superclass generated from the IDL. 

One can choose from several `TServer` architectures (different thread management, etc.) according to the performance needs. See a [blog post here](http://mmalithh.blogspot.hu/2012/10/comparison-of-apache-thrift-java-servers.html) comparing the various alternative Java implementations. See also the [Java tutorial](http://thrift.apache.org/tutorial/java) once again on how to assemble a Thrift server.

#### Asynchronous and One-way Method Invocation

Since the server may take a long time to respond, it is possible to use an **asynchronous client**. In this case, the client stub does not block the client thread on method invocation; a callback provided to the client stub as an additional argument will be invoked later, when the response from the server is received at last. Even for service methods returning `void`, the callback can be used to learn when the server has finished executing the operation.  See this [3rd party tutorial](https://chamibuddhika.wordpress.com/2011/10/02/apache-thrift-quickstart-tutorial/) with code samples explaining the usage of asynchronous client stubs. Note that asynchronous clients have [some caveats](http://blog.matthewrathbone.com/2011/04/19/a-warning-about-apache-thrifts-asynchronous-clients.html).

The asynchronous invocation feature of Thrift clients is not to be confused with **one-way** methods (declared in the IDL as returning `oneway void`). When such methods are invoked, the server will not even send a response to the client upon completing the operation; neither asynchronous nor synchronous client stubs will block the thread to wait for a response in this case.

### Development Time

#### Editing Thrift IDL files
thrift4eclipse: http://thrift4eclipse.sourceforge.net/updatesite/

#### Code Generation
Maven integration

http://www.doublecloud.org/2014/01/apache-thrift-hello-world-sample/

http://amilamanoj.blogspot.hu/2012/02/using-apache-thrift-with-maven.html

## See also
 * Google's [Protocol Buffers](https://developers.google.com/protocol-buffers/), a precursor to Thrift
 * [Flat Buffers](https://google.github.io/flatbuffers/) 
 * [Cap’n Proto](https://capnproto.org/)
 * XML, RDF (crosslinks possible)
 * JSON, YAML, etc. (crosslinks not supported by default, no schema)

## Self-evaluation questions

 * What is the purpose of RPC/RMI frameworks?
 * What elements/features does Thrift have to provide separately for each supported platform?
 * What are the most important elements specified in a .thrift file?
 * For what purpose does Thrift include typedefs, and how do they work?
 * Why are struct fields numbered in Thrift?
 * How does Thrift support the evolution of interfaces (especially data structures) over time?
 * Can Thrift Types represent arbitrary graph structures?
 * Build a Thrift Type describing a file system hierarchy (named, nested folders containing named files).
 * What is a one-way method? How is the signature of such methods constrained?
 * What is the difference between one-way methods and asynchronous method invocation?  