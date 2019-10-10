:warning: **This syllabus has not yet been updated for the 2019 Autumn semester.**

# Data Analysis Techniques for Performance Evaluation

**Authors:** Ágnes Salánki, Attila Klenik

## How to read this document

This short syllabus summarizes the basics of a typical data analysis workflow, provides a very high-level overview of some useful Python packages (e.g., Pandas, SKLearn and matplotlib), Jupyter Notebook for creating self-contained data analysis reports and the basics of linear regression.

## Requirements

The solution that students submit after the session has to meet the following criteria:
* The solution is documented in the Jupyter Notebook.
* Each plot has the following minimal documentation (where not trivial):
  * Axis names, scales and metrics
  * How the data was acquired? (if the data transformation is not trivial)
* Each plot answer a dedicated question and is interpreted in 1-2 sentences.
* Each exercise is at least started, if not completed. 

## Practice

**Before the laboratory**, you have to perform a performance test on your implementation and upload the results in a well-formed .csv file [here](https://github.com/FTSRG-CSI/BenchmarkDataPool/tree/master/validator/benchmark_files/2018). At the beginning of the lab a collector script will create one large data set from your files (`MERGED.csv`), this will be your input data set to analyze. **Without your uploaded benchmark file, you will not be allowed to start the lab.**

The input files (parts from two Jane Austen novel with varying size) are [here](https://github.com/FTSRG-CSI/BenchmarkDataPool/tree/master/input/texts).

You should run a comparison on **word granularity** with a **shingle size of 2** for each `Sense` (Sense and Sensibility) and `Pride` (Pride and Prejudice) text pair, meaning 36 (6x6) comparisons at the end (`Pride1.txt` and `Sense1.txt`, `Pride1.txt` and `Sense2.txt`, etc.). Please run each comparison independently from each other to assure the computation times to be as precise as possible.

The format of the output is theoretically the same what you used for logging, besides presenting the name of the team as a fifth column. Explicitly:

* it has to contain 5 columns, namely `kind`, `name`, `id`, `time`, `team`;
* `kind` is either `Start` or `End`;
* `name` is the name of the processing node and one of the strings `Tokenize`, `Collect`, `ComputeScalar`, `ComputeCosine`;
* `id` is the the name of the document (`Sense1`, `Pride6`, etc.) or document pair (`Sense1_Pride6`, `Sense6_Pride1`, etc.) the node is working on. **For the document pairs, please follow the syntax above.**
* `time` is the output of your `System.nanoTime()` call;
* `team` is the name of your team.

**Make sure that the `(kind,name,id)` triple forms a unique ID in your CSV!**

[This is the script](https://github.com/FTSRG-CSI/BenchmarkDataPool/blob/master/validator/validateAndMerge.py) which will validate your CSV log file and merge each submission together into a single large CSV. If you feel uncertain about your submission, you should test it with the script above until it does not return with an error. An example CSV file lays [here](https://github.com/FTSRG-CSI/BenchmarkDataPool/blob/master/validator/benchmark_files/example_input.csv).

**If this script fails on your submission then you will not be allowed to start the laboratory.**

Based on our experiences, it is possible that your solution is not fast enough to produce the results for each pair of documents. (Note that Sense6 and Pride6 contains words in order of magnitude of 10.000.) In this case please leave the time column empty (note last row in the output example) but keep the configuration information in each other column.

If you have any questions or comments about the input format feel free to reach me.

----

## The technology stack

### Programming
The primary coding language of this laboratory is Python. In order to spend the laboratory time with meaningful analysis tasks, obtaining a basic understanding of Python syntax is highly recommended before the laboratory session. If you have never used the language, please consider to gain some experience. Many good _getting started_ tutorials are available, an excellent one is [this](https://www.w3schools.com/python/python_intro.asp) by w3schools.

The gathered data will be stored in Pandas dataframes, a great library for table-like data manipulation. A short (10 minutes) introduction of Pandas is available [here](https://pandas.pydata.org/pandas-docs/stable/10min.html#min).

### Visualization
As you will see, visualization is a key component in analytics. Any type of visualization is allowed in the lab, however, the de facto visualization framework of Python is `matplotlib`. A comprehensive guide for matplotlib can be found [here](https://realpython.com/python-matplotlib-guide/).

`Plotly` is an other alternative plotting framework, which produces interactive and professional looking plots, but it is considered harder to use than `matplotlib`. An introduction to Plotly can be found [here](https://plot.ly/python/offline/).

**For the adventurous students**, [here](https://towardsdatascience.com/interactive-visualizations-in-jupyter-notebook-3be02ab2b8cd) is an introduction to using interactive plots and widgets. 

### Reporting
For documenting the tasks, students have to create a Jupyter Notebook, which allows mixing (Python) code and (Markdown) documentation (similarly to R Markdown). An introduction to Jupyter Notebook can be found [here](https://www.datacamp.com/community/tutorials/tutorial-jupyter-notebook). 

The easiest way to get started is to use the appropriate [Docker image](https://hub.docker.com/r/jupyter/scipy-notebook/) to start a Jupyter Notebook server, and simply connect to it through your favorite browser:

`docker run -i -p 8888:8888 -v "$(pwd):/home/jovyan/notebooks" jupyter/scipy-notebook`

Note, that after running this command, the current working directory will be attached to the running container as the `/home/jovyan/notebooks` directory, so the notebooks saved in that directory will be automatically available on the host. After executing the command something similar should appear on the output:

```
Executing the command: jupyter notebook
[I 11:50:17.179 NotebookApp] Writing notebook server cookie secret to /home/jovyan/.local/share/jupyter/runtime/notebook_cookie_secret
[W 11:50:17.540 NotebookApp] WARNING: The notebook server is listening on all IP addresses and not using encryption. This is not recommended.
[I 11:50:17.590 NotebookApp] JupyterLab extension loaded from /opt/conda/lib/python3.6/site-packages/jupyterlab
[I 11:50:17.590 NotebookApp] JupyterLab application directory is /opt/conda/share/jupyter/lab
[I 11:50:17.602 NotebookApp] Serving notebooks from local directory: /home/jovyan
[I 11:50:17.603 NotebookApp] The Jupyter Notebook is running at:
[I 11:50:17.603 NotebookApp] http://(2b34f9d720ea or 127.0.0.1):8888/?token=00989fb56061981545b2caee52a3ea13faf05da78146d5ca
[I 11:50:17.603 NotebookApp] Use Control-C to stop this server and shut down all kernels (twice to skip confirmation).
[C 11:50:17.603 NotebookApp] 
    
    Copy/paste this URL into your browser when you connect for the first time,
    to login with a token:
        http://(2b34f9d720ea or 127.0.0.1):8888/?token=00989fb56061981545b2caee52a3ea13faf05da78146d5ca
```

Accordingly, the server can be reached at `http://127.0.0.1:8888/?token=00989fb56061981545b2caee52a3ea13faf05da78146d5ca` 

----

## Data Analysis Basics
The goal of data analysis projects is extracting data-based information about an observed system or phenomenon. In an ideal case, at the end of the project we have a deeper insight of how our system works (what is happening?) and have some hypotheses about the cause-effect relationships (why is it happening this way?).

In our case, the observed system is the implemented workflow, our goal is to analyze its performance, find the possible bottlenecks and document suggestions for code improvement (both data structures and algorithms).

The analysis usually consists of two steps: exploratory and confirmatory phases.

### Exploratory data analysis (EDA)
This phase consists of activities related to the exploration of the system. It answers the most basic questions related to the [_marginal_ and _joint_ distributions](https://en.wikipedia.org/wiki/Marginal_distribution) of variables, e.g., the marginal distribution of each individual variable and basic relationships between them. Since one- and two-dimensional visualization techniques are excellent (i.e., intuitive, fast, reliable) tools for extracting this information, the exploratory analysis in practice means the plotting of, and inspection into, many graphical plots.

The most frequently used one- and two-dimensional visualization techniques are:

* [Histograms](https://en.wikipedia.org/wiki/Histogram) and [boxplots](https://en.wikipedia.org/wiki/Box_plot) for one-dimensional [numerical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Barcharts](https://en.wikipedia.org/wiki/Bar_chart) for one-dimensional [categorical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Scatterplots](https://en.wikipedia.org/wiki/Scatter_plot) for visualization of two numerical variables;
* [Mosaic plots](https://en.wikipedia.org/wiki/Mosaic_plot) for visualization of two categorical variables;
* Colored/grouped one-dimensional plots (either histograms and boxplots) for visualization of the relationship between a categorical and a numerical variable.


### Confirmatory data analysis (CDA)

At the end of the EDA phase, we already have some ideas, so-called hypotheses about the basic phenomenon in the system. E.g., _the distribution family of the processing time is a two-modal Gaussian_. However, to prove (or publish) these, ad-hoc ideas are not enough, we need _statistically significant_ results. This is the main task of the CDA  phase. Primary tools here are the statistical tests (z-test, chi-square test, etc.).

This laboratory focuses on the exploratory phase, thus, concepts of statistical testing are not covered here.

----

## Data Manipulation 
Data representation can be _long_ or _wide_.
* Long data frames have as few as possible columns, minimally three: the ID of the object, a feature name (what we have measured, observed, etc.) and the value itself.
* Wide data frames have one ID column and the features appear in separate columns.

**Running example:** we have run three experiments on two different documents, each of them producing two processing times (e.g., one for tokenization and one for shingle collection). The results can be stored in both long and wide way.

General Data:
```
  Document.ID Experiment Tokenize.Times ShingleCollecting.Times
1           A          1            0.5                     0.6
2           A          2            0.6                     0.5
3           A          3            0.7                     0.8
4           B          1            1.3                     1.6
5           B          2            1.2                     1.4
6           B          3            1.6                     1.2
```

Long format:
```
   Document.ID Experiment                variable value
1            A          1          Tokenize.Times   0.5
2            A          2          Tokenize.Times   0.6
3            A          3          Tokenize.Times   0.7
4            B          1          Tokenize.Times   1.3
5            B          2          Tokenize.Times   1.2
6            B          3          Tokenize.Times   1.6
7            A          1 ShingleCollecting.Times   0.6
8            A          2 ShingleCollecting.Times   0.5
9            A          3 ShingleCollecting.Times   0.8
10           B          1 ShingleCollecting.Times   1.6
11           B          2 ShingleCollecting.Times   1.4
12           B          3 ShingleCollecting.Times   1.2
```

Wide format:
```
  Document.ID 1_Tokenize.Times 1_ShingleCollecting.Times 2_Tokenize.Times 2_ShingleCollecting.Times 3_Tokenize.Times 3_ShingleCollecting.Times
1           A              0.5                       0.6              0.6                       0.5             0.7                        0.8
2           B              1.3                       1.6              1.2                       1.4             1.6                        1.2
```

The long format allows the exploration of processing time values together, the wide format is ideal for computing an aggregate value over processing times (e.g., the median of times). Somewhere in between, the processing.times.experiment is good for calculating e.g. the sum of the times or for the analysis of only one attribute.

As a conclusion: there is no "ideal" data format, it should be adopted to the characteristics of the task and the variables to be emphasized.

Fortunately, Pandas dataframes provide a so-called [pivot](https://chrisalbon.com/python/data_wrangling/pandas_long_to_wide/) operation to transform long data format to wide format.

---
## Regression
Regression is one of the most frequently used machine learning methods; the goal is to find a function that estimates a single numeric _target variable_ we want to predict, based on given _input variables_, so that the estimate is as good as possible. Assuming that a function family (linear, exponential, etc.) has already been chosen, the main task of regression is to choose the parameters of the function (that identify a single member of the family) so that the function fits the data (estimates/predicts the target variable) as well as possible (minimizing some measure of error).

**Note:** choosing a function family is not in the scope of regression, it has to be performed in another way. In this example it is going to be a human task and detection will be made by visualization.

Then, what does regression do? It computes:
* the best parametrization minimizing estimation error, 
* the residuals for given data points and
* the goodness of fitting -- a numeric value indicating how well the function works.

### Details
The example above is simple enough to give an idea what we can expect while using the `lm` function. Below, there is a brief summary about the basic definitions of linear regression. 

Assuming linear relationship between two numeric variables `X` and `Y`, we are searching for the best `(a, b)` parametrization of the line `Y = aX + b`. `X` and `Y` are variables with `(x_i, y_i)` data points in pairs. After we computed coefficients `a` and `b`, we can calculate a target `f(x_i)` value for each `x_i` data point.

* **Residual** -- the difference between estimated `f(x)` and actual `y` value for a single `x_i` data point.
* **LSE** -- Least Square Error is computed as the sum of residual squares: `LSE = sum(y - f(x))^2)`
* **R-square values** -- it is a good indicator how strong the established relationship is: it determines _how the variance of the target variable can be explained by the variance of input variables_. In case of linear regression, it is simply the (Pearson's) correlation coefficient between Y and the vector containing the predicted values.

**Acceptance rules of thumb:** the linear model is considered good, if
* the R-square value is high enough and
* the distribution of residuals is Gaussian.

A nice overview of using either the SKLearn or Statsmodels library for linear regression problems can be found [here](https://towardsdatascience.com/simple-and-multiple-linear-regression-in-python-c928425168f9) 

## Exercises
1. Your earned 1 point with generating an appropriate input for your analysis. Yay. (1p)
1. Write a script which will transform your .csv into a data frame containing only processing times of nodes in `ms` and not the output of the `System.nanoTime()` call. (1p)
1. Analyze _your own_ processing times first! How does the processing time of the individual task types scale according to the input sizes (note, that the size of the input texts increase exponentially)? (1p)
1. How determined are the processing times among different rounds of running? (Note that you will run the Tokenize process e.g. on Sense1 6 times) (1p)
1. How do the executed steps of the workflow contribute to the total execution time? How does this change when increasing the input size? Can you guess the performance bottleneck of your solution based on these data? (3p)
1. Read in the large .csv file containing the results of other teams and compare your times with those of other teams. (2p)
1. Document your results in a Jupyter Notebook file and upload it to your repository. (1p)

The team with the best visualization gets 1 bonus point.

## References
* [Python](https://www.w3schools.com/python/python_intro.asp)
* [Pandas](https://pandas.pydata.org/pandas-docs/stable/10min.html#min)
* [Matplotlib](https://realpython.com/python-matplotlib-guide/)
* [Plotly](https://plot.ly/python/offline/) (optional)
* [Interactive visualization](https://towardsdatascience.com/interactive-visualizations-in-jupyter-notebook-3be02ab2b8cd) (very optional)
* [Jupyter Notebook](https://www.datacamp.com/community/tutorials/tutorial-jupyter-notebook)
* [Pandas pivot](https://chrisalbon.com/python/data_wrangling/pandas_long_to_wide/)
* [Linear regression in Python](https://towardsdatascience.com/simple-and-multiple-linear-regression-in-python-c928425168f9)