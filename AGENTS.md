# Reproducing Figure 6

Use base R and curl. From the project root, follow [Run it](README.md#run-it). The only network step is downloading the public CSV archive. An existing local copy also works.

```sh
Rscript --vanilla figure6.R sisalv2_csv.zip
```

The checks at the end of [figure6.R](figure6.R) should pass with exit status 0. Compare all three summary lines with the README. To inspect all 3,493 candidate positions, add a new CSV filename as the second argument. A blank paired value means the method was absent. The program refuses to overwrite the output file.

## Invariants

- Pin the input to the Reading v2 release. The SHA-256 of `sisalv2_csv.zip` is `ee0d15deab4a165b05b5fe3f024781cb70a5c39355ea42eef7765e58a80d7f24`. Check with `shasum -a 256 sisalv2_csv.zip` or `sha256sum sisalv2_csv.zip`. If it differs, inspect the new release before comparing numbers.
- Group samples by entity and retain entities with a non-missing original interpolated age and positive dating mean. Average each side over its non-missing values first. Keep all seven positive sides before the seven negative sides. Entity IDs are row names in R, so the paper's columns 2 and 9 become 1 and 8.
- Preserve the dating reference on both sides of a comparison. Restrict both calculations to the same methods for the within-record counts. Treat missing values as missing.
- Keep input archives and generated tables local. Remove the generated files to reset. A clean reproduction needs no account or credentials.

## Check the print

Optional. Python 3 with its standard library reads the original ESSD PDF and the positions exported by R. Use new output paths if you already have these files.

```sh
curl -fL https://essd.copernicus.org/articles/12/2579/2020/essd-12-2579-2020.pdf -o paper.pdf
Rscript --vanilla figure6.R sisalv2_csv.zip points.csv
python3 verify_print.py paper.pdf points.csv
```

[verify_print.py](verify_print.py) pins the PDF hash, reads the embedded 2067 × 1443 pixel image and checks the five tick marks on each log axis. It excludes the legend and the panel edges, then tests centers more than 25 pixels from all rival predictions. A hit requires a majority of pixels in an 11 × 11 patch to have a maximum minus minimum RGB channel value over the threshold. Gray gridlines alone cannot qualify.

At thresholds 10, 25 and 50 on the 8-bit scale, expect 65, 62 and 49 hits among 67 isolated range predictions, versus 1, 1 and 0 among 158 isolated pair predictions. The README uses the middle threshold. An unexpected hash or a different layout needs a fresh calibration. Do not bypass the hash check or fit the axes to the predicted points.
