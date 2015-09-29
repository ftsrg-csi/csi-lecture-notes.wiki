## Overview

Integrating services hosted across a network is often facilitated by Remote Procedure Call or Remote Method Invocation ([RPC / RMI](https://en.wikipedia.org/wiki/Remote_procedure_call)) middleware frameworks. Such frameworks take care of lower-level networking duties, serializing data structures across the wire, and employing a performant and reliable messaging protocol. Thus the part of client and server-side application code that actually needs to be written on a case-by-case basis can focus on application business logic instead, and implement it almost with the ease of a native procedure call within a single program. 

[Apache Thrift](https://thrift.apache.org/) is an open-source multi-platform RMI framework that:

* provides a standard textual file format **.thrift** for the declarative description of services, including
 * named service interfaces,
 * method signatures provided by each interface,
 * rich data structures describing information usable as method arguments, return values or exceptions
 * numerical identifiers to facilitate the evolution of interfaces over time while retaining compatibility. 
* provides server-side and client-side libraries on multiple platforms that serve as communication middleware for RMI.
* code generators for these platforms that derive service skeletons and client stubs from the .thrift description, so that 
 * the generated thrift protocol data structures behave as native data structures in each supported programming language,
 * method invocation on the client side is as easy and similar to simple local method invocation as possible,
 * producing service code is a matter of filling in business logic in the handler method.
* is capable of operating under several different setups, such as synchronous and asynchronous network calls or file-based transfer; various protocols; various server-side workload distribution models (thread pools, non-blocking I/O, etc).

The goal of the laboratory exercise is to implement the [running example problem](https://github.com/FTSRG-CSI-2015/csi-lecture-notes/wiki/Running-Example) as a collection of communicating Thrift services. To highlight the cross-platform capabilities of Thrift, one of the tasks of the computational problem should be implemented in a non-JVM language (e.g. Python, C++, etc.), while the rest should be Java services. 

## Interface Description Language (IDL)

The first step in learning the Thrift language should be to read [tutorial.thrift](https://git-wip-us.apache.org/repos/asf?p=thrift.git;a=blob_plain;f=tutorial/tutorial.thrift) (see also the referenced [shared.thrift](https://git-wip-us.apache.org/repos/asf?p=thrift.git;a=blob_plain;f=tutorial/shared.thrift)), a comprehensive example file (from to the [official thrift tutorial](http://thrift.apache.org/tutorial/)) that showcases various language features. After familiarizing yourself with the basic idea of the language, you can learn more by reading the [Thrift Types overview page](http://thrift.apache.org/docs/types), and inspecting the [grammar](http://thrift.apache.org/docs/idl). 

Some important points are emphasized below.

### Support for Evolution

Thrift, like several other IDL languages, is designed with the eventual evolution of the interface in mind. The general wisdom is that most struct fields should be marked as `optional` (with the possible exception of some absolutely mandatory ID fields); among other benefits (such as being able to dump partially constructed data objects to files), this enables future versions of the service to introduce new fields to the struct and deprecate older, obsolete ones; all the while retaining wire **compatibility** with older version clients and read compatibility with files serialized from previous versions of the struct. 

This level of compatibility requires a unique identifier assigned to each field of the struct to achieve serialization and deserialization compatibility across different versions of the .thrift file. Thrift employs **numerical ID**s (directly specified in the language) instead of simply using the field names as serialization identifiers; this has a number of benefits including a more concise wire format, and resilience to renaming / typo fixing. This is why it is common practice for Thrift IDL files to explicitly specify such numerical IDs as field identifiers and in other places (e.g. method parameters). It is conventional to use a consecutive sequence of ascending natural numbers; but there are use cases where non-consecutive numbers (e.g. hash values or revision codes) are preferred for various reasons.

### Collections and Type Synonyms

Thrift offers set, map, and list containers as parametrizable types. The code generator will map them to appropriate collection types in each supported target language. Thus `map<X,Y>` should usually be preferred to using `set<Z>` (where `Z` is a struct formed of an `X` and a `Y` field), since the resulting map in the generated code will be immediately useable for key-based lookups.

TODO typedefs.

### Data Structures as Graphs

data structures

serialization troubles

## Invocation modes

protocol and transport

oneway procedure calls vs symmetry

## Other advice

Maven integration

http://www.doublecloud.org/2014/01/apache-thrift-hello-world-sample/

http://amilamanoj.blogspot.hu/2012/02/using-apache-thrift-with-maven.html

https://chamibuddhika.wordpress.com/2011/10/02/apache-thrift-quickstart-tutorial/

http://blog.matthewrathbone.com/2011/04/19/a-warning-about-apache-thrifts-asynchronous-clients.html

http://mmalithh.blogspot.hu/2012/10/comparison-of-apache-thrift-java-servers.html

thrift4eclipse: http://thrift4eclipse.sourceforge.net/updatesite/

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