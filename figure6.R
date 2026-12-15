# SISALv2, Comas-Bru et al. (2020), Fig. 6. https://doi.org/10.5194/essd-12-2579-2020
# Reconstruct the column ranges and the method pairs from the same public tables.
# Rscript --vanilla figure6.R [sisalv2_csv.zip] [optional-new-points.csv]
args <- commandArgs(trailingOnly=TRUE)
zip <- if (length(args)) args[1] else "sisalv2_csv.zip"
if (!file.exists(zip)) stop("Download sisalv2_csv.zip first. See README.md.")
read_table <- function(table, fields) {
  read <- function(...) read.csv(unz(zip, paste0(table, ".csv")), check.names=FALSE,
                                 na.strings=c("", "NA", "NULL"), ...)
  header <- names(read(nrows=1))
  stopifnot(!anyDuplicated(header), all(fields %in% header))
  read(colClasses=ifelse(header %in% fields, "numeric", "NULL"))[,fields]
}
methods <- c("lin_interp", "lin_reg", "Bchron", "Bacon", "OxCal", "copRa", "StalAge")
ages <- paste0(methods, "_age")
sides <- c(paste0(ages, "_uncert_pos"), paste0(ages, "_uncert_neg"))
samples <- read_table("sample", c("sample_id", "entity_id"))
original <- read_table("original_chronology", c("sample_id", "interp_age"))
dates <- read_table("dating", c("entity_id", "corr_age_uncert_pos", "corr_age_uncert_neg"))
models <- read_table("sisal_chronology", c("sample_id", sides, ages))

# Reproduce the original-chronology filter and SQL means. Keep the dating
# reference unchanged, including dates without a model-specific usage flag.
stopifnot(!anyDuplicated(samples$sample_id), !anyDuplicated(models$sample_id))
entity <- function(id) {
  e <- samples$entity_id[match(id, samples$sample_id)]
  stopifnot(!anyNA(e))
  e
}
eligible <- unique(entity(original$sample_id[is.finite(original$interp_age)]))
avg <- function(v, id) tapply(v, id, mean, na.rm=TRUE)
x <- rowMeans(sapply(dates[,-1], avg, dates$entity_id), na.rm=TRUE)
group <- entity(models$sample_id)
widths <- sapply(models[,sides], avg, group)
has_age <- sapply(models[,ages], function(v) tapply(is.finite(v), group, any))
keep <- intersect(rownames(widths), intersect(as.character(eligible), names(x)[is.finite(x) & x>0]))
x <- x[keep]
widths <- widths[keep,]
has_age <- has_age[keep,]

# The paper's figure script has an ID in column 1. Here the IDs are row names,
# so the first range is 1:8 and the first pair is c(1,8).
window <- sapply(1:7, function(j) rowMeans(widths[,j:(j+7)], na.rm=TRUE))
paired <- sapply(1:7, function(j) rowMeans(widths[,c(j,j+7)], na.rm=TRUE))
dimnames(window) <- dimnames(paired) <- list(keep, methods)
own <- is.finite(paired) & paired>0
stopifnot(all(is.finite(widths[,1:7]) == is.finite(widths[,8:14])),
          all(is.finite(window) & window>0), all(own == has_age))
paired[!own] <- NA_real_
crossed <- own & (window-x)*(paired-x)<0
slope <- function(y) {
  d <- rep(x, length.out=length(y))
  unname(coef(lm(log10(as.vector(y)) ~ log10(d)))[2])
}
cat("BT-1 (entity 1), years. Dating reference", round(x[["1"]], 2), "\n")
print(round(rbind(window=window["1",], paired=paired["1",]), 2), na.print="-")
cat("\nMethod counts and log-log slopes\n")
print(data.frame(labels=nrow(window), available=colSums(own), crossed=colSums(crossed),
                 window=round(apply(window,2,slope),4), paired=round(apply(paired,2,slope),4)))
cat("\nLabels", length(window), "without own model", sum(!own),
    "with own model", sum(own), "crossed", sum(crossed), "\n")

# Additional within-record check. Hold the set of available methods fixed.
matched <- window
matched[!own] <- NA
multi <- rowSums(own)>=2
straddle <- function(y) sum(multi & rowSums(y<x,na.rm=TRUE)>0 & rowSums(y>x,na.rm=TRUE)>0)
over_two <- function(y) sum(apply(y[multi,], 1, function(v) max(v,na.rm=TRUE)>2*min(v,na.rm=TRUE)))
cat("Pooled slopes (all labels, matched labels, paired)", round(c(slope(window), slope(matched), slope(paired)), 4), "\n")
cat("Records with multiple methods", sum(multi), "straddling", straddle(matched), "->", straddle(paired),
    "over twofold", over_two(matched), "->", over_two(paired), "\n")

# Regression checks for the archived release. Fail loudly on a different input.
stopifnot(nrow(window)==499, sum(own)==2132, sum(!own)==1361, sum(crossed)==288,
          !own["1","OxCal"], round(window["1","OxCal"],2)==380.15,
          sum(multi)==481, straddle(matched)==31, straddle(paired)==205,
          over_two(matched)==0, over_two(paired)==241,
          all(round(c(slope(window),slope(matched),slope(paired)),4)==c(0.7368,0.7393,0.7554)))
if (length(args)>1) {
  if (file.exists(args[2])) stop("Choose a new path for the point table.")
  points <- data.frame(entity=rep(keep,7), method=rep(methods,each=length(keep)),
                       dating=rep(unname(x),7), window=as.vector(window), paired=as.vector(paired))
  write.csv(points, args[2], row.names=FALSE, na="")
}
