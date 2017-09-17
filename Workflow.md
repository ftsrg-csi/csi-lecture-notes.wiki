# Workflow implementation using Generics in Java

During this laboratory course, the students implement the [running example](https://github.com/FTSRG-CSI/csi-lecture-notes/wiki/Running-Example)
as a configuration of a simple workflow engine that enables the definition of action nodes, and data flow connections between the outputs and inputs of such nodes.
To make the workflow engine type safe, the students have to utilize the programming facilities of Java Generics.

## Requirements

The solution that students submit after the session has to meet the following criteria.

* The solution has to be based on a simple workflow engine implemented by the students: it should enable the instantiation of action nodes that execute predefined tasks, and the creation of connectors that pass data from the output of one node to the input of another node. Note that the implementation of the workflow engine should be independent from any particular workflows, including the running example.
* The solution has to be multi-threaded: the behavior of each action node has to be executed on a separate thread.
* The type safety of the solution has to be enforced by the compiler: the solution should not contain type casts that can be avoided by the use of generics.

## Questions

* Explain the following concept: type erasure / reification / PECS / covariance / invariance / contravariance / use-site variance / declaration site variance / heap pollution.
* Give three code snippets that each explain a restriction on generic types in Java.

On this laboratory session, all questions will be selected from the list above. Answers are accepted both in English and Hungarian. The answers to the questions are provided among the references.

[More questions and exercises](https://docs.oracle.com/javase/tutorial/java/generics/QandE/generics-questions.html).

## References

* [1] [Tutorial on Java Generics](https://docs.oracle.com/javase/tutorial/java/generics/).
* [2] Wikipedia: [Generics in Java](https://en.wikipedia.org/wiki/Generics_in_Java).
* [3] Stackoverflow: [What is PECS (Producer Extends Consumer Super)?](http://stackoverflow.com/questions/2723397/what-is-pecs-producer-extends-consumer-super)
* [4] Stackoverflow: [Covariance, Invariance and Contravariance explained in plain English?](http://stackoverflow.com/questions/8481301/covariance-invariance-and-contravariance-explained-in-plain-english)
* [5] Stackoverflow: [Why should I care that Java doesn't have reified generics?](http://stackoverflow.com/questions/1927789/why-should-i-care-that-java-doesnt-have-reified-generics)
* [6] Stackoverflow: [How does Java's use-site variance compare to C#'s declaration site variance?](http://stackoverflow.com/questions/4231305/how-does-javas-use-site-variance-compare-to-cs-declaration-site-variance)
* [7] Blog post: [Covariance and Contravariance In Java](https://dzone.com/articles/covariance-and-contravariance).
* [8] Blog post: [Reified Generics for Java](http://gafter.blogspot.hu/2006/11/reified-generics-for-java.html).
* [9] Angelica Langer's [Generics FAQ](http://www.angelikalanger.com/GenericsFAQ/JavaGenericsFAQ.html).
* [10] [Project Valhalla](http://openjdk.java.net/projects/valhalla/).
* [11] Joshua Bloch (2008). Effective Java (2nd Edition). Addison-Wesley.
* [12] Maurice Naftalin and Philip Wadler (2006). Java Generics and Collections. O'Reilly Media.
