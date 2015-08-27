**Authors:** Gábor Bergmann

## Estimating Text Similarity by Shingling 

### Overview 

The recurring algorithmic problem used throughout this lab course is a simple method of estimating **similarity of text documents**, which forms the basis of various text mining techniques used in industry for e.g. detecting plagiarism, finding related documents in a large repository, or classifying documents based on language and/or stylistic similarities within a language.

Documents are processed as a sequence of **tokens**, where the **granularity** of tokens can either be whole words or individual characters. An **n-gram** is just a sequence of n consecutive tokens (characters or words) occuring in a document; very often, bigrams (_n_=2) or trigrams (_n_=3) are used. If adjacent n-grams collected from a block of text are allowed to overlap, they are called **shingles**, named after the overlapping ceramic shingles (tiles) that cover rooftops. So with e.g. n=4 and word-level granularity, the first four words will form a shingle, the second through fifth words form another one, as do words no. 3-6, etc., as a sliding window. Additionally, the first three words also count as an **incomplete** shingle, and so do the last three words; the first two words and the last two words are likewise shingles, and finally the first word as well as the last word are single-token shingles as well. 

Usually, the entire text of the document is broken down into blocks, and shingles are not allowed to stretch over adjacent blocks. Incomplete shingles thus form at the boundary between blocks, in addition to the beginning or at the end of the entire document. Block are defined as sentences in cases where whole words are considered as tokens, while individual words may serve as blocks if the tokens are of the granularity of single characters. 

The core idea of shingling-based document comparison is that two documents can be considered similar if they mostly contain the same shingles, occurring in more of less the same relative proportions. A quantitative measure of such relatedness of documents is given by **cosine similarity**, which measures the cosine of the angle between the **occurrence vectors** digested from each document. This occurrence vector of the document contains, for each possible shingle, the number of times that shingle was found in the document; so it is a vector embedded in an infinite-dimensional vector space spanned by the shingles as base vectors, hence the name. The cosine value is computed the exact same way it is done in 3-dimensional Euclidean geometry: by dividing the **scalar product** of the two vectors by the **magnitude** of each vector, where the magnitude of a vector is of course the square root of the scalar product of the vector with itself.

Students interested in text mining and document similarity based techniques can optionally learn more from the [literature on the general theory](http://nlp.stanford.edu/IR-book/html/htmledition/irbook.html) and [off-the-shelf open source implementations](http://lucidworks.com/blog/whats-a-shingle-in-lucene-parlance/). However, such background knowledge will not be required for completing this laboratory course.

### Documents, blocks, tokens and shingles

For our purposes, a document is a string of characters. 

If the chosen granularity is character-level tokenization, then blocks are defined as words: the maximal nonempty substrings of the document consisting of alphanumeric characters of the English alphabet (`a-zA-Z0-9`). Tokens are defined as the individual characters making up the word. To simplify the problem, special characters and letters of international alphabets are not considered as word-forming characters for the purposes of this lab course.

In case the granularity of tokenization is words (w-shingling), blocks are defined as the maximal nonempty substrings of the document separated by one or more full stop, semicolon, exclamation or question mark characters (but not comma). Tokens are the words occurring in such a block, as defined above.

If the specified shingle size is _n_, then a block _B_ consisting of tokens _B[i]_, with _i_ spanning _1...Length(B)_, will have _Length(B)+n-1_ shingles. The shingle starting at position _j_, with _j_ spanning _(-n+1)...Length(B)_, is the tuple _Shingle(B)[j] = \<B[j], B[j+1], ..., B[j+n-1]\>_, omitting any elements of the tuple where the index of _B[]_ is out of range. 

For example, the document "I thank you!" has the following character bigram shingles: 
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
