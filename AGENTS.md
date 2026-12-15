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
