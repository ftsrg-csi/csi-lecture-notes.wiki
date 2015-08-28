**Authors:** Gábor Bergmann

## Estimating Text Similarity by Shingling 

### Overview 

The recurring algorithmic problem used throughout this lab course is a simple method of estimating **similarity of text documents**, which forms the basis of various text mining techniques used in industry for e.g. detecting plagiarism, giving automated recommendations, finding related documents in a large repository, or classifying documents based on language and/or stylistic similarities within a language.

Documents are processed as a sequence of **tokens**, where the **granularity** of tokens can either be whole words or individual characters. An **n-gram** is just a sequence of n consecutive tokens (characters or words) occuring in a document; very often, bigrams (_n_=2) or trigrams (_n_=3) are used. If adjacent n-grams collected from a block of text are allowed to overlap, they are called **shingles**, named after the overlapping ceramic shingles (tiles) that cover rooftops. So with e.g. n=4 and word-level granularity, the first four words will form a shingle, the second through fifth words form another one, as do words no. 3-6, etc., as a sliding window. Additionally, the first three words also count as an **incomplete** shingle, and so do the last three words; the first two words and the last two words are likewise shingles, and finally the first word as well as the last word are single-token shingles as well. 

Usually, the entire text of the document is broken down into blocks, and shingles are not allowed to stretch over adjacent blocks. Incomplete shingles thus form at the boundary between blocks, in addition to the beginning or at the end of the entire document. Block are defined as sentences in cases where whole words are considered as tokens, while individual words may serve as blocks if the tokens are of the granularity of single characters. 

The core idea of shingling-based document comparison is that two documents can be considered similar if they mostly contain the same shingles, occurring in more of less the same relative proportions. A quantitative measure of such relatedness of documents is given by **cosine similarity**; ranging from 0 to 1, very similar documents will have a cosine similarity close to 1, while the value of 0 indicates complete dissimilarity (no common shingles). The cosine similarity value is the cosine of the angle between the **occurrence vectors** digested from each document. This occurrence vector of the document contains, for each possible shingle, the number of times that shingle was found in the document; so it is a vector embedded in an infinite-dimensional vector space spanned by the shingles as base vectors, hence the name. The cosine value is computed the exact same way it is done in 3-dimensional Euclidean geometry: by dividing the **scalar product** of the two vectors by the **magnitude** of each vector, where the magnitude of a vector is of course the square root of the scalar product of the vector with itself.

Although in practice, a single document usually has to be compared against a repository of reference documents, here we only compare pairs of documents, eliminating the need for persistent storage and information retrieval aspects for the sake of simplicity. Likewise, the criteria given below for splitting the document into blocks and tokens are much simpler than those demanded by real-life applications.

Students interested in text mining and document similarity based techniques can optionally learn more from the [literature on the general theory](http://nlp.stanford.edu/IR-book/html/htmledition/irbook.html) and [off-the-shelf open source implementations](http://lucidworks.com/blog/whats-a-shingle-in-lucene-parlance/). However, such background knowledge will not be required for completing this laboratory course.

### Documents, blocks, tokens and shingles

For our purposes, a document is a string of characters. 

If the chosen granularity is character-level tokenization, then blocks are defined as words: the maximal nonempty substrings of the document consisting of alphanumeric characters of the English alphabet (`a-zA-Z0-9`). Tokens are defined as the individual characters making up the word. To simplify the problem, special characters and letters of international alphabets are not considered as word-forming characters for the purposes of this lab course.

In case the granularity of tokenization is words (w-shingling), blocks are defined as the maximal nonempty substrings of the document separated by one or more full stop, semicolon, exclamation or question mark characters (but not comma). Tokens are the words occurring in such a block, as defined above.

If the specified shingle size is _n_, then a block _B_ consisting of tokens _B[i]_, with _i_ spanning _1...Length(B)_, will have _Length(B)+n-1_ shingles. The shingle starting at position _j_, with _j_ spanning _(-n+1)...Length(B)_, is the tuple _Shingle(B)[j] := \<B[j], B[j+1], ..., B[j+n-1]\>_, omitting any elements of the tuple where the index of _B[]_ is out of range. 

**Example**:  the document "I thank you!" has the following character bigram shingles: 
* "I" 
* "t" 
* "t", "h" 
* "h", "a" 
* "a", "n" 
* "n", "k" 
* "k" 
* "y" 
* "y", "o" 
* "o", "u" 
* "u" 

Likewise, the document "Join me, and together, we can rule the galaxy as father and son! Come with me." has the following trigram w-shingles:
* "Join" 
* "Join", "me" 
* "Join", "me", "and"  
* "me", "and", "together"
* "and", "together", "we"
* "together", "we", "can"
* "we", "can", "rule"
* "can", "rule", "the"
* "rule", "the", "galaxy"
* "the", "galaxy", "as"
* "galaxy", "as", "father"
* "as", "father", "and"
* "father", "and", "son"
* "and", "son"
* "son"
* "Come"
* "Come", "with"
* "Come", "with", "me"
* "with", "me"
* "me"

### Occurrence vectors, scalar products and cosine similarity

For a document _D_ consisting of blocks _Block(D)[k]_, with _k_ spanning _1..._BlockCount(D)_, the occurrence vector is defined as a function that maps shingle tuples to nonnegative integers, counting the number of occurrences of a shingle in different positions of blocks: _Vector(D) := s -> \#{ k, j | Shingle(Block(D)[k])[j] = s }|_ for any tuple of strings (potential shingle) _s_.

For occurrence vectors _U_ and _V_, the scalar product _U\*V_ is defined as the sum of products of individual coordinates at corresponding positions: _U⋅V := Σ U(s)V(s)_ for _s_ ranging over every tuple of strings. 

Finally, the cosine similarity _cos(U,V)_ of two occurrence vectors is defined as _cos(U,V) := U⋅V / sqrt(U⋅U \* V⋅V)_.

**Implementation note**: Although there are a (countably) infinite number of tuples formed of strings, the occurrence vector of a document of finite size will only have finitely many non-zero values, and thus it is possible to represent it using a finite data structure.

**Implementation note**: Although the scalar product is computed as the sum of an (countably) infinite number of terms, only nonzero terms contribute to the sum; thus it is sufficient to consider those terms where one (or, in fact, both) of the factors is non-zero. Practically speaking, it is sufficient to sum over those shingles that actually occur in one of the documents, of which there are finitely many. 

**Example**: the document "banana" has the following character bigram shingle occurrence vector:
* "b" -> 1
* "b", "a" -> 1
* "a", "n" -> 2
* "n", "a" -> 2
* "a" -> 1

The magnitude of this vector is _sqrt(1+1+4+4+1) = sqrt(11)_. On the other hand, the document "ananas" is digested into the following vector:
* "a" -> 1
* "a", "n" -> 2
* "n", "a" -> 2
* "a", "s" -> 1
* "s" -> 1

This second vector has the same magnitude as the previous one. The scalar product of the two vectors is the summation of the following non-zero terms:
* 1*1 (for shingle "a")
* 2*2 (for shingle "a", "n")
* 2*2 (for shingle "n", "a")

Thus the scalar product evaluates to 9. This makes the cosine similarity equal to _9/sqrt(11 * 11) = 9/11_. Overall, one can say that the two documents "banana" and "ananas" are pretty similar.

### Programming exercise

The recurring programming task during this lab course will be to implement a software module (part of a hypothetical business-critical recommendation system) that can be invoked to compare two documents using cosine similarity, given the preferred granularity of tokenization and a choice of shingle length (parameter _n_). Students will first create a simple single-machine Java solution to this problem, and then, building upon their initial solution over the course of the semester, progress towards designing and realizing distributed systems of communicating functional modules / services connected by various integration middlewares.

The following image gives an overview of the data flow between the various computation activities.
![](running-example/shingling_data_flow.png)

