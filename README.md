# SISALv2 Figure 6

The [R script for Figure 6](https://github.com/vedereka/sisal/blob/8fd512dac6915123b4eb7e3836d12776556837fe/sisalv2_paper/sisalv2_uncert_dating_age.R#L103-L115) compares seven ways of dating cave deposits. It averages columns `2:9` where the first method's two uncertainty columns are `c(2, 9)`. The same thing happens six more times.

On the [SISALv2 data](https://doi.org/10.17864/1947.256), **1,361 of 3,493 plotted values** get a method label even though that method has no age estimate for that record.

Take BT-1, record 1. Both OxCal columns are empty. How does OxCal get **380.15 years** of uncertainty? Its range, `6:13`, takes five numbers from other methods.

```r
# Columns 6 through 13, averaged over samples first. Values in years.
# OxCal+  copRa+  StalAge+  Interpolation-  Regression-  Bchron-  Bacon-  OxCal-
mean(c(NA, 307.427, 230.851, 308.379, NA, 756.214, 297.855, NA), na.rm = TRUE)
# 380.1452
```

## Run it

Run these commands in the checkout with base R and curl. The CSV archive is about 24 MB.

```sh
curl -fL https://researchdata.reading.ac.uk/256/31/sisalv2_csv.zip -o sisalv2_csv.zip
Rscript --vanilla figure6.R
```

```text
Labels 3493 without own model 1361 with own model 2132 crossed 288
Pooled slopes (all labels, matched labels, paired) 0.7368 0.7393 0.7554
Records with multiple methods 481 straddling 31 -> 205 over twofold 0 -> 241
```

[The script](figure6.R) checks these results and prints the counts and slopes for each method. It uses only base R.

## What changes

The plot compares each model's mean uncertainty with the mean dating uncertainty for that record. Of the 2,132 values with a model behind them, **288 switch sides of the equality line** when each method gets its own pair of columns.

As a follow-up, keep exactly the available methods on the 481 records with at least two. How often do the methods disagree?

| Within one record | Column ranges | Own pairs |
|---|---:|---:|
| Some methods above the dating mean and others below | 31 | 205 |
| Largest mean uncertainty more than twice the smallest | 0 | 241 |

The ranges pull the methods together. With symmetric intervals and *k* available methods, each range counts its own method twice and every other method once. That divides the difference between two methods by *k* + 1. The counts above use the actual, sometimes asymmetric intervals.

**The overall trend survives.** Fitting log model uncertainty against log dating uncertainty gives a pooled slope below one either way. The fitted slopes for individual methods span 0.728–0.745 with ranges and 0.677–0.987 with pairs. A narrower interval alone cannot establish which age is more accurate.

This check changes only the column selection. It keeps the original filter, all dating rows contributing to the script's mean, and the interval widths as reported. The methods can use different samples, dates and probability levels. The calculation does not establish a common coverage level or a change to a climate reconstruction.

## Does the printed figure match?

[Check the PDF](AGENTS.md#check-the-print) with Python 3. Calibrate the two axes from their ticks, then look only at predicted positions more than 25 pixels from **every** position predicted by the other calculation.

- Column ranges hit colored marks at 62 of 67 such positions.
- Method pairs hit colored marks at 1 of 158.

This favors the range calculation in the published image. Overlapping markers make these counts dependent. They cannot identify an exact script revision.

## Sources

- Comas-Bru et al. (2020), [SISALv2, Figure 6 and section 6](https://essd.copernicus.org/articles/12/2579/2020/), *Earth System Science Data* 12, 2579–2606.
- Comas-Bru et al., [SISALv2 database](https://researchdata.reading.ac.uk/256/), University of Reading, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). This repository recalculates summaries from the original tables. Download the data from Reading.
- Laia Comas-Bru, [original column order and joins](https://github.com/vedereka/sisal/blob/8fd512dac6915123b4eb7e3836d12776556837fe/sisalv2_paper/sisalv2_uncert_dating_age.R#L31-L71). This is an independent reproduction.
