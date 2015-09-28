## Overview

Integrating services hosted across a network is often facilitated by Remote Procedure Call or Remote Method Invocation ([RPC / RMI](https://en.wikipedia.org/wiki/Remote_procedure_call)) middleware frameworks. Such frameworks take care of lower-level networking duties, serializing data structures across the wire, and employing a performant and reliable messaging protocol. Thus the part of client and server-side application code that actually needs to be written on a case-by-case basis can focus on application business logic instead, and implement it almost with the ease of a native procedure call within a single program. 

[Apache Thrift](https://thrift.apache.org/) is an open-source multi-platform RMI framework that:

* provides a standard textual file format **.thrift** for the declarative description of service interfaces, including
 * service interfaces,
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

## Service descriptions

procedure calls

data structures

serialization troubles

numbered for evolution

## Invocation modes

## Other advice

http://www.doublecloud.org/2014/01/apache-thrift-hello-world-sample/

http://amilamanoj.blogspot.hu/2012/02/using-apache-thrift-with-maven.html

https://chamibuddhika.wordpress.com/2011/10/02/apache-thrift-quickstart-tutorial/

http://blog.matthewrathbone.com/2011/04/19/a-warning-about-apache-thrifts-asynchronous-clients.html

http://mmalithh.blogspot.hu/2012/10/comparison-of-apache-thrift-java-servers.html

thrift4eclipse: http://thrift4eclipse.sourceforge.net/updatesite/

Related work:
 * Protocol Buffers
 * Flat Buffers https://google.github.io/flatbuffers/
 * Cpn Proto
 * XML, RDF (crosslinks possible)
 * JSON, YAML, etc. (crosslinks impossible, no schema)