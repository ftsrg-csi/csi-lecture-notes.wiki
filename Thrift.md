## Introduction to Apache Thrift

Integrating services hosted across a network is often facilitated by Remote Procedure Call or Remote Method Invocation ([RPC / RMI](https://en.wikipedia.org/wiki/Remote_procedure_call)) middleware frameworks. Such frameworks take care of lower-level networking duties, serializing data structures across the wire, and employing a performant and reliable messaging protocol. Thus the part of client and server-side application code that actually needs to be written on a case-by-case basis can focus on application business logic instead, and implement it almost with the ease of a native procedure call within a single program. 

[Apache Thrift](https://thrift.apache.org/) is an open-source multi-platform RMI framework that:

* provides a standard textual file format `.thrift` for the declarative description of services, including
  * named service interfaces,
  * method signatures provided by each interface,
  * rich data structures describing information usable as method arguments, return values or exceptions
  * numerical identifiers to facilitate the evolution of interfaces over time while retaining compatibility. 
* provides server-side and client-side libraries on multiple platforms that serve as communication middleware for RMI.
* code generators for these platforms that derive server stubs and client stubs from the `.thrift` description, so that 
  * the generated thrift protocol data structures behave as native data structures in each supported programming language,
  * method invocation on the client side is as easy and similar to simple local method invocation as possible,
  * producing service code is a matter of filling in business logic in the handler method.
* is capable of operating under several different setups, such as synchronous and asynchronous network calls or file-based transfer; various protocols; various server-side workload distribution models (thread pools, non-blocking I/O, etc).


## Features of Apache Thrift

### Interface Description Language (IDL)

The first step in learning the Thrift language should be to read [tutorial.thrift](https://github.com/apache/thrift/blob/master/tutorial/tutorial.thrift) (see also the referenced [shared.thrift](https://github.com/apache/thrift/blob/master/tutorial/shared.thrift)), a detailed example file (from to the [official thrift tutorial](http://thrift.apache.org/tutorial/)) that showcases various language features. After familiarizing yourself with the basic idea of the language, you can learn more by reading the [Thrift Types overview page](http://thrift.apache.org/docs/types), and inspecting the [grammar](http://thrift.apache.org/docs/idl). 

Some important points are emphasized below.

#### Collections 

Thrift offers set, map, and list containers as parametrizable types. The code generator will map them to appropriate collection types in each supported target language. Thus `map<X,Y>` should usually be preferred to using `set<Z>` (where `Z` is a struct formed of an `X` and a `Y` field), since the resulting map in the generated code will be immediately useable for key-based lookups.

#### Type Synonyms

The thrift language allows type synonyms to be defined using the `typedef` keyword. The newly introduced type names are treated equivalently to their defining type expression. The value of using such type synonyms is that they can improve the clarity of the code by providing self-documentation. 

For example, `map<string,i64>` can be used as a parameter / field / return value type, but it is far less descriptive as the type name `StudentCreditScores`, which is defined as `typedef map<NeptunCode, AwardedCreditScore> StudentCreditScores`

#### Support for Evolution

Thrift, like several other IDL languages, is designed with the eventual evolution of the interface in mind. The general wisdom is that most struct fields should be marked as `optional` (with the possible exception of some absolutely mandatory ID fields); among other benefits (such as being able to dump partially constructed data objects to files), this enables future versions of the service to introduce new fields to the struct and deprecate older, obsolete ones; all the while retaining wire **compatibility** with older version clients and read compatibility with files serialized from previous versions of the struct. 

This level of compatibility requires a unique identifier assigned to each field of the struct to achieve serialization and deserialization compatibility across different versions of the `.thrift` file. Thrift employs **numerical ID**s (directly specified in the language) instead of simply using the field names as serialization identifiers; this has a number of benefits including a more concise wire format, and resilience to renaming / typo fixing. This is why it is common practice for Thrift IDL files to explicitly specify such numerical IDs as field identifiers and in other places (e.g. method parameters). It is conventional to use a consecutive sequence of ascending natural numbers; but there are use cases where non-consecutive numbers (e.g. hash values or revision codes) are preferred for various reasons.

#### Inheritance and Polymorphism

As explained in the [feature list](http://thrift.apache.org/docs/features), services can **inherit** their methods from base services, extending those with additional operations. Structs, however, do not support inheritance or polymorhism. 

To extend a struct type with new fields, once can simply define a new type that contains an instance of the base struct as one of its fields. Polymorphism can be achieved on a case-by-case basis by explicitly enumerating possibilities in a `union` type (see [description here](http://thrift.apache.org/docs/idl)), or using a combination of optional fields for more complex cases.

#### Rich Data Structures

Structs can contain other structs as fields. Such **composition** allows the creation of rich data structures. Note that if an optional field of an object is not set, no value will be stored in memory, and the field will not appear in serialized form. This saves bandwidth in the wire format, and also enables **recursive data structures**, where a struct type can directly or indirectly contain objects of the same type.

Objects and their contained objects form a strict **containment hierarchy**. This means that cross-references are not supported; the data structures that can be described by Thrift objects are trees (forests) as opposed to arbitrary graphs. One way for representing cross-links would be to use a "foreign key" attribute value at the point of reference that contains some kind of unique identifier of the referenced object; the Thrift framework, however, provides no support for the resolution of such links. 

The strict containment hierarchy is a very common property of various serialization protocols beyond Thrift (see also [JSON](http://www.json.org/), [YAML](http://yaml.org/)). There are alternatives such as [XMI](https://en.wikipedia.org/wiki/XML_Metadata_Interchange) and [RDF](https://en.wikipedia.org/wiki/Resource_Description_Framework) that offer out-of-the-box support for representing graph-like data with cross-links.

### Runtime

#### The Thrift Stack
As explained [here](http://thrift.apache.org/docs/concepts), the communication model of Thrift has two important customizable layers.

The **TTransport** layer is responsible for transporting the byte stream representations of Thrift messages from the source to the target (client to server or vice versa).  One common choice is TCP socket-based transport (e.g. `TSocket` on the client side and `TServerSocket` on the server side). Alternatives include wrapping the byte stream in an HTTP connection. Network transports can be wrapped into a `TFramedTransport` that frames messages with a length indicator (this is required in some configurations). Apart from traditional networking setups, it is also possible to use special transport layers; e.g. `TFileTransport` writes to / reads from files. Successful connection requires that the client and the server are both configured for the same transport mechanism; this does not mean the same TTransport class though - client and server transport ends are distinguished from each other. 

The **TProtocol** layer is responsible for serializing Thrift data structures into byte streams (which are, in turn, delivered using the TTransport), or deserializing the same data structures back from the byte streams. The most commonly used implementation is `TBinaryProtocol`, which transmits data in a binary format, to save on bandwidth and processing time. For purposes of debugging, it may be beneficial to serialize the data structures into a human-readable format instead, using one of the JSON-based TProtocols. The choice of TProtocol is determined by the configuration of the client - the server is not configured with a specific protocol, but adapts itself to each client instead.

#### The Thrift Client
The client stub is generated from the IDL for each target platform, and can be instantiated by specifying the transport layer and the protocol. After instantiation, the methods exposed by the service can be invoked on the client, as if it was a local method call. 

The role of the generated client is to serialize method arguments using the protocol layer, enclose them in a method invocation message, and have the transport layer deliver the message to the server. When the transport layer fetches the response of the server, the return value / exception is deserialized by the protocol layer, and the client stub can return it to the call site.

See the [official Java tutorial](http://thrift.apache.org/tutorial/java) on how to assemble a Thrift client from these parts.

#### The Thrift Server
The role of the Thrift server is to ask the transport layer to listen for incoming messages, decode the byte stream of the message as a method invocation, deserialize method arguments using the protocol layer, invoke the business logic for the method, and then use the protocol layer again to serialize the return value / exception into a byte stream that is sent back using the transport. 

The above workflow is performed by generic **TServer** implementations that must be provided with the knowledge specific to the individual service (such as the signature of methods); this knowledge is contained in a **Processor** class, which is generated from the IDL. The generated Processor can be instantiated using a **Handler**, which provides the actual business logic for the method. The Handler has to be written manually on a case-by-case basis, implementing the platform-specific interface / abstract superclass generated from the IDL (in Java, this is an `Iface` interface for each service defined in the IDL). 

One can choose from several `TServer` architectures (different thread management strategies) according to the performance needs. See a [blog post here](http://mmalithh.blogspot.hu/2012/10/comparison-of-apache-thrift-java-servers.html) comparing the various alternative Java implementations. See also the [official Java tutorial](http://thrift.apache.org/tutorial/java) once again on how to assemble a basic Thrift server.

#### Asynchronous and One-way Method Invocation

Since the server may take a long time to respond, it is possible to use an **asynchronous client**. In this case, the client stub does not block the client thread on method invocation; a callback is provided to the client stub as an additional argument, and it will be invoked later, when the response from the server is received at last. Even for service methods returning `void`, the callback can be used to learn when the server has finished executing the operation.  Using such non-blocking invocation is beneficial in any scenario where the client thread has other business to tend to; especially if the client itself is a Thrift server that needs to serve a large number of concurrent requests, but has a small thread pool so that it cannot afford to block these threads. See this [3rd party tutorial](https://chamibuddhika.wordpress.com/2011/10/02/apache-thrift-quickstart-tutorial/) with code samples explaining the usage of asynchronous client stubs. Note that asynchronous clients have [some caveats](http://blog.matthewrathbone.com/2011/04/19/a-warning-about-apache-thrifts-asynchronous-clients.html), in that they can only work with a narrow set of servers due to transport layer incompatibility. 

The asynchronous invocation feature of Thrift clients is not to be confused with **one-way** methods (declared in the IDL as returning `oneway void`). When such methods are invoked, the server will not even send a response to the client upon completing the operation; neither asynchronous nor synchronous client stubs will block the thread to wait for a response in this case.

### Development Time

#### Code Generation
Thrift ships with the command-line tool `thrift`, which is responsible for generating platform-specific code from the IDL files. See `thrift -help` for the command line syntax.

#### Generated Java Code
For Java, one public class is generated from each Thrift type (ignoring primitive types, predefined collections and typedefs). This includes data structures (structs, enums, unions) and services as well. 

The classes generated from structs will have constructors for setting their fields, as well as the usual accessor methods. 

A class generated from a service essentially acts as a namespace to contain all related generated classes; it defines the `.Iface` service interface (to be implemented by the server-side handler, but also directly provided by the synchronous client) as well as its asynchronous version `.AsyncIface`; client stubs `.Client` and `.AsyncClient`; server-side processor classes `.Processor` and `.AsyncProcessor`; and finally classes for each service method to represent its arguments and invocation results.

#### Build and IDE Integration
The code generation step can be considered as a stage in a build toolchain. It is also possible to integrate it as part of build frameworks; in particular, the Gradle and Maven solutions are briefly described below.

##### Gradle

In order to use Thrift in a **Gradle-based** Java build, one has to indicate that the `org.jruyi.thrift` plugin is to be used, and that the generated code will depend on the runtime Thrift Java library. By default, the Thrift plug-in for Gradle seeks `.thrift` files for code generation in the source folder `src/main/thrift`, invokes the Thrift compiler reachable on the `PATH` (environment variable), and puts the resulting code into `/generated-sources/thrift` of the build output directory. See [plugin site](https://github.com/jruyi/thrift-gradle-plugin) for more information.

To support development in Eclipse, make sure that `src/main/thrift` and especially the code generation target folder are included as source folders of the Eclipse project (see _Java Build Path_ in the project preferences dialog).

The following `build.gradle` snippet is a working setup for developing and building Java 8 Thrift projects:

```
plugins {
  id "org.jruyi.thrift" version "0.3.1"
}

apply plugin: 'java'

group = 'hu.bme.mit.critlab'
version = '0.0.1-SNAPSHOT'

sourceCompatibility = 1.8
targetCompatibility = 1.8

repositories { mavenCentral() }
dependencies {
  compile group: 'com.google.guava', name: 'guava', version: '19.0'
  compile group: 'org.apache.thrift', name: 'libthrift', version: '0.15.0'
  compile group: 'org.slf4j', name: 'slf4j-log4j12', version: '1.7.29'
  testCompile group: 'junit', name: 'junit', version: '4.12'
}
```

For Java 11, use plugin version `0.4.1` instead.

A final note: in most OSes, a process receives the value environment variables at startup only. So if you change `PATH`, you might have to restart any programs that depend on it (such as an IDE). 

##### Maven

In order to use Thrift in a **Maven-based** Java build, one has to indicate that the `maven-thrift-plugin` is to be used, the phases of the build lifecycle at which Maven should invoke it, and that the generated code will depend on the runtime Thrift Java library. By default, the Thrift plug-in for Maven seeks `.thrift` files for code generation in the source folder `src/main/thrift`, invokes the Thrift compiler reachable on the `PATH`, and puts the resulting code into `target/generated-sources/thrift`. 

To support development using m2e in Eclipse, the Thrift-related project lifecycle phases of Eclipse and Maven should be harmonized as well; the m2e tooling UI offers a quick fix to add the required entries to the Maven configuration. As a final touch, `src/main/thrift` and `target/generated-sources/thrift` should be added as source folders to the Eclipse project (see _Java Build Path_ in the project preferences dialog).

The following `pom.xml` snippet is a working Maven/m2e setup for developing and building Java Thrift projects:

```xml
<build>
	<plugins>
		<plugin>
			<groupId>org.apache.thrift.tools</groupId>
			<artifactId>maven-thrift-plugin</artifactId>
			<version>0.1.11</version>
			<configuration>
				<thriftSourceRoot>${basedir}/src/main/resources/thrift</thriftSourceRoot> 
				<generator>java</generator>
			</configuration>
			<executions>
				<execution>
					<id>thrift-sources</id>
					<phase>generate-sources</phase>
					<goals>
						<goal>compile</goal>
					</goals>
				</execution>
				<execution>
					<id>thrift-test-sources</id>
					<phase>generate-test-sources</phase>
					<goals>
						<goal>testCompile</goal>
					</goals>
				</execution>
			</executions>

		</plugin>
	</plugins>
	<pluginManagement>
		<plugins>
			<!--This plugin's configuration is used to store Eclipse m2e settings 
				only. It has no influence on the Maven build itself. -->
			<plugin>
				<groupId>org.eclipse.m2e</groupId>
				<artifactId>lifecycle-mapping</artifactId>
				<version>1.0.0</version>
				<configuration>
					<lifecycleMappingMetadata>
						<pluginExecutions>
							<pluginExecution>
								<pluginExecutionFilter>
									<groupId>
										org.apache.thrift.tools
									</groupId>
									<artifactId>
										maven-thrift-plugin
									</artifactId>
									<versionRange>
										[0.1.11,)
									</versionRange>
									<goals>
										<goal>compile</goal>
										<goal>testCompile</goal>
									</goals>
								</pluginExecutionFilter>
								<action>
									<execute>
										<runOnIncremental>true</runOnIncremental>
									</execute>
								</action>
							</pluginExecution>
						</pluginExecutions>
					</lifecycleMappingMetadata>
				</configuration>
			</plugin>
		</plugins>
	</pluginManagement>
</build>

<dependencies>
	<dependency>
		<groupId>org.apache.thrift</groupId>
		<artifactId>libthrift</artifactId>
		<version>0.15.0</version>
	</dependency>
	<dependency>
		<groupId>org.slf4j</groupId>
		<artifactId>slf4j-log4j12</artifactId>
		<version>1.7.29</version>
	</dependency>
	<dependency>
	    <groupId>com.google.guava</groupId>
	    <artifactId>guava</artifactId>
	    <version>19.0</version>
	</dependency>
	<dependency>
		<groupId>junit</groupId>
		<artifactId>junit</artifactId>
		<version>4.12</version>
		<scope>test</scope>
	</dependency>
</dependencies>
```

For a "hello world" example with Thrift and Maven, see [this blog post](http://www.doublecloud.org/2014/01/apache-thrift-hello-world-sample/) (note that the post is older and uses an obsolete version of the Maven plug-in).

#### Usage in Python

Since full marks are only given to solutions that involve a non-JVM service, the Python bindings for Thrift are briefly discussed here. There are two main options:
* Using the **thrift** package, ~~which is compatible with Python 2 only (as of this writing)~~. Analogously to Java, C++, etc., Python code has to be generated from the `.thrift` IDL file using the command line `thrift` compiler. The generated code will in turn depend on the `thrift` runtime library.
* Using the **thriftpy** package (see [website](https://thriftpy.readthedocs.io)), which is compatible with both Python 2 and Python 3. In a "pythonesque" fashion, `thriftpy` avoids the code generation phase completely. Instead, the appropriate Python classes are dynamically created when the `.thrift` IDL file is parsed at runtime. 

The `thrift` runtime library for Python 2 can be installed by `pip install thrift`. The `thriftpy` library can be installed on Python 2 by `pip install thriftpy`, and on Python 3 by `pip3 install thriftpy`. These install commands are usable once the appropriate version of the Python package manager (PIP) is installed on the machine; DEB/RPM package name on most Linux distributions is `python-pip` respectively `python3-pip`.

## Some related technologies
 * Google's [Protocol Buffers](https://developers.google.com/protocol-buffers/), a precursor to Thrift
 * Serialization technologies: 
    * [Flat Buffers](https://google.github.io/flatbuffers/) 
    * [Cap’n Proto](https://capnproto.org/)
 * For public (as opposed to internal) service APIs, see [OpenAPI](https://swagger.io/docs/specification/about/) (formerly Swagger)

## Coursework

### Self-evaluation questions

 * What is the purpose of RPC/RMI frameworks?
 * What elements/features does Thrift have to provide separately for each supported platform?
 * What are the most important elements specified in a `.thrift` file?
 * For what purpose does Thrift include typedefs, and how do they work?
 * Why are struct fields numbered in Thrift?
 * How does Thrift support the evolution of interfaces (especially data structures) over time?
 * Can Thrift Types represent arbitrary graph structures?
 * Build a Thrift Type describing a file system hierarchy (named, nested folders containing named files).
 * What is a one-way method? How is the signature of such methods constrained?
 * What is the difference between void-typed methods, one-way methods and asynchronous method invocation?  
 * What are the performance consequences when Thrift services call each other, i.e. the handler code of a Thrift server acts as a (synchronous) Thrift client?
 * What is the purpose of the TTransport layer? Name at least two different transport layer alternatives supported by Thrift.
 * What is the purpose of the TProtocol layer? Name at least two different protocol layer alternatives supported by Thrift.
 * What components are necessary to assemble a Thrift server? Are they provided by the Thrift library, generated from the IDL, or written manually case by case?
 * How does the Thrift server process a request, and which component is responsible for which step? Draw a process model! You can use UML Activity Diagram or any similar process modeling language.

### Lab Exercise

**Minimum requirements**:
* The goal of the laboratory exercise is to implement the [running example problem](https://github.com/FTSRG-CSI-2015/csi-lecture-notes/wiki/Running-Example) as a collection of communicating Thrift services. 
* Mandatory solution architecture:
    * Each task (functional unit) shall be implemented as a separate Thrift method, _in a separate Thrift **service interface**_. (In a subsequent lab session, we will deploy these Thrift services onto separate machines/containers).
    * The entire similarity estimation workflow shall be exposed through a single additional _entry point_ Thrift method that can be called from ordinary Java code (e.g. tests).
    * The implementation of the above mentioned entry point Thrift method shall remotely invoke (via Thrift API) the other Thrift methods implementing the individual tasks.
* Tasks should exchange data and control flow exclusively via Thrift API only; there must be no global variables or shared state. Make sure that each task service can be run from separate Java processes (although it is OK to run them from a single process during unit testing). Again, this is mandatory because in a subsequent lab session, the services will in fact run on separate machines!
* Make sure that once the Thrift service implementations are started up, they can serve multiple problem instances before requiring a restart.
* Input and output types of these service methods must be idiomatically constructed Thrift types. Use collection types and type synonyms wherever appropriate.




**Additional requirements for full marks**:
 * To highlight the cross-platform capabilities of Thrift, one of the tasks of the computational problem should be implemented in a non-JVM language (e.g. Python, C++, etc.), while the rest should be Java services. 
 * Make sure unit tests pass locally, as well as on the Travis CI build server. For the latter, you may have to figure out an extra step to tell Travis that the Ubuntu package `thrift-compiler` shall be pre-installed on your build server instance. A hint on how to achieve this can be found in this very document, see the setion on Gradle build support.

**Not required even for full marks**:
 * Ideally, a reasonable amount of effort would be devoted to ensure that the implementation is able to serve a large number of requests at the same time. In particular, care should be taken when choosing the appropriate configurations of client-side invocation (non-blocking mode) and server-side threading. However, simple server implementations and synchronous client interfaces are considered sufficient for the current lab exercise.

**Notice**:
 * Starting a Thrift server with TCP/IP transport may bind a given service port on that machine. If the server process is simply killed and restarted (e.g. during mass test executions), the same port may still be bound to the old process, and may be unavailable for the newly started process.


### Lab Environment

The lab is equipped with virtual machines that have Thrift installed. The Eclipse IDE is set up with the [thrift4eclipse](http://thrift4eclipse.sourceforge.net/) plug-in to assist in creating Thrift IDL files, while Gradle (+ Travis CI) is provided for building your code.