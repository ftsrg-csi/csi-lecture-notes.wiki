**Data Analysis Techniques for Benchmark Evaluation**

Author: Ágnes Salánki

#### How to read?
This short note summarizes the basics of a typical data analysis workflow, provides a very high-level overview of the R language and some comments about linear regression.

The note may contain definitions and concepts (mostly related to previous Probability Theory studies) you may not be familiar with, but their solid knowledge _is a requirement for passing_. You can find links to wikipedia articles or other sources in the text by these concepts; skimming them at least superficially is highly recommended.

The primary coding language of this laboratory is R. In order to spend the laboratory time with meaningful analysis tasks, obtaining a basic understanding of R syntax is required before the laboratory session. Many good R _getting started_ tutorials are available, an excellent one is the [Introducation to R](https://www.datacamp.com/courses/free-introduction-to-r) by Datacamp. It contains six chapters (~4 hours altogether), 1-2-3 and 5 will cover the material of the lab-starting test. Datacamp offers an interactive framework for learning R, thus, no prior installation of R is required.

##### Running example
A certain three-dimensional data set, simulating the results of a document comparison performance test, will appear frequently in the code snippets below. The variables to be analyzed are the type of the similarity metric (whether the tokenization granularity is character-level or word-level), the length of the input text and the processing time. (As you can see, this data is an artificial data set.)

```{r}
set.seed(25)
benchmarking.results <- data.frame(task.id = c(rep("VectorizationWords", times = 100),
                                               rep("VectorizationChars", times = 100)),
                                   intput.length = rpois(n = 200, lambda = 100),
                                   processing.time = c(rnorm(n = 100), rnorm(n = 100, mean = 15)))
```

Have fun! :)

---

## Data Analysis Basics
The goal of data analysis projects is extracting data-based information about an observed system or phenomenon. In ideal case, at the end of the project we have deeper insight how our system works (what is happening?) and have some hypotheses about the cause-effect relationships (why is it happening in this way?).

In our case, the observed system is the implemented workflow, our goal is to analyze its performance, find the possible bottlenecks and document suggestions for code improvement (both data structures and algorithms).

The analysis usually consists of two steps: exploratory and confirmatory phases.

####Exploratory data analysis (EDA)
This phase consists of activities related to the exploration of the system. It answers the most basic questions related to the [_marginal_ and _joint_ distributions](https://en.wikipedia.org/wiki/Marginal_distribution) of variables, e.g., the marginal distribution of each individual variable and basic relationships between them. Since one- and two-dimensional visualization techniques are excellent (i.e. intuitive, fast, reliable) tools for extracting this information, the exploratory analysis in practice means the plotting of, and inspection into, many graphical plots.

The most frequently used one- and two-dimensional visualization techniques are:

* [Histograms](https://en.wikipedia.org/wiki/Histogram) and [boxplots](https://en.wikipedia.org/wiki/Box_plot) for one-dimensional [numerical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Barcharts](https://en.wikipedia.org/wiki/Bar_chart) for one-dimensional [categorical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Scatterplots](https://en.wikipedia.org/wiki/Scatter_plot) for visualization of two numerical variables;
* [Mosaic plots](https://en.wikipedia.org/wiki/Mosaic_plot) for visualization of two categorical variables;
* Colored/grouped one-dimensional plots (either histograms and boxplots) for visualization of the relationship between a categorical and a numerical variable.

For visualization of our one- and two-dimensional distributions, we use the `qplot` (quick plot) function of the R software package `ggplot2`. For an introduction into more sophisticated visualizations, see the _Grammar of graphics_ part.

```{r}
library(ggplot2)

benchmarking.results <- data.frame(task.id = c(rep("VectorizationWords", times = 100),
                                               rep("VectorizationChars", times = 100)),
                                   intput.length = rpois(n = 200, lambda = 100),
                                   processing.time = c(rnorm(n = 100), rnorm(n = 100, mean = 15)))
## 1-dimensional distributions
qplot(data = benchmarking.results, task.id, geom = "bar")
```
![](eda/1d_barchart.png)

```{r}
qplot(data = benchmarking.results, x = "length",
      y = intput.length, geom = "boxplot")
```
![](eda/1d_boxplot.png)


```{r}
qplot(data = benchmarking.results, x = processing.time, geom = "histogram")
```
![](eda/1d_hist.png)

```{r}
## 2D distributions: 2 numeric
qplot(data = benchmarking.results, x = intput.length, y = processing.time)

## 2D distributions: 1 categorical, 1 numerical
qplot(data = benchmarking.results, x = task.id,
      y = processing.time, geom = "boxplot")
```

![](eda/2D_scatter.png)

![](eda/2d_categorical.png)

####Confirmatory data analysis (CDA)

At the end of the EDA phase, we already have some ideas, so called hypotheses about basic phenomenon in the system. E.g., _the distribution family of the processing time is a two-modal Gaussian_. However, to prove (or publish) these, ad-hoc ideas are not enough, we need _statistically significant_ results. This is the main task of the CDA  phase. Primary tools here are the statistical tests (z-test, chi-square test, etc.).

This laboratory focuses on the exploratory phase, thus, concepts of statistical testing are not covered here.

---
### Outline of the laboratory
The tasks to be performed are the following:

1. Data collection -- for each run, the most relevant features of the input data (#characters, domains and codomains of the distribution, etc.) and the processing time (time spent in the workflow item) should be stored, preferably in .csv file, in a [tidy](https://ramnathv.github.io/pycon2014-r/explore/tidy.html) format;
2. Data exploration -- determination of processing times, looking for performance bottlenecks
3. Creation of relationship hypotheses -- determination of theoretical relationships between the input size and the processing time of functions (using big O notations), based on the implementation;
4. Relationship exploration -- with visual analysis, validate theoretical estimations;
5. Linear model fitting -- create a linear model for at least one variable pair and evaluate the output;
6. *Exponential model fitting;
7. Benchmark evaluation -- comparison the results of teams;
7. Documentation -- document your results in the Rmd template.

---

## The R language

The R language is a popular framework, tailored to statistical analysis and visualization. With its more than 7000 packages, everything can be found from the basic data manipulation until complex machine learning functions.

### Basic Data Types
Similarly to MATLAB, R can handle vectors, lists and matrices efficiently. Its biggest advantage is its _data frame concept_, which allows collection of values with identical data types into a separate column and thus, to make it easier for developers to think in (actually Excel-like) tables.

Data frames are tables, where each column represents a vector of values of a single type, and all column vectors have the same length. For example, data frames are suitable for representing measurement results, with columns representing dimensions (statistical variables) and each row of the data frame corresponding to a data point.

In R, data frame columns can be referred by name using the `$` operator and not only with indexes as we get used to it in other languages. Several packages are able to handle columns of data frames as separate objects, which can cause a much readable and maintainable code.

E.g., the `ggplot2` code snippets above used the same concept: the first parameter of the `qplot` function is the name of the data frame and later only the column names are required:
`qplot(data = benchmarking.results, x = intput.length, y = processing.time)` or
`qplot(x = benchmarking.results$intput.length, y = benchmarking.results$processing.time)` and not
`qplot(data = benchmarking.results, x = benchmarking.results$intput.length, y = benchmarking.results$processing.time)`

### Advanced plotting: the `ggplot2` package
R has several built-in visualization functions (see `?hist()`, `?boxplot()`, `?plot()` and `?mosaicplot()` for help) and they are excellent tools for exploring the data set. However, there are packages for much more sophisticated, publication-ready charts. Packages `lattice` and `ggplot2` create static charts with many customizing functions for colors, sizes, etc. The short paragraphs below summarizes the main concepts of `ggplot2`.

The main trick of `ggplot2` charts is the layered visualization. That means that different layers are connected with a `+` sign, defining 
* the underlying data
* the exact binding to it (so called geom layers) and
* the parameters responsible for the appearance (such background color, fonts, etc.).

This is the so called _Grammar of graphics_ concept in information visualization.

Example: we would like to plot the relationship between the input size and processing time, separating the different tasks.

First, we declare which data we would like to use. 
```{r}
base <- ggplot(benchmarking.results)
base
> Error: No layers in plot
```

At this point, we cannot plot anything, since no layers are defined. To create a simple scatterplot, we add a point layer with the `geom_point()` function. Rule of thumb: everything inside the `aes()` function is data binding, everything else is a global setting.

_Note: several layers -- e.g. points, lines, boxplot, histogram, area, density, line range -- are available, for the full list, visit the [ggplot2 documentation](http://docs.ggplot2.org/current/)_.

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base
```
![](eda/geom_point.png)

If we would like to extend our plot with another geom layer, we just concatenate them with a `+` sign, e.g.:

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time))
base
```
![](eda/geom_line.png)

Inside the `aes()` function we can set up the color, size, etc. of the points and lines if _it depends on the data itself_. Aesthetic features set up outside the function are valid for every represented data point.

Compare the difference between

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id, size = 1.2))
base
```
![](eda/geom_line_param.png)

and 

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id), size = 1.2)
base
```
![](eda/geom_line_param2.png)

With the `facet_grid` functions, we can separate the plots along the values of a column, like this:

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id), size = 1.2) +
  facet_grid(. ~ task.id)
base
```
![](eda/facet.png)

We use the `scale_*` functions to fine-tune everything inside the `aes` (including axes), e.g.

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id), size = 1.2) +
  facet_grid(. ~ task.id) +
  scale_color_brewer(palette = "Set1") +
  scale_x_continuous(trans = "log2")
base
```
![](eda/scale.png)

We use the `theme*` functions to fine-tune everything outside the `aes` scope, like background color, font size, etc.

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id), size = 1.2) +
  facet_grid(. ~ task.id) +
  scale_color_brewer(palette = "Set1") +
  scale_x_continuous(trans = "log2") +
  theme_bw()
base
```
![](eda/theme.png)

There are a couple of themes you can use.

![](eda/theme_classic.png) ![](eda/theme_economist.png) ![](eda/theme_minimal.png) ![](eda/theme_tufte.png)
![](eda/theme_wsj.png) ![](eda/theme_xkcd.png)

For the full list of parameters, visit the _[ggplot2 documentation](http://docs.ggplot2.org/current/)_.

### Data Manipulation in R
Data representation can be _long_ or _wide_.
* Long data frames have as few as possible number of columns, minimally three: ID of the object, a feature name (what we have measured, observed, etc.) and the value itself.
* Wide data frames have one ID column and the features appear in separate columns.

Running example: we have run three experiments on two different documents, each of them producing two processing time (e.g., one for vectorization and one for tokenization).

The results can stored both in long and wide way:

```{r}
>processing.times.experiments
  Document.ID Experiment Processing.Time1 Processing.Time2
1           A          1              0.5              0.6
2           A          2              0.6              0.5
3           A          3              0.7              0.8
4           B          1              1.3              1.6
5           B          2              1.2              1.4
6           B          3              1.6              1.2
```

```{r}
>processing.times.long
   Document.ID Experiment         variable value
1            A          1 Processing.Time1   0.5
2            A          2 Processing.Time1   0.6
3            A          3 Processing.Time1   0.7
4            B          1 Processing.Time1   1.3
5            B          2 Processing.Time1   1.2
6            B          3 Processing.Time1   1.6
7            A          1 Processing.Time2   0.6
8            A          2 Processing.Time2   0.5
9            A          3 Processing.Time2   0.8
10           B          1 Processing.Time2   1.6
11           B          2 Processing.Time2   1.4
12           B          3 Processing.Time2   1.2
```

```{r}
>processing.times.wide
Document.ID 1_Processing.Time1 1_Processing.Time2 2_Processing.Time1 2_Processing.Time2
1           A                0.5                0.6                0.6                0.5
2           B                1.3                1.6                1.2                1.4
  3_Processing.Time1 3_Processing.Time2
1                0.7                0.8
2                1.6                1.2
```

The long format allows exploration of processing time values together, the wide format is ideal for computing an aggregate value over processing times (e.g., the median of times). Somewhere in between, the processing.times.experiment is good for calculate e.g. the sum of the times or for analysis of only one attribute.

As a conclusion: there is no "ideal" data format, it should adopt to the characteristics of the task and the variables to be emphasized.
Fortunately, there is a package called `reshape2` which allows these transformations between the long and wide formats with two functions: `melt` and `dcast`.

Their usage is quite obvious, please, check the parametrization with `?melt` and `?dcast` before the lab, since effective usage of these functions can speed up the analysis and development process extremely.

In our example, considering that the initial data was stored in a long format, a typical conversion looks like this:
```{r}
processing.times.wide <-
	dcast(processing.times.long, formula = Document.ID ~ Experiment + variable, 
                          value.var = "value")
```

The opposite direction is "melting" the wide(r) format into a long one:

```{r}
processing.times.long <- melt(processing.times.experiment, id.vars = c("Document.ID", "Experiment"))
```

---
## Regression
Regression is one of the most frequently used machine learning methods; the goal is to find a function that estimates a single numeric _target variable_ we want to predict, based on given _input variables_, so that the estimate is as good as possible. Assuming that a function family (linear, exponential, etc.) has already been chosen, the main task of regression is to choose the parameters of the function (that identify a single member of the family) so that the function fits the data (estimates/predicts the target variable) as well as possible (minimizing some measure of error).

Note: choosing a function family is not in the scope of regression, it has to be performed in another way. In this example it is going to be a human task and detection will be made by visualization.

Then, what does regression do? It computes:
* the best parametrization minimizing estimation error, 
* the residuals for given data points and
* the goodness of fitting -- a numeric value indicating how well the function works.

Example: there are only two variables, `X` and `Y`, inspecting their scatterplot we see the following:

```{r}
qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
```
![](eda/lin.regr..png)

We suspect that there is a linear relationship between them. Considering an y = ax + b relationship, we can visually estimate even the parameters: b ~ 150 (intersection of the curve and the axis y), a ~ 3 ((450 - 150) / 100).

With the `lm` (_linear model_) function we can calculate the _most fitting_ line (exact definition below).

```{r}
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
    149.173        3.063  

```
The linear model object returns with the `a` and `b` coefficients: the slope of the line (in our formula `a` ) is 3.063, while the intercept (in our formula `b`) is 149.173.

To plot the line with the points, we have to extract the parameters and add another layer to our plot:

```{r}
a <- fit$coefficients[[2]]
b <- fit$coefficients[[1]]

example.data$fitted <- a  * example.data$x + b

qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y") +
  geom_line(data = example.data, aes(x = x, y = fitted), size = 1.2, col = "red")
```
![](eda/lin.regr.fitted.png)

### Details
The example above is simple enough to give an idea what we can expect while using the `lm` function. Below, there is a brief summary about the basic definitions of linear regression. 

Assuming linear relationship between two numeric variables X and Y, we are searching for the best (a, b) parametrization of the line Y = aX + b. X and Y are variables with (x_i, y_i) data points in pairs. After we computed the a and b coefficients, we can calculate a target f(x_i) value for each x_i data point.

* **Residual** -- the difference between estimated f(x) and actual y value for a single x_i data point.
* **LSE** -- Least Square Error is computed as the sum of residual squares: LSE = sum(y - f(x))^2)
* **R-square values** -- it is a good indicator how strong the established relationship is: it determines _how the variance of the target variable can be explained by variance of input variables_. In case of linear regression, it is simply the (Pearson's) correlation coefficient between Y and the vector containing the predicted values.

Acceptance rules of thumb: the linear model is considered good, if
* the R-square value is high enough and
* the distribution of residuals is Gaussian.

Both criteria can be extracted from the output of the `lm` function: residuals are stored in `fit$residuals`, R-square value is presented in the `summary` (call `summary(fit)`).

## Questions
1. A linear relationship is suspected between q and w. Estimate the slope and the interception of the line and write R code for (a) store them into local variables a_est and b_est; (b) fit a linear model and (c) print to output whether the difference between the estimated and fitted slope is smaller than 0.
![](eda/exercise1.png)
2. We have tested our engine with different model sizes, each experiment was run five times. Runtime results are presented in the figure below. What is the relationship between the model size and the runtime?
![](eda/exercise2.png)
3. We had three two-dimensional data sets, all of them with variables `x` and `y`. We have run a linear model fitting for all of them, these are the inputs:
```{r}
summary(fit.A)
Call:
lm(formula = y ~ x, data = example.data)

Residuals:
   Min     1Q Median     3Q    Max 
-93.49 -36.90 -12.47  19.35 855.02 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -28.75      18.18  -1.582    0.117    
x               1.72       0.34   5.060 1.94e-06 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 95.45 on 99 degrees of freedom
Multiple R-squared:  0.2055,	Adjusted R-squared:  0.1974 
F-statistic:  25.6 on 1 and 99 DF,  p-value: 1.937e-06
```

```{r}
> summary(fit.B)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-69.747 -24.894  -5.821  21.748  89.675 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -8.844      7.073  -1.250    0.214    
x              1.088      0.134   8.119 1.41e-12 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 36.88 on 98 degrees of freedom
Multiple R-squared:  0.4022,	Adjusted R-squared:  0.3961 
F-statistic: 65.92 on 1 and 98 DF,  p-value: 1.411e-12
```


```{r}
> font_import(pattern = "[X/x]kcd", prompt=FALSE)
Scanning ttf files in C:\Windows\Fonts ...
Extracting .afm files from .ttf files...
C:\Windows\Fonts\xkcd.ttf => C:/Users/Agnes/Documents/R/win-library/3.2/extrafontdb/metrics/xkcd
Found FontName for 1 fonts.
Scanning afm files in C:/Users/Agnes/Documents/R/win-library/3.2/extrafontdb/metrics
Writing font table in C:/Users/Agnes/Documents/R/win-library/3.2/extrafontdb/fontmap/fonttable.csv
Writing Fontmap to C:/Users/Agnes/Documents/R/win-library/3.2/extrafontdb/fontmap/Fontmap...
> fonts()
[1] "xkcd"
> loadfonts(device="win")
Registering font with R using windowsFonts(): xkcd
> base <- ggplot(benchmarking.results)
> base <- base + geom_point(aes(x = intput.length, y = processing.time))
> base <- base +  geom_line(aes(x = intput.length, y = processing.time,
+                               col = task.id), size = 1.2) +
+   facet_grid(. ~ task.id) +
+   scale_color_brewer(palette = "Set1") +
+   scale_x_continuous(trans = "log2") +
+   xkcdaxis(c(80, 140), c(0, 15))
> base
> base <- ggplot(benchmarking.results)
> base <- base + geom_point(aes(x = intput.length, y = processing.time))
> base <- base +  geom_line(aes(x = intput.length, y = processing.time,
+                               col = task.id), size = 1.2) +
+   facet_grid(. ~ task.id) +
+   scale_color_brewer(palette = "Set1") +
+   scale_x_continuous(trans = "log2") +
+   xkcdaxis(c(60, 140), c(0, 20))
> base
> fit <- lm(formula = y ~ x, data = example.data)
Error in is.data.frame(data) : object 'example.data' not found
> fit
Error: object 'fit' not found
> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- 3.05 * example.data$x + rnorm(n = 100, sd = 6) + 150.5
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
    149.173        3.063  

> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
    149.173        3.063  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
     Min       1Q   Median       3Q      Max 
-10.4621  -3.7340  -0.8731   3.2622  13.4513 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) 149.1733     1.0610   140.6   <2e-16 ***
x             3.0632     0.0201   152.4   <2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 5.532 on 98 degrees of freedom
Multiple R-squared:  0.9958,	Adjusted R-squared:  0.9958 
F-statistic: 2.322e+04 on 1 and 98 DF,  p-value: < 2.2e-16

> ?lm
> a <- c(runif(n = 100, min = 0, max = 100))
> b <-  200 - 1.3 * a
> plot(a, b)
> a <- c(runif(n = 100, min = 0, max = 100))
> b <-  200 - 1.3 * a + rnorm(n = 100)
> plot(a, b)
> a <- c(runif(n = 100, min = 40, max = 100))
> b <-  200 - 1.3 * a + rnorm(n = 100)
> plot(a, b)
> a <- c(runif(n = 100, min = 80, max = 100))
> b <-  200 - 1.3 * a + rnorm(n = 100)
> plot(a, b)
> fit$residuals
          1           2           3           4           5           6           7           8           9 
  1.6934767   3.2075561  -6.9618879  -2.0882329  13.4512953  -6.1584036  -4.3549187  -4.5168602   9.1682054 
         10          11          12          13          14          15          16          17          18 
-10.4620558  -7.7180982   1.1254015  -0.2422835  -7.1773961   7.3315389  -7.1228733  -6.2769426   8.8610658 
         19          20          21          22          23          24          25          26          27 
  1.3304510  -1.9460188  11.9797301  -5.9614855   0.7712848  -2.8068593   8.3491201  -1.2005711   1.3763269 
         28          29          30          31          32          33          34          35          36 
 -6.1784502   1.4108608  -5.0955280   9.5026386  -2.8102577  -7.8391755  -6.8408051   0.9221337   3.4385148 
         37          38          39          40          41          42          43          44          45 
  1.6047685  -2.7759090  -2.9713169  -2.6674272   7.1388581  11.0751480   0.3018125  -1.8158224  -7.0528714 
         46          47          48          49          50          51          52          53          54 
 10.8576412   5.8402699  -1.4047198   1.7700726  -9.0283158  -4.4568205 -10.1380445  -1.8581571  -2.3119389 
         55          56          57          58          59          60          61          62          63 
  5.2572681  -3.0019266  -3.4966355   0.8445988  -4.7073140  -1.5104096   4.0674459   2.8102989  -5.9152508 
         64          65          66          67          68          69          70          71          72 
  4.9307834  -1.5700400  -1.5762278   7.6457176   8.4126352  -2.8937813  -3.3643662   3.4263093   7.5900051 
         73          74          75          76          77          78          79          80          81 
 -2.8016018  -0.5456225   9.8285674   4.0930770   8.5868368  -1.3153904   2.2692541  -6.6723648  -3.6689084 
         82          83          84          85          86          87          88          89          90 
  3.1877562  -2.2981424  -3.9293987   1.5284363  -0.3124172   6.2282545  -7.2208539  -2.2299582   1.2774290 
         91          92          93          94          95          96          97          98          99 
  4.1695662   9.0614342   0.5504538  -5.7856877  -0.4444326  -2.8422407   1.8194801   2.5591548   2.2940737 
        100 
 -6.6035891 
> fit$qr
$qr
    (Intercept)             x
1         -10.0 -4.503566e+02
2           0.1 -2.751785e+02
3           0.1 -1.084545e-01
4           0.1  1.635814e-01
5           0.1 -1.173246e-01
6           0.1  1.954628e-01
7           0.1  6.499493e-02
8           0.1 -3.986710e-02
9           0.1 -1.382570e-01
10          0.1 -5.999831e-02
11          0.1 -4.334526e-02
12          0.1 -3.042810e-02
13          0.1  1.858070e-01
14          0.1  5.146844e-02
15          0.1  9.019014e-02
16          0.1 -1.089252e-01
17          0.1  3.359377e-02
18          0.1  1.020995e-01
19          0.1  1.078340e-02
20          0.1  1.025342e-01
21          0.1 -1.477436e-01
22          0.1  1.330373e-03
23          0.1 -1.288802e-01
24          0.1 -1.064973e-01
25          0.1 -5.646350e-02
26          0.1 -5.339584e-02
27          0.1 -1.361301e-01
28          0.1  5.294191e-02
29          0.1  3.114547e-02
30          0.1 -7.603093e-02
31          0.1  1.366178e-01
32          0.1 -3.561325e-02
33          0.1 -7.649066e-02
34          0.1 -1.255984e-01
35          0.1  1.398479e-01
36          0.1 -1.575872e-02
37          0.1  1.786803e-01
38          0.1 -2.663052e-02
39          0.1 -1.057277e-01
40          0.1 -1.175683e-01
41          0.1  9.598589e-02
42          0.1 -7.094973e-02
43          0.1  4.352508e-02
44          0.1  1.079040e-01
45          0.1  4.159020e-02
46          0.1 -5.865325e-02
47          0.1  1.976201e-01
48          0.1  9.475076e-02
49          0.1 -1.420293e-01
50          0.1  9.801716e-02
51          0.1 -1.135068e-01
52          0.1  1.009059e-01
53          0.1  1.342534e-01
54          0.1  1.659737e-02
55          0.1  2.906834e-02
56          0.1 -1.188042e-01
57          0.1 -1.170377e-01
58          0.1  3.607165e-02
59          0.1 -9.576438e-02
60          0.1 -1.142587e-01
61          0.1 -1.206031e-01
62          0.1 -7.665948e-02
63          0.1 -5.170306e-02
64          0.1  8.382152e-02
65          0.1  6.288549e-02
66          0.1  1.427043e-01
67          0.1  9.338552e-03
68          0.1  1.627645e-01
69          0.1  7.191145e-02
70          0.1 -7.285768e-02
71          0.1  1.550070e-01
72          0.1 -1.125039e-01
73          0.1 -1.352778e-01
74          0.1  1.202893e-01
75          0.1 -7.966881e-02
76          0.1  6.100477e-03
77          0.1 -1.119707e-01
78          0.1  1.456120e-01
79          0.1 -9.677711e-02
80          0.1 -9.571288e-02
81          0.1  5.566974e-02
82          0.1 -3.712388e-02
83          0.1  2.707500e-02
84          0.1 -1.412834e-01
85          0.1  1.309844e-01
86          0.1  1.151790e-01
87          0.1 -4.987094e-02
88          0.1 -1.840479e-02
89          0.1  1.227186e-01
90          0.1  4.042156e-02
91          0.1  1.217513e-02
92          0.1 -8.271090e-02
93          0.1  5.985928e-02
94          0.1  6.393648e-02
95          0.1 -1.590707e-01
96          0.1 -1.940162e-02
97          0.1  6.918754e-02
98          0.1  1.657964e-01
99          0.1 -7.871054e-02
100         0.1 -9.988945e-02
attr(,"assign")
[1] 0 1

$qraux
[1] 1.100000 1.089949

$pivot
[1] 1 2

$tol
[1] 1e-07

$rank
[1] 2

attr(,"class")
[1] "qr"
> fit$terms
y ~ x
attr(,"variables")
list(y, x)
attr(,"factors")
  x
y 0
x 1
attr(,"term.labels")
[1] "x"
attr(,"order")
[1] 1
attr(,"intercept")
[1] 1
attr(,"response")
[1] 1
attr(,".Environment")
<environment: R_GlobalEnv>
attr(,"predvars")
list(y, x)
attr(,"dataClasses")
        y         x 
"numeric" "numeric" 
> fit$model
           y          x
1   278.3333 41.6118426
2   365.2027 69.4763654
3   187.7925 14.8800637
4   421.9745 89.7385047
5   200.7288 12.4392084
6   444.7782 98.5115723
7   336.6059 62.6096174
8   248.0521 33.7538369
9   178.8010  6.6790380
10  225.1377 28.2141610
11  241.9190 32.7967218
12  261.6508 36.3512485
13  442.5551 95.8544992
14  322.3814 58.8874167
15  369.5302 69.5427963
16  187.2347 14.7505387
17  308.2147 53.9686928
18  381.0986 72.8200031
19  296.5945 47.6917678
20  370.6578 72.9396072
21  173.6159  4.0685359
22  281.3343 45.0904974
23  178.3081  9.2593377
24  193.5973 15.4186407
25  246.9284 29.1868651
26  239.9646 30.0310191
27  172.8019  7.2643209
28  324.6224 59.2928848
29  313.8388 53.2949718
30  216.9897 23.8023281
31  410.8368 82.3186988
32  253.3444 34.9244053
33  213.8586 23.6758219
34  173.4624 10.1624315
35  404.9790 83.2075560
36  276.3293 40.3879468
37  438.3948 93.8933779
38  260.9506 37.3962594
39  194.0816 15.6304283
40  184.4046 12.3721348
41  374.2230 71.1376623
42  237.4435 25.2005656
43  323.1649 56.7015747
44  375.3144 74.4172598
45  314.1793 56.1691379
46  247.5911 28.5842940
47  458.5953 99.1052042
48  364.6383 70.7977822
49  168.2231  5.6409996
50  359.7680 71.6966253
51  186.0388 13.4897773
52  361.0933 72.4915409
53  397.4829 81.6680543
54  297.8529 49.2916478
55  315.9343 52.7233894
56  183.0283 12.0320483
57  184.0227 12.5181539
58  317.4250 54.6505517
59  200.7440 18.3721073
60  188.3514 13.2828701
61  188.5813 11.5370251
62  224.3657 23.6293639
63  236.6768 30.4968348
64  361.7611 67.7902901
65  337.6126 62.0291451
66  404.8884 83.9935567
67  301.6918 47.2941763
68  431.7867 89.5137132
69  343.8972 64.5128930
70  221.3957 24.6755390
71  420.2613 87.3790017
72  198.9310 13.7657610
73  169.3424  7.4988577
74  387.0246 77.8254303
75  228.8473 22.8012624
76  295.4097 46.4031277
77  200.3772 13.9124701
78  407.6003 84.7937035
79  206.8669 18.0934257
80  198.8223 18.3862781
81  329.4313 60.0435250
82  258.0691 34.5087136
83  306.6986 52.1748662
84  163.1523  5.8462529
85  398.1140 80.7684939
86  382.9502 76.4191915
87  250.3647 31.0009953
88  263.4394 39.6598036
89  387.3881 78.4939308
90  321.5245 55.8475537
91  300.6067 48.0747411
92  225.5159 21.9641451
93  337.1822 61.1963962
94  334.2829 62.3183537
95  151.6438  0.9515758
96  266.9778 39.3854991
97  346.3143 63.7633316
98  428.4889 90.3480222
99  222.1206 23.0649583
100 195.3705 17.2369772
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
    149.173        3.063  

> fit$effects
  (Intercept)             x                                                                       
-2.871278e+03 -8.429340e+02 -6.811994e+00 -2.700476e+00  1.362604e+01 -6.859965e+00 -4.690961e+00 
                                                                                                  
-4.559121e+00  9.401594e+00 -1.044792e+01 -7.750614e+00  1.056697e+00 -9.167933e-01 -7.475543e+00 
                                                                                                  
 6.924910e+00 -6.971661e+00 -6.525011e+00  8.421071e+00  1.146288e+00 -2.387231e+00  1.223970e+01 
                                                                                                  
-6.119165e+00  9.784036e-01 -2.662449e+00  8.353356e+00 -1.204930e+00  1.603757e+00 -6.480725e+00 
                                                                                                  
 1.169651e+00 -5.036472e+00  8.965937e+00 -2.864436e+00 -7.778831e+00 -6.642881e+00  3.763829e-01 
                                                                                                  
 3.328712e+00  9.502250e-01 -2.855253e+00 -2.829062e+00 -2.492000e+00  6.715991e+00  1.111997e+01 
                                                                                                  
 2.592006e-02 -2.272079e+00 -7.323343e+00  1.086801e+01  5.132665e+00 -1.824126e+00  2.014030e+00 
                                                                                                  
-9.456873e+00 -4.292772e+00 -1.057470e+01 -2.388234e+00 -2.512391e+00  5.021878e+00 -2.823037e+00 
                                                                                                  
-3.322695e+00  5.895879e-01 -4.592973e+00 -1.344255e+00  4.251375e+00  2.871116e+00 -5.924352e+00 
                                                                                                  
 4.541996e+00 -1.900173e+00 -2.129981e+00  7.465602e+00  7.802681e+00 -3.249201e+00 -3.314200e+00 
                                                                                                  
 2.838089e+00  7.751244e+00 -2.576559e+00 -1.036578e+00  9.897815e+00  3.922033e+00  8.746582e+00 
                                                                                                  
-1.877290e+00  2.386433e+00 -6.558168e+00 -3.978825e+00  3.137810e+00 -2.527948e+00 -3.687531e+00 
                                                                                                  
 1.007518e+00 -7.890555e-01  6.214021e+00 -7.323243e+00 -2.727719e+00  1.010231e+00  3.981504e+00 
                                                                                                  
 9.139205e+00  2.287994e-01 -6.118765e+00 -1.527322e-01 -2.941838e+00  1.471692e+00  1.940707e+00 
                            
 2.360637e+00 -6.477691e+00 
> fit$terms
y ~ x
attr(,"variables")
list(y, x)
attr(,"factors")
  x
y 0
x 1
attr(,"term.labels")
[1] "x"
attr(,"order")
[1] 1
attr(,"intercept")
[1] 1
attr(,"response")
[1] 1
attr(,".Environment")
<environment: R_GlobalEnv>
attr(,"predvars")
list(y, x)
attr(,"dataClasses")
        y         x 
"numeric" "numeric" 
> fit$call
lm(formula = y ~ x, data = example.data)
> fit$fitted.values
       1        2        3        4        5        6        7        8        9       10       11       12 
276.6398 361.9952 194.7544 424.0627 187.2775 450.9366 340.9608 252.5690 169.6328 235.5997 249.6371 260.5254 
      13       14       15       16       17       18       19       20       21       22       23       24 
442.7974 329.5588 362.1987 194.3576 314.4917 372.2375 295.2640 372.6039 161.6362 287.2957 177.5368 196.4041 
      25       26       27       28       29       30       31       32       33       34       35       36 
238.5793 241.1652 171.4256 330.8009 312.4279 222.0853 401.3341 256.1547 221.6977 180.3032 404.0569 272.8908 
      37       38       39       40       41       42       43       44       45       46       47       48 
436.7900 263.7266 197.0529 187.0720 367.0841 226.3684 322.8631 377.1302 321.2321 236.7335 452.7550 366.0430 
      49       50       51       52       53       54       55       56       57       58       59       60 
166.4530 368.7963 190.4956 371.2313 399.3411 300.1648 310.6770 186.0302 187.5193 316.5804 205.4513 189.8618 
      61       62       63       64       65       66       67       68       69       70       71       72 
184.5139 221.5554 242.5921 356.8303 339.1827 406.4646 294.0461 423.3741 346.7909 224.7601 416.8350 191.3410 
      73       74       75       76       77       78       79       80       81       82       83       84 
172.1440 387.5702 219.0188 291.3166 191.7904 408.9156 204.5976 205.4947 333.1002 254.8813 308.9968 167.0817 
      85       86       87       88       89       90       91       92       93       94       95       96 
396.5855 383.2626 244.1364 270.6603 389.6180 320.2470 296.4372 216.4545 336.6318 340.0686 152.0882 269.8200 
      97       98       99      100 
344.4949 425.9298 219.8265 201.9741 
> fit$assign
[1] 0 1
> fit$xlevels
named list()
> q <- c(runif(n = 100, min = 80, max = 100))
> w <-  200 - 1.3 * a + rnorm(n = 100)
> plot(q, w)
> q <- c(runif(n = 100, min = 80, max = 100))
> w <-  200 - 1.3 * q + rnorm(n = 100)
> plot(q, w)
> size <- seq(1, 25, 0)
Error in seq.default(1, 25, 0) : invalid (to - from)/by in seq(.)
> size <- seq(1, 25, 1)
> runtime <- 10 ^ size
> plot(size, runtime)
> qplot(size, runtime, scale = "log_y")
> ?qplot
> qplot(size, runtime, log = "y")
> runtime <- (10 + rnorm(n = 10)) ^ size
Warning message:
In (10 + rnorm(n = 10))^size :
  longer object length is not a multiple of shorter object length
> size <- seq(1, 25, 1)
> runtime <- (10 + rnorm(n = 10)) ^ size
Warning message:
In (10 + rnorm(n = 10))^size :
  longer object length is not a multiple of shorter object length
> (10 + rnorm(n = 10))
 [1] 10.320354  8.358020 10.679863 10.752746 11.166428  9.050658 10.063584  9.334096  8.954982 10.268459
> runtime <- size ^ (10 + rnorm(n = 10))
Warning message:
In size^(10 + rnorm(n = 10)) :
  longer object length is not a multiple of shorter object length
> size ^ (10 + rnorm(n = 10))
 [1] 1.000000e+00 1.809882e+03 1.737448e+05 8.608782e+05 2.456680e+07 8.878278e+06 9.799358e+07 1.650462e+09
 [9] 1.975955e+08 4.469500e+09 1.092422e+09 4.770389e+11 1.712828e+12 1.987077e+11 2.722992e+12 5.648354e+10
[17] 4.315717e+11 6.489950e+12 1.308995e+11 3.591504e+12 2.990358e+11 3.367195e+14 9.015075e+14 4.034062e+13
[25] 6.035277e+14
Warning message:
In size^(10 + rnorm(n = 10)) :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> set.seed(25)
> size <- seq(1, 25, 1)
> runtime <- size ^ (10 + rnorm(n = 10, sd = 0.5))
Warning message:
In size^(10 + rnorm(n = 10, sd = 0.5)) :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> runtime <- size ^ (10 + rnorm(n = 10, sd = 0.01))
Warning message:
In size^(10 + rnorm(n = 10, sd = 0.01)) :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> runtime <- (10 + rnorm(n = 10, sd = 0.01)) ^ size
Warning message:
In (10 + rnorm(n = 10, sd = 0.01))^size :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> size <- seq(1, 25, 1)
> runtime <- (10 + rnorm(n = 10, sd = 0.5)) ^ size
Warning message:
In (10 + rnorm(n = 10, sd = 0.5))^size :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> size <- seq(1, 25, 1)
> runtime <- (10 + rnorm(n = 10)) ^ size
Warning message:
In (10 + rnorm(n = 10))^size :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> qplot(size, runtime)
> qplot(size, runtime, log = "y")
> set.seed(25)
> size <- rep(seq(1, 25, 1), times = 3)
> runtime <- (10 + rnorm(n = 10)) ^ size
Warning message:
In (10 + rnorm(n = 10))^size :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> set.seed(25)
> size <- rep(seq(1, 25, 1), times = 5)
> runtime <- (10 + rnorm(n = 10)) ^ size
Warning message:
In (10 + rnorm(n = 10))^size :
  longer object length is not a multiple of shorter object length
> qplot(size, runtime, log = "y")
> qplot(size, runtime, log = "y") + scale_y_continuous(breaks = c(10, 100, 1000, 10000))
Scale for 'y' is already present. Adding another scale for 'y', which will replace the existing scale.
> qplot(size, runtime) + scale_y_continuous(breaks = c(10, 100, 1000, 10000), trans = "log")
> qplot(size, runtime) + scale_y_continuous(breaks = c( 10^2, 10^4, 10^8, 10^16), trans = "log")
> qplot(size, runtime) + scale_y_continuous(breaks = c( 10^2, 10^4, 10^8, 10^16, 10^32), trans = "log")
> qplot(size, runtime) + scale_y_continuous(breaks = c( 10^2, 10^4, 10^8, 10^16), trans = "log")
> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
     Min       1Q   Median       3Q      Max 
-10.4621  -3.7340  -0.8731   3.2622  13.4513 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) 149.1733     1.0610   140.6   <2e-16 ***
x             3.0632     0.0201   152.4   <2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 5.532 on 98 degrees of freedom
Multiple R-squared:  0.9958,	Adjusted R-squared:  0.9958 
F-statistic: 2.322e+04 on 1 and 98 DF,  p-value: < 2.2e-16

> x <- rnorm(n = 100)
> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- runif(n = 100, min = 0, max = 100)
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
   45.03308      0.03368  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-46.589 -26.828   1.961  22.358  53.635 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) 45.03308    5.76119   7.817 6.23e-12 ***
x            0.03368    0.10916   0.309    0.758    
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 30.04 on 98 degrees of freedom
Multiple R-squared:  0.0009707,	Adjusted R-squared:  -0.009223 
F-statistic: 0.09522 on 1 and 98 DF,  p-value: 0.7583

> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- rnorm(n = 100, min = 0, max = 100)
Error in rnorm(n = 100, min = 0, max = 100) : 
  unused arguments (min = 0, max = 100)
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
Error in exists(name, envir = env, mode = mode) : 
  argument "env" is missing, with no default
> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- rnorm(n = 100)
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
  -0.221108     0.002204  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-1.7437 -0.6223 -0.1455  0.5437  2.2419 

Coefficients:
             Estimate Std. Error t value Pr(>|t|)
(Intercept) -0.221108   0.176835  -1.250    0.214
x            0.002204   0.003351   0.658    0.512

Residual standard error: 0.922 on 98 degrees of freedom
Multiple R-squared:  0.004397,	Adjusted R-squared:  -0.005762 
F-statistic: 0.4328 on 1 and 98 DF,  p-value: 0.5121

> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 20)
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
      1.675        0.976  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-54.603 -16.036  -0.245  15.404  48.165 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)  1.67464    4.45533   0.376    0.708    
x            0.97603    0.07141  13.668   <2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 21.3 on 98 degrees of freedom
Multiple R-squared:  0.6559,	Adjusted R-squared:  0.6524 
F-statistic: 186.8 on 1 and 98 DF,  p-value: < 2.2e-16

> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 40)
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -8.844        1.088  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-69.747 -24.894  -5.821  21.748  89.675 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -8.844      7.073  -1.250    0.214    
x              1.088      0.134   8.119 1.41e-12 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 36.88 on 98 degrees of freedom
Multiple R-squared:  0.4022,	Adjusted R-squared:  0.3961 
F-statistic: 65.92 on 1 and 98 DF,  p-value: 1.411e-12

> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 40)
> example.data[101, ] <- c(101, 0)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -6.606        1.017  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-96.124 -26.823  -5.133  23.554  88.321 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)  -6.6061     7.2383  -0.913    0.364    
x             1.0171     0.1354   7.513  2.6e-11 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 38.01 on 99 degrees of freedom
Multiple R-squared:  0.3631,	Adjusted R-squared:  0.3567 
F-statistic: 56.45 on 1 and 99 DF,  p-value: 2.604e-11

> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 40)
> example.data[101, ] <- c(101, 1000)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -28.75         1.72  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
   Min     1Q Median     3Q    Max 
-93.49 -36.90 -12.47  19.35 855.02 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -28.75      18.18  -1.582    0.117    
x               1.72       0.34   5.060 1.94e-06 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 95.45 on 99 degrees of freedom
Multiple R-squared:  0.2055,	Adjusted R-squared:  0.1974 
F-statistic:  25.6 on 1 and 99 DF,  p-value: 1.937e-06

> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 20)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -4.422        1.044  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
   Min     1Q Median     3Q    Max 
-34.87 -12.45  -2.91  10.87  44.84 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) -4.42216    3.53671   -1.25    0.214    
x            1.04409    0.06701   15.58   <2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 18.44 on 98 degrees of freedom
Multiple R-squared:  0.7124,	Adjusted R-squared:  0.7095 
F-statistic: 242.8 on 1 and 98 DF,  p-value: < 2.2e-16

> 
> 
> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 40)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -8.844        1.088  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-69.747 -24.894  -5.821  21.748  89.675 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -8.844      7.073  -1.250    0.214    
x              1.088      0.134   8.119 1.41e-12 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 36.88 on 98 degrees of freedom
Multiple R-squared:  0.4022,	Adjusted R-squared:  0.3961 
F-statistic: 65.92 on 1 and 98 DF,  p-value: 1.411e-12

> 
> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 40)
> example.data[101, ] <- c(101, 1000)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -28.75         1.72  

> summary(fit)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
   Min     1Q Median     3Q    Max 
-93.49 -36.90 -12.47  19.35 855.02 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept)   -28.75      18.18  -1.582    0.117    
x               1.72       0.34   5.060 1.94e-06 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 95.45 on 99 degrees of freedom
Multiple R-squared:  0.2055,	Adjusted R-squared:  0.1974 
F-statistic:  25.6 on 1 and 99 DF,  p-value: 1.937e-06

> set.seed(25)
> example.data <- data.frame(x = runif(n = 100, min = 0, max = 100))
> example.data$y <- example.data$x + rnorm(n = 100, sd = 10)
> 
> qplot(example.data$x, example.data$y, xlab = "X", ylab = "Y")
> 
> fit <- lm(formula = y ~ x, data = example.data)
> fit

Call:
lm(formula = y ~ x, data = example.data)

Coefficients:
(Intercept)            x  
     -2.211        1.022  

> summary(fit.C)

Call:
lm(formula = y ~ x, data = example.data)

Residuals:
    Min      1Q  Median      3Q     Max 
-17.437  -6.223  -1.455   5.437  22.419 

Coefficients:
            Estimate Std. Error t value Pr(>|t|)    
(Intercept) -2.21108    1.76835   -1.25    0.214    
x            1.02204    0.03351   30.50   <2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

Residual standard error: 9.22 on 98 degrees of freedom
Multiple R-squared:  0.9047,	Adjusted R-squared:  0.9037 
F-statistic: 930.5 on 1 and 98 DF,  p-value: < 2.2e-16
```

4. egy dcast transzformáció
5. egy melt transzformáció
6. egy táblázat leírása, ehhez kell vizualizációs javaslatokat tenni (mi numerikus, mi kategorikus)
7. 