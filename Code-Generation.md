# Platform Independent Modeling with Automated Code Generation

**Author:** Oszkár Semeráth

The goal of this laboratory is to introduce the practical use of some useful technology for *domain-specific modeling* and *template based code generation*. In this syllabus a simple dataflow modeling scenario is demonstrated, which from multi-thread java code is generated.

How to prepare to this laboratory
=================
1. Read this syllabus
1. Read the selected sections from the linked tutorials
1. Answer the questions at the end of this document
1. Make sure that your multi-thread solution is still operational (see the first laboratory "Többszálú alkalmazások fejlesztése Java nyelven")

Data-flow diagram
=================
The notation of *Data-flow diagrams* (DFDs) are widely used for designing parallel, concurrent or asynchronous systems.
An example DFD specification of the Document Similarity Estimation algorithm is visible below.

![Data-flow Diagram of the Document Similarity Estimation](code-generation/DFD.png)

A DFD consists of the following elements:
* **Data transformation nodes**, which transforms inputs to output. For example, the Tokenize process transforms Strings to Lists of Strings. Important to note that a node may has multiple instances in a diagram, for example there are two Tokenizer in the process.
* Each node has some uniquely named **input pin**, which takes inputs from a specific type. For example, the Scalar Product node has two input pins called "a" and "b", each accepting Vectors. When all input are available for a document, the inputs can be processed and transformed by the Nodes.
* Each node has a specified **output** type.
* The input pins and the outputs are connected by dedicated **channels**, which forwards the output of a node to an input node. The output of a node can be used by multiple inputs, in this case each input pin gets the output. For example, the shingles of a document are processed by two different Scalar product nodes.

For more information read the following tutorial slides: https://inf.mit.bme.hu/sites/default/files/materials/category/kateg%C3%B3ria/oktat%C3%A1s/bsc-t%C3%A1rgyak/rendszermodellez%C3%A9s/13/Adatfolyamhalok.pdf

Overview of the template based code generation
=================
A generic code generation scenario is illustrated in the following diagram. Dependency relation are denoted by dotted line, the double lined arrow shows the workflow of the code generation process.
![Overview of the code generation](code-generation/overview.png)

* **Platform Independent Model (PIM):** A generic model, that is independent of the specific technological platform used to implement it. In our case, this model should consist of only data-flow specific concepts.

* **Generator Model:** A new generator model extends the previous model with the necessary platform-specific information to generate functioning java code. Ideally, the same PIM could be used with multiple generator models to generate code for different platforms (like Java and C#).

* **Code Generator Templates:** Code generator takes models as an inputs, and produces textual software artifacts like system configuration or source code as output. Typically, the output text has a well-defined, repeating structure. For example, the presented multithreaded java workflow code is structured as follows:
  * a ```package``` definition
  * an ```import``` section (which refers to the input and output types)
  * a ```class``` declaration
  * blocking queues for each inputs
  * the implementation of the ```transform``` function

 The developer is able to specify the transformation using template based code generators. Using templates is a convenient and maintainable way to specify the structure of the output code.

* **Generated Code:** The generated source code is used as manually written code. However, it is *highly recommended to separate the generated and manually created files*, i.e. use two ```src``` and ```src-gen``` folders.

* **Base Code:** The generated code may use or refer to previously created classes. In our example, each generated working node has a common superclass called ```WorkerNode```.

* **Extension and Glue Code:** The generated code may have parts which are to be manually filled. For example, in the previously illustrated code the implementation of the body of the ```transform``` method would be manually written. But, as mentioned before, mixing manually written code with generated one is considered bad practice. In order to tackle this problem, (i) extendable code have to be generated, (ii) the manual code have to be implemented into its own classes, and finally (iii) the manual code have to be linked to the extendable generated code. The code responsible for linking the generated code with manually developed code fragments called glue code.

EMF metamodels
=================
EMF is a metamodelling framework for developing domain-specific languages. in his laboratory, we assume that you are familliar with creating EMF metamodels. Otherwise, consult with our previous tutorial: https://github.com/FTSRG/lecture-notes/wiki/2015_emf

Template-based code generation in Xtend
=================
For your first laboratory named "Többszálú alkalmazások fejlesztése Java nyelven" you have created a multithread implementation of a Document Similarity Estimation process.

```java
package ...

import ...
import ...

public class Worker_A extends WorkerNode{
  /**
  * Input nodes
  */
  BlockingQueue<Type1> input1;
  BlockingQueue<Type2> input2;

  /**
  * transformation
  */
  public OutputType transform(Type1 input1, Type2 input2) {
    //implementation of the method
  }
}
```

Xtend is a java dialect with direct language support for template based code generation. In the example below, the template generates a new class for each node in the DFD. The text between the quotation marks  ```''' '''``` will create the source code in the generated files, while java expressions between the guillemot characters (```« »```) are evaluated as strings and concatenated to the output. Therefore, for example, the Tokenize node with the ```Worker_«worker.name»``` template will generate the ```Worker_Tokenize``` string.

```java
def someHTML(WorkerNode worker) '''
public class Worker_«worker.name» extends WorkerNode{
  xxx
}
'''
```

There are several construct in Xtend to create complex templates:
* Conditionally included parts can be specified in ```«IF condition» xxx «ENDIF»``` structures
* Lists can be generated with loop expressions ```«FOR i : Collection SEPARATOR ", "» xxx «ENDFOR»```

For the complete documentation, please read the following short section about template expressions in XTend:
http://www.eclipse.org/xtend/documentation/203_xtend_expressions.html#templates

Exercises
=================
1. Create a platform independent domain-specific language for data-flow diagrams. For this step, use EMF.
1. Create a generator model that specifies how DFDs are mapped to multithreaded java code.
1. Create an Xtend template that transforms a DFD to java.
1. Create an instance model that specifies the text similarity estimating process.
1. Generate the multithreaded java code. Implement the necessary glue-code.
1. Run the tests.

Questions
=================
1. A Data-flow diagram consists of what elements?
1. Create a Data-flow diagram that compares the number of words in two ```String```. Build your diagram from the following nodes:
  * **Tokenize**: transforms ```String```s to ```Lists of String``` by splitting the document to words.
  * **Compare**: compares two ```List```s ```a``` and ```b```, and decides if ```a``` has less elements than ```b```.
1. What is the difference between the platform-independent model and the generator model?
1. How do you create an conditional part in Xtend templates? Create a template, that gets a ```String``` parameter called ```name```, and
  * if it is not ```null``` writes the value of ```name```,
  * but if ```name``` is null, then it writes ```"Unknown"```.
1. How do you create iterations in Xtend templates? Create a template that gets a list of ```Strings```, and the output is the elements of the list separated by commas (,).
