**Kísérlettervezési alapok és mérési eredmények kiértékelése**

Készítette: Salánki Ágnes

#### How to read?
This short note summarizes the basics of a typical data analysis workflow, a very high-level overview of the R language and some comments about linear regression.

The note may contain definitions, concepts (mostly related previous probabilistic theory studies) you are not familiar with, however, their solid knowledge is a requirement for pass. Thus, you can find links to wikipedia articles or other sources in the text, by these at least a superficial check is highly recommended.

The primary language of this laboratory is R. Since there are enough analysis exercises for the available time, a basic understanding of R syntax is required. Millions of good R getting started tutorials are available, an excellent one is the [Introducation to R](https://www.datacamp.com/courses/free-introduction-to-r) by Datacamp. It contains six chapters (~4 hours), 1-2-3 and 5 will cover the material of the test. It is an interactive framework for learning R, thus, no prior installation of R is required.

Have fun! :)

---

## Data Analysis Basics
The goal of data analysis projects is extracting data-based information about an observed system or phenomenon. In ideal case, at the end of the project we have deeper insight how our system works (what is happening?) and have some hypotheses about the cause-effect relationships (why is it happening in this way?).

In our case, the observed system is the implemented workflow, our goal is to analyze its performance, find the possible bottlenecks and document suggestions for code improvement (regarding both the data structures and the algorithms).

The analysis usually consists of two steps: exploratory and confirmatory phases.

####Exploratory data analysis (EDA)
This phase collects the activities related to the exploration of the system. It answers the most basic questions related to the [_marginal_ and _joint_ distributions](https://en.wikipedia.org/wiki/Marginal_distribution) of variables, e.g., the marginal distribution of each individual variable and the basic relationships between them. Since one- and two-dimensional visualization techniques are excellent tools for extracting this information, the exploratory phase means plotting of and inspection into many plots in practice.

Most frequently used one- and two-dimensional visualization techniques are:

* [Histograms](https://en.wikipedia.org/wiki/Histogram) and [boxplots](https://en.wikipedia.org/wiki/Box_plot) for one-dimensional [numerical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Barcharts](https://en.wikipedia.org/wiki/Bar_chart) for one-dimensional [categorical](http://www-ist.massey.ac.nz/dstirlin/CAST/CAST/Hstructures/structures_c2.html) variables;
* [Scatterplots](https://en.wikipedia.org/wiki/Scatter_plot) for visualization of two numerical variables;
* [Mosaic plots](https://en.wikipedia.org/wiki/Mosaic_plot) for visualization of two categorical variables;
* Colored/grouped one-dimensional plots (either histograms and boxplots) for visualization of the relationship between a categorical and numerical variables.

In our case the variables to be analyzed are e.g. the task ID (defining whether it is a character or a word vectorization), the length of the text in characters and the processing time. (As you can see, this data is an artificial data set.)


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
## 2D distributions
qplot(data = benchmarking.results, x = intput.length, y = processing.time)

#### 1 categorical, 1 numerical
qplot(data = benchmarking.results, x = task.id,
      y = processing.time, geom = "boxplot")

```

![](eda/2D_scatter.png)

![](eda/2d_categorical.png)

####Confirmatory data analysis (CDA)

At the end of the EDA phase, we already have some ideas, so called hypotheses. E.g., the distribution family of the processing time is a two-modal Gaussian. However, to prove (or publish) these, the ad-hoc ideas are not enough, we need a _statistical representative_ result. This is the main task of the CDA.

Primary tools of this phase are the statistical tests (z-test, chi-square test, etc.). The basic concepts of statistical testing are not covered on this laboratory.

---
### Outline of the laboratory
The tasks to be finished are the following:

1. Data collection -- for each run, the most relevant features of the input data (#characters, length of the text, etc.) and the processing time (time spent in the workflow item) should be stored, preferably in .csv file, in a [tidy](https://ramnathv.github.io/pycon2014-r/explore/tidy.html) format.
2. Data exploration -- determination of main individual variable characteristics, looking for performance bottlenecks
3. Relationship exploration -- determination of theoretical relationships between the input size and the processing time, based on the implementation
4. Relationship check -- via relationship analysis,  validate theoretical estimations
5. Fit a linear model between two variables
6. [] Fit an exponential model
7. Document your results in the Rmd template.

---

## The R language

The R language is a popular framework, tailored to statistical analysis and visualization. With its more than 7000 packages, everything can be found from the basic data manipulation until complex machine learning functions.

### Basic Data Types
Similarly to MATLAB, R can handle efficiently vectors, lists and matrices. Its biggest advantage is its _data frame concept_, which allows collection of values with identical data types into a separate column and thus, to make it easier for developers to think in tables.

Data frames are tables, where each column represents a vector of values with the same type. Moreover, they can be referred by name  using the `$` operator and not only with indexes as we get used to it in other languages. Several packages are able to handle the columns of data frames as separate objects, which can cause a much readable and maintainable code.

E.g., the `ggplot2` code snippets above used the same concept: the first parameter of the `qplot` function is the name of the data frame and later only the column names are required:
`qplot(data = benchmarking.results, x = intput.length, y = processing.time)` or
`qplot(x = benchmarking.results$intput.length, y = benchmarking.results$processing.time)` and not
`qplot(data = benchmarking.results, x = benchmarking.results$intput.length, y = benchmarking.results$processing.time)`

### Advanced plotting: the `ggplot2` package and the Grammar of graphics
R has several built-in visualization functions (see `?hist()`, `?boxplot()`, `?plot()` and `?mosaicplot()` for help) and they are excellent tools for exploration of the data set. However, there are packages for much sophisticated, publishable charts. Packages lattice and ggplot2 create static charts with many customizing functions for colors, sizes, etc. The short paragraphs below summarize the main concepts of the later one.

The main concept of the ggplot2 charts is the layered visualization. That means that different layers are connected with a `+` sign, defining the underlying data, the exact binding to it (so called geom layers) and the parameters responsible for the appearance, such background color, fonts, etc.

Example: we would like to plot the relationship between the input size and the processing time of the item, separating the different tasks.

First, we declare which data we would like to use. 
```{r}
base <- ggplot(benchmarking.results)
base
> Error: No layers in plot
```

At this point, we cannot plot anything, since no layers are defined. To create a simple scatterplot, we add a point layer with the geom_point() function. Rule of thumb: everything inside the aes() function is data binding, everything else is a global setting.

_Note: several layers -- e.g. points, lines, boxplot, histogram, area, density, linerange -- are available, for the full list, visit the [ggplot2 documentation](http://docs.ggplot2.org/current/)_.

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base
```
![](eda/geom_point.png)

If we would like to extend our plot with another geom layer, we just concatenate them with a + sign, e.g.:

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time))
base
```
![](eda/geom_line.png)

Inside the aes() function we can set up the color, size, etc. of the points and lines if it depends on the data itself, outside the function we declare global settings.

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

With the facet_grid functions, we can separate the plots along the values of a column, like this:

```{r}
base <- ggplot(benchmarking.results)
base <- base + geom_point(aes(x = intput.length, y = processing.time))
base <- base +  geom_line(aes(x = intput.length, y = processing.time,
                              col = task.id), size = 1.2) +
  facet_grid(. ~ task.id)
base
```
![](eda/facet.png)

We use the scale_ functions to fine-tune everything inside the aes (including axes), e.g.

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

We use the theme functions to fine-tune everything outside the aes scope, like background color, font size, etc.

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

For the full list of parameters, visit the [ggplot2 documentation](http://docs.ggplot2.org/current/)_.

---

## Linear regression
Disclaimer. what is the non-linear regression and 
### Math -- the linear algebra behind the method
### The lm function

## Documentation


A mérések egy részén a hallgatók különféle elosztott szolgáltatásintegráció megoldásokkal valósítják meg egy példarendszer üzleti logikáját. Jelen mérés során az egyes lépések késleltetését szimuláljuk és elemezzük majd, a szimuláció bemenetének előállításához és az adott mérés konkrét kiértékeléshez használt módszereket adja meg röviden az alábbi útmutató.

### Az adatelemzés jellemző lépései

Szokásosan az adatelemzést két, egymással iteratívan újrafuttatott fázisra osztjuk: ezek a nagyrészt a vizuális eszközöket alkalmazó felderítő elemzés (EDA – Exploratory Data Analysis) és a hipotézisteszteket használó megerősítő elemzés (CDA – Confirmatory Data Analysis).

Az EDA célja, hogy az elemezni kívánt adatról és így az általa leírt rendszerről egy általános képet kapjunk, olyan kérdések megválaszolására használjuk, mint *Hány rekordunk van? Azokat milyen attribútumok jellemzik? Hogyan alakul az egyes változók eloszlása? Milyen kapcsolatok sejthetőek az változópárokra vetített adathalmazban?* stb. A felderítő fázis végén megfogalmazzuk az adatra vonatkoztatott sejtéseinket, amelyeket a CDA fázisban ellenőrzünk majd le.

A CDA az előző fázisban megfogalmazott állítások ellenőrzésére szolgál, ezek az ellenőrző lépések a statisztikai elemzés során hipotézistesztek formájában jelennek meg. A statisztikai tesztek természetesen csak a rögzített adatot és nem az elméleti modellt látják, így nem tudják teljes biztonsággal megítélni egy-egy állítás abszolút igazságát, de sokszor megelégszünk egy “elég biztos” állítással is.

Általában a fázisok egymástól nem különíthetőek el élesen, ha egy biztosan és gyorsan ellenőrizhető sejtést fogalmazunk meg, akkor azt általában le is ellenőrizzük, majd az igazolt vagy cáfolt információval bővítve a modellünket térünk vissza a felderítő fázishoz.

### A felderítő elemzés eszközei

A felderítő elemzés kihívását a megfelelő vizualizációs lépésekkiválasztása adja. Ökölszabályként általában az fogalmazható meg, hogy a kisebb dimenziós plotoktól haladunk a sokdimenziósokig:

* a diszkrét egyváltozós eloszlásokat oszlopdiagramon,
* a numerikus egyváltozós eloszlásokat hisztogramon és boxploton,
* a diszkrét változópárok együttes eloszlását mozaikdiagramon,
* a numerikus változópárok együttes eloszlását pedig pont-pont diagramon ábrázoljuk.

Jelen mérés elvégzésekor legfeljebb kétdimenziós adatok vizuális elemzésére lesz szükség, így itt a sokdimenziós vizualizációs technikákat (párhuzamos koordináták, biplot) nem tárgyaljuk. A felsorolt vizualizációs technikák felfrissíthetőek Kocsis Imre Felügyeleti adatok vizuális elemzése című mérési útmutatójából, külön figyelmet fordítva a pont-pont diagramokra és a hisztogramokra, jelen mérés során ennek a két típusnak a készség szintű ismerete elvárt.

#### A hipotézistesztelés alapjai

A hipotézistesztelés folyamata az alábbi módon képzelhető el:

1. megfigyeljük egy adott változó egy jellegzetes tulajdonságát (pl. hogy olyan normális eloszlást követ, amelynek várható értéke 42-nél nagyobb);
1. kiszámítjuk annak a valószínűségét, hogy a sejtésünk hibás (pl. hogy a változónk eloszlása olyan normális eloszlást követ, amelynek várható értéke 42-nél kisebb), majd ha ez a valószínűség megfelelően kicsi, indirekt módon bebizonyítottnak tekintjük eredeti állításunkat. Ennek
lépései a következők:
  1. megfogalmazzuk a sejtésünk ellenkezőjét: pl. a változónk eloszlása normális eloszlást követ, amelynek várható értéke 42-nél kisebb, ez a nullhipotézis.
  1. megfogalmazzuk a sejtésünket, mint alternatív hipotézis.
  1. számolunk egy ún. teszt statisztikát – ez egyetlen olyan numerikus érték, amely eloszlásunkat úgy jellemzi, hogy a nullhipotézis igazsága mellett általában csak egy szűken megadott intervallum értékeit vehet föl.
  1. ha a teszt statisztika értéke az adott intervallumon kívül esik, akkor a nullhipotézist elvetjük. Fontos, hogy a nullhipotézist elfogadni "nem szokás", hiszen egy jó teszt statisztika előállhat véletlenszerűen is. Ez analóg az "Ezer példa nem bizonyít, de egy ellenpélda már cáfol" elvével. 

A hipotézistesztelés menete tehát hasonló az indirekt bizonyításokhoz (feltesszük a konklúzió ellentétét, majd arra a következtetésre jutunk, hogy a premisszában megfogalmazott, tényszerű állítást is cáfolnunk kell), azzal a különbséggel, hogy itt csak valószínűségi alapon tudunk bármilyen kijelentést is tenni.

Például: tudjuk, hogy a populáció intelligencia hányadosa normális eloszlást követ, aminek várható értéke 100, szórása pedig 15. Ekkor Kaszparov 190-es IQ-ja az átlagtól nagyon eltérőnek tűnik, hiszen annak az esélye, hogy egy normál eloszlás által generált pont annak várható értékétől 6 szórásnyi távolságra essen, kb. 1 az 1 milliárdhoz.

Ebben az esetben a statisztikai eljárásunk nagyjából így néz ki:

* *Nullhipotézis*: Kaszparov teljesen átlagos
* *Alternatív hipotézis:* Kaszparov nem annyira átlagos
* *Teszt statisztika:* 6 (hány szórásnyira vagyunk a várható értéktől)

*p-érték:*

*p-érték*: annak a valószínűsége, hogy az adott teszt statisztika előáll, ha a nullhipotézis igaz. Valójában annak a valószínűségét adja meg, hogy tévedünk, ha elvetjük a tesztünk végén a nullhipotézist (elsőfajú hiba valószínűsége). Jelen esetben tehát

bizonyossággal állíthatjuk, hogy Kaszparov IQ-ja különleges a teljes populációt tekintve.

A mérés során a teszt statisztika kiszámítási módja adott lesz, tehát a
beugrón csak az alapfogalmak megértését kérjük majd számon.

Néhány parancs, ami a mérésen hasznos lehet

```R
########################### Normális eloszlás ##################################
## Szimuláció
x <- rnorm(n = 1000000, mean = 100, sd = 15)
## Mekkora a valószínűsége, hogy egy normális eloszlás által generált érték
## nem éri el a 190-et?
pnorm(q = 190, mean = 100, sd = 15)
## Hol van az adatok felső egy milliomod részének a vágópontja?
qnorm(0.999999, mean = 100, sd = 15)

## Rajzoláshoz
require(ggplot2)
x <- data.frame(x = rnorm(n = 100000, mean = 100, sd = 15))
base <- ggplot(x)
base + geom_density(aes(x = x)) +
  theme_bw() + xlim(c(0, 200)) +
  geom_point(aes( x = 190, y = 0), col = "red", size = 5)
```

Típusuk szerint megkülönböztetünk paraméteres és nemparaméteres próbákat:

* a paraméteres próbák esetén egy konkrét eloszlás adott paraméterét próbáljuk megbecsülni, pl. az adott mintát generáló normális eloszlás várható értéke 42.
* a nemparaméteres próbák esetén két eloszlásról úgy nyilatkozunk, hogy valójában a konkrét elméleti eloszlásukról nincs fogalmunk. Pl. összehasonlítunk két mintát és megállapítjuk, hogy azok azonos eloszlásból lettek-e generálva (anélkül, hogy a konkrét eloszlásokat megneveznénk).

A mérés során egymintás u-próbát végzünk majd, illetve khi-négyzet próbával és qqplotos módszerrel vetjük össze két adatsor eloszlását. Az említett módszerek közül egyik ismerete sem elvárt a mérést megelőzően.

### A mérés menete

A mérés két részfeladatot tartalmaz majd.

Egyrészt, az egyes lépésekben eltöltött időt véletlenszerűen generáljuk és ezeket az időket eltároljuk, majd hipotézisteszttel leellenőrizzük, hogy a mintában az elméleti paraméterek megfelelően jelennek-e meg a végeredményben.

Másrészt, egy kívülről kapott generált adatsorról fogjuk megsejteni és leellenőrizni, hogy az milyen eloszlás szerint lett generálva.

A **mérés előtt** érdemes átismételni a következő valószínűségszámítási alapfogalmakat.

Ezek:
* várható érték, átlag, empirikus szórás és szórásnégyzet, kvantilis;
* minta, populáció;
* valószínűségi változó, annak eloszlásfüggvénye és sűrűségfüggvénye;
* a klasszikus folytonos eloszlások (egyenletes, exponenciális, normális, Poisson) sűrűség- és eloszlásfüggvényeinek formája.

A **mérés előtt** érdemes felkészíteni a folyamatot a következőkre: 
* az egyes tevékenységek idejét egy külső Generate osztály next() függvényétől kérdezzük le, aminek a belsejében kezdetben a klasszikus Java random szám generátor kerüljön;
* tudjuk a tokenhez tartozó egyes időket eltárolni valahol permanensen (érdemes csv vagy valami szeparált txt állományban gondolkodni a későbbi feldolgozás céljából);
* a teljes tevékenységet tudni automatikusan lefuttatni tetszőlegesen sokszor (valószínűleg ezres nagyságrendben mozog majd a kísérletek száma)

### Ellenőrző kérdések

* A definíció szerint az M ásványvíz töltő űrtartalma 1.5 liter. Megmértünk 20 palackot és azt találtuk, hogy az átlagos űrtartalom 1.495 liter, ebből arra következtetünk, hogy a 1.5 liter állítása csalás. A biztonság kedvéért lefuttatunk egy tesztet, hogy megállapítsuk, az 1.495 valóban furcsa-e. Hogyan fogalmazzuk meg tesztünkhöz a nullhipotézist és az alternatív hipotézist?
* Mit látunk, ha két, különböző szórású, de azonos várható értékű normális eloszlásból generált 10000 pont mind a 100 percentilisét ábrázoljuk egymáshoz képest?
* Mik a paraméteres és nemparaméteres próbák? Mondjunk mindkettőre példát!
* Hogyan néz ki egy 12 várható értékű, de 3 szórású normális eloszlás eloszlás- és sűrűségfüggvénye? Hogyan néznek ki egy ugyanilyen paraméterezésű egyenletes eloszlás nevezetes függvényei?