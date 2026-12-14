# barvis

**Bar-Based Visualizations of Treatment Ranking Probabilities in Network Meta-Analysis**

`barvis` is an R package for visualizing treatment ranking probabilities in network meta-analysis (NMA). It provides two bar-based visualizations, ridgeline and violin plots, alongside conventional rankograms and stacked bar charts. All four functions take the same ranking probability data as input and return `ggplot` objects that can be further customized. The two bar-based plots display the original discrete ranking probabilities without kernel density estimation or probability rescaling. The package visualizes probabilities supplied by the user; it does not fit NMA models.

The package is currently under development.

## Installation

Install the development version from GitHub using `remotes::install_github()`. If `remotes` is not installed, run `install.packages("remotes")` first. The plotting implementation requires `ggplot2` version 4.0.0 or later. Load `barvis` after installation:

```r
# install.packages("remotes")
remotes::install_github("wyt20031116-hue/barvis", upgrade = "never")
library(barvis)
```

While the repository is private, installation requires repository access and GitHub authentication.

## Input data

The recommended input is a numeric ranking probability matrix with treatments in rows and ranks in columns. For a network of J treatments, the matrix must have J rows and J columns. Row names identify treatments, and columns must be ordered from rank 1 (best) to rank J (worst). Probabilities must lie between 0 and 1, with each row and column summing to 1 within numerical tolerance.

Each entry `P[i, r]` is the probability that treatment `i` occupies rank `r`. Treatment names must be unique. For example, the following matrix represents three treatments and three possible ranks:

```r
P <- matrix(
  c(0.6, 0.3, 0.1,
    0.3, 0.4, 0.3,
    0.1, 0.3, 0.6),
  nrow = 3,
  byrow = TRUE,
  dimnames = list(c("A", "B", "C"), c("1", "2", "3"))
)
P
```

```text
    1   2   3
A 0.6 0.3 0.1
B 0.3 0.4 0.3
C 0.1 0.3 0.6
```

For instance, treatment A has a 0.6 probability of ranking first and a 0.1 probability of ranking third. Each row describes one treatment’s full ranking distribution, and each column describes how the probability of a particular rank is distributed across treatments.

Alternatively, a long-format data frame with columns `treatment` (treatment name), `rank` (integer rank from 1 to J), and `prob` (ranking probability) is accepted. Supply exactly one observation for each treatment–rank combination, including combinations with zero probability. For example:

```r
P_long <- data.frame(
  treatment = rep(rownames(P), each = ncol(P)),
  rank = rep(seq_len(ncol(P)), times = nrow(P)),
  prob = as.vector(t(P))
)

bar_ridge(P_long)
```

## Visualization methods

### Bar-based ridgeline plot

Treatments are arranged in rows, with a separate horizontal baseline for each treatment and a common rank axis. The height of each bar above its treatment baseline equals the corresponding ranking probability. Dashed guides and spacing annotations provide a reference for reading bar heights.

```r
bar_ridge(P)
```

### Bar-based violin plot

Treatments are arranged in columns along a common vertical rank axis, with rank 1 at the top. Probability bars extend to both sides of each treatment’s vertical centerline. The distance from the centerline to either end of a bar equals the ranking probability; the full bar width is twice that probability. Dashed guides and spacing annotations provide a reference for reading bar lengths.

```r
bar_violin(P)
```

### Rankograms

Each treatment’s ranking distribution is displayed as a separate bar chart in a faceted layout. The horizontal axis represents rank and the vertical axis represents ranking probability. This layout makes individual treatment distributions easy to inspect.

```r
bar_ranko(P)
```

### Stacked bar chart

Each bar corresponds to a rank, and its colored segments represent the probabilities of the individual treatments occupying that rank. The segment heights sum to 1 within each bar. Colors identify treatments rather than ranks.

```r
bar_stacked(P)
```

## Customization

### Treatment order

By default, treatments follow the order of the input matrix rows (or their first appearance in a data frame). A custom order can be supplied to all four functions as a character vector containing every treatment name exactly once. In ridgeline plots this determines the order from top to bottom; in violin plots it determines the order from left to right. The order also controls the facet arrangement in rankograms and the treatment ordering in stacked bar charts. Treatments are not automatically sorted by SUCRA.

```r
bar_ridge(P, order = c("C", "A", "B"))
```

### Spacing

For ridgeline and violin plots, `spacing` is a finite positive numeric value specifying the distance between adjacent treatment baselines or centerlines in probability units. The default (`NULL`) determines spacing from the supplied probabilities to avoid overlapping bars. A smaller value produces a more compact arrangement but can cause adjacent distributions to overlap. A larger value separates the distributions but may make individual bars appear smaller relative to the plot. Changing spacing does not rescale the probabilities. Values in (0, 1] for ridgeline plots and (0, 2] for violin plots are generally recommended; larger finite positive values are also accepted.

```r
bar_ridge(P, spacing = 0.4)
bar_violin(P, spacing = 1.0)
```

### Colors

By default, 34 colors from the Polychrome Palette36 are used, excluding the first two colors. The default is `colors = NULL`. Custom colors can be supplied as a character vector of valid R colors, including named colors and hexadecimal color codes. Colors are assigned sequentially according to the treatment order. If fewer colors than treatments are provided, the colors are recycled and a warning is issued.

```r
my_colors <- c("#66C2A5", "#FC8D62", "#8DA0CB")

bar_ridge(P, colors = my_colors)
bar_violin(P, colors = my_colors)
```

### Treatment labels

In both ridgeline and violin plots, `label_size` controls the font size of treatment names in points (default: 15), and `label_angle` controls their rotation in degrees (default: 0, horizontal labels). For ridgeline plots these settings apply to the vertical treatment axis; for violin plots they apply to the horizontal treatment axis. Rotating labels can help accommodate longer treatment names.

```r
bar_ridge(P, label_size = 12, label_angle = 0)
bar_violin(P, label_size = 12, label_angle = 45)
```

### Spacing arrows

The logical argument `show_arrows` defaults to `TRUE` in both ridgeline and violin plots. The major arrow indicates the distance between adjacent treatment reference lines, and the minor arrows indicate the distance between adjacent probability guides when sufficient treatments are present. Set `show_arrows = FALSE` to hide the arrows, their numerical labels, and their extension lines. The probability bars, dashed probability guides, and treatment reference lines remain visible.

```r
bar_ridge(P, show_arrows = FALSE)
bar_violin(P, show_arrows = FALSE)
```

### Rankogram layout

The arguments `nrow` and `ncol` specify the number of rows and columns in the rankogram facet layout. Both default to `NULL`, allowing `ggplot2` to determine the arrangement. For a small network, `nrow = 1` places all treatment panels in one row; for larger networks, multiple rows can be used.

```r
bar_ranko(P, nrow = 1)

# Four treatments in a 2-by-2 layout
P4 <- matrix(
  c(0.50, 0.30, 0.15, 0.05,
    0.25, 0.40, 0.25, 0.10,
    0.15, 0.20, 0.40, 0.25,
    0.10, 0.10, 0.20, 0.60),
  nrow = 4,
  byrow = TRUE,
  dimnames = list(LETTERS[1:4], 1:4)
)
bar_ranko(P4, nrow = 2, ncol = 2)
```

### Function parameters

| Parameter | `bar_ridge()` | `bar_violin()` | `bar_ranko()` | `bar_stacked()` |
|---|:---:|:---:|:---:|:---:|
| `data` | Yes | Yes | Yes | Yes |
| `order` | Yes | Yes | Yes | Yes |
| `colors` | Yes | Yes | Yes | Yes |
| `spacing` | Yes | Yes | — | — |
| `label_size` | Yes | Yes | — | — |
| `label_angle` | Yes | Yes | — | — |
| `show_arrows` | Yes | Yes | — | — |
| `nrow`, `ncol` | — | — | Yes | — |

## Using barvis with gemtc

Ranking probabilities can be obtained from an `mtc.result` object returned by `gemtc::mtc.run()`. This object contains the MCMC output from a fitted Bayesian NMA model (for example, a consistency model created with `gemtc::mtc.model()`). If `model` is your prepared model object, fitting it with `result <- gemtc::mtc.run(model)` produces the required input. Alternatively, an existing fitted result can be loaded from an RDS file. Given an `mtc.result` object named `result`, extract the ranking probabilities as follows:

```r
P <- as.matrix(gemtc::rank.probability(
  result,
  preferredDirection = 1
))

bar_ridge(P)
bar_violin(P)
```

Use `preferredDirection = 1` when larger treatment effects are preferable and `preferredDirection = -1` when smaller effects are preferable, according to the effect scale and outcome definition. The resulting matrix has treatments in rows and ranks in columns, with rank 1 denoting the most favorable rank. No transposition is required. The `gemtc` package is needed for this extraction step only, not for plotting an existing ranking probability matrix.

## Using barvis with netmeta

Ranking probabilities can also be obtained from a fitted frequentist NMA object of class `netmeta`, returned by `netmeta::netmeta()`. This object contains the estimated treatment effects and information required for their uncertainty calculations. For example, if `pw` is a prepared pairwise-comparison object, `net <- netmeta::netmeta(pw, common = TRUE, random = FALSE)` fits a common-effects model. Given such a fitted object named `net`, the following code simulates treatment effects and extracts ranking probabilities for the common-effects model:

```r
set.seed(123)

thetas <- netmeta:::ranksampling(
  net,
  nsim = 50000,
  pooled = "common",
  small.values = "desirable",
  keep.samples = TRUE
)

P <- as.matrix(thetas$rank)

bar_ridge(P)
bar_violin(P)
```

Here `nsim = 50000` specifies the number of simulated treatment-effect vectors, `pooled = "common"` selects the common-effects model, and `keep.samples = TRUE` retains the simulated effects in the returned list. The `$rank` component contains ranking probabilities, not the simulated effect samples. Set `small.values = "desirable"` when smaller treatment effects are preferable or `"undesirable"` when larger effects are preferable. `set.seed()` makes the simulation reproducible under the same software and RNG settings. The ranking probability matrix has treatments in rows and ranks in columns.

Because `ranksampling()` is an internal function, its interface may change across versions of `netmeta`. The public `netmeta::rankogram()` function is an alternative for extracting the same type of ranking probability matrix:

```r
set.seed(123)

ranks <- netmeta::rankogram(
  net,
  nsim = 50000,
  common = TRUE,
  random = FALSE,
  small.values = "desirable"
)

P <- as.matrix(ranks$ranking.matrix.common)

bar_ridge(P)
bar_violin(P)
```

## Further customization and export

All four plotting functions return `ggplot` objects, allowing users to add titles, change theme settings, or export figures without modifying the ranking probabilities. In the example below, `p` is the stacked bar chart returned by `bar_stacked(P)`, and `ggsave()` exports that object to a PDF with a width of 10 inches and height of 6 inches.

```r
p <- bar_stacked(P) +
  ggplot2::theme(legend.position = "bottom")

p

ggplot2::ggsave(
  filename = "bar_stacked.pdf",
  plot = p,
  width = 10,
  height = 6,
  units = "in"
)
```

## Documentation

After installing and loading `barvis`, use the following R help commands to view the function descriptions, input requirements, and available arguments:

```r
?bar_ridge
?bar_violin
?bar_ranko
?bar_stacked
```

## Runnable examples

Each plotting function includes runnable examples in its installed R help documentation. After installing and loading `barvis`, run the following commands to generate example plots without preparing your own ranking probability matrix or fitting an NMA model:

```r
library(barvis)

example("bar_ridge", package = "barvis")
example("bar_violin", package = "barvis")
example("bar_ranko", package = "barvis")
example("bar_stacked", package = "barvis")
```

The examples use small ranking probability matrices and illustrate the available customization options.

## Authors

- Yutong Wu
- Audrey Béliveau
- Matthias Schonlau

## License

To be determined.
