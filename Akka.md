**Author:** Gábor Szárnyas

### Introduction

During this laboratory course, the students get familiar with practical applications and tools associated with system integration and supervision. The course presents the major implementation steps and supervision methods of a distributed application, using industrial middleware technologies and supervision technologies. Each laboratory is built around a certain technology.

### Reactive Programming

Reactive programming is a trending programming paradigm. In contrast to most traditional programming paradigms, reactive programming is based around data flows and the propagation of change [4]. To gain insight to reactive programming, **please read the [Reactive Manifesto](http://www.reactivemanifesto.org/)**, a short document discussing the ideas behind reactive programming.

#### Motivation

The main motivation behind for using novel programming paradigms (or often rediscovering existing ones) is the fact that while Moore's law still holds true, the single-core speed of current microprocessors has come to a plateau. To overcome this limitation, they provide more processing cores (Figure 1).

![](akka/42-years-processor-trend.png)

Figure 1: 42 years of microprocessor trend data [5].

#### The Actor Model

The Actor model originally appeared in 1973 [6]. The main idea of the actor model is to process information using separate actors, each with its own state. The actors communicate with immutable messages.

### Akka

Akka is a toolkit and runtime for building highly concurrent, distributed, and fault-tolerant event-driven applications on the JVM [1].

![](akka/actor-model.png)

Figure 2: The Actor Model [7].

#### The Scala Language

Like Java, Scala (from *scalable* and *language*) is a strongly object-oriented and statically typed language. However, Scala also uses elements from functional programming. Scala natively supports building concurrent applications. The logo of the Scala language is shown on Figure 3.

![](akka/scala-logo.png)

Figure 3: The Logo of the Scala Programming Language.

#### Akka API

Akka provides an API for both Scala- and Java-based applications [2]. For this laboratory, we recommend the Java API of Akka 2.3.9.

![](akka/akka-logo.png)

Figure 4: The Logo of the Akka toolkit

### Requirements

The solution that students submit after the session has to meet the following criteria.

* The solution should use the Akka framework to implement the workflow.
* The application should operate following the actor programming model:
  * Global variables, static methods should be avoided.
  * The messages passed between actors should be immutable.
* The solution should stop correctly and avoid hanging the application.

The accompanying documentation must give a brief overview of 
* a "getting started" guide,
* the actors in the actor system and the messages passed between actors,
* how immutability and concurrency are enforced.

It shall demonstrate (by giving an overview and linking to code) the application of the API for succinctly implementing _document similarity estimation_ task.

Optionally, the application should be able to work in a distributed setting, running on separate computing nodes (physical machines, virtual machines, containers, etc.)

### Self-evaluation questions

1. What is the difference between *concurrency* and *parallelism*?
2. What is the main idea behind the actor model?
3. What is the difference between a *typed* and an *untyped* actor?
4. Describe the semantics of the `tell` and `ask` methods for sending messages.
5. What is the role of *futures*?

### References

* [1] Akka. <http://akka.io/>
* [2] Akka introduction to actors. https://doc.akka.io/docs/akka/current/typed/index.html
* [3] Akka clusters. https://doc.akka.io/docs/akka/current/typed/cluster.html
* [4] The Reactive Manifesto. <http://www.reactivemanifesto.org/>
* [5] Wikipedia: Reactive programming. <http://en.wikipedia.org/wiki/Reactive_programming>
* [6] Karl Rupp, 42 Years of Microprocessor Trend Data. <https://www.karlrupp.net/2018/02/42-years-of-microprocessor-trend-data/>    
* [7] Carl Hewitt, Peter Bishop, and Richard Steiger. [A universal modular ACTOR formalism for artificial intelligence](https://www.ijcai.org/Proceedings/73/Papers/027B.pdf). IJCAI, 1973.
* [8] Venkat Subramaniam. Programming Concurrency on the JVM. <http://ljcbookclub.wordpress.com/2012/02/15/programming-concurrency-on-the-jvm/>, February 2012.