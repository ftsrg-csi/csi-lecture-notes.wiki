### Build tools

Building a software consists of [various steps](https://en.wikipedia.org/wiki/Build_automation), often including:

* compiling computer source code into binary code,
* packaging binary code,
* running automated tests,
* deploying to production systems,
* creating documentation and/or release notes.

As building a large software product is a complex task, all popular programming languages have build automation tools. One of the most well-known build tools is [GNU Make](https://www.gnu.org/software/make/), a flexible application primarily used for compiling C/C++ code. (However, Make is flexible enough for building any source code, including [LaTeX documents](https://github.com/FTSRG/thesis-template-latex/blob/master/src/Makefile).)

### Maven

During the course, we will use [Apache Maven](https://maven.apache.org/), a declarative build automation tool. Maven embraces the paradigm of [convention over configuration](https://en.wikipedia.org/wiki/Convention_over_configuration), which means that typical build processes can be defined with a small amount of code.

#### Learning resources

For learning the advanced features of Maven, there is an excellent book titled [Maven by Example](http://books.sonatype.com/mvnex-book/reference/).

If you wish to build Eclipse plug-ins, use the [Tycho](https://eclipse.org/tycho/) Maven plug-in. We compiled some guidelines in our [Maven and Eclipse cheat sheet](https://github.com/FTSRG/cheat-sheets/wiki/Maven-and-Eclipse).

#### Alternatives

Maven's main competitors are [Apache Ant](http://ant.apache.org/), [Gradle](https://gradle.org/) and [SBT](http://www.scala-sbt.org/). Building a simple project is quite straightforward with all modern build tools, but for more complicated, you have to factor a lot of requirements: supported for different languages (Scala, Xtend), platforms (OSGi), IDE integration and so on.

### Continuous Integration (CI)

* [Jenkins](https://jenkins-ci.org/) (a fork of [Hudson](http://hudson-ci.org/)).
* Cloud-based services, including [Travis](https://travis-ci.org/), [Shippable](https://shippable.com/), [CircleCI](https://circleci.com/).

During this course, we will use GitHub for version control and Travis for continuous integration.

### Further reading

* Martin Fowler on [Continuous Integration](http://www.martinfowler.com/articles/continuousIntegration.html)
