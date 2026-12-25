#' Bar-Based Rankograms
#'
#' Visualizes posterior treatment ranking probabilities
#' in separate panels for each treatment, with ranks on
#' the horizontal axis and probabilities on the vertical axis.
#'
#' @param data A numeric matrix of ranking probabilities,
#'   with treatments in rows and ranks in columns.
#'   Row names must specify treatment names, and columns
#'   must be arranged in increasing rank order.
#'   Alternatively, a data frame containing treatment,
#'   rank, and prob is accepted.
#' @param order A character vector specifying the treatment order.
#'   If NULL (default), the original treatment order is used.
#' @param colors A character vector of valid R color names
#'   or hexadecimal color codes.
#'   If NULL (default), 34 colors from Palette36
#'   (Coombes et al., 2019) are used, excluding the first
#'   two colors.
#'   Colors are assigned sequentially according to the treatment
#'   order. If fewer colors than treatments are provided,
#'   the colors are recycled and a warning is issued.
#' @param nrow A positive integer specifying the number of rows
#'   in the faceted display. Defaults to NULL.
#' @param ncol A positive integer specifying the number of columns
#'   in the faceted display. Defaults to NULL.
#'   If both nrow and ncol are NULL, the layout is automatically
#'   determined by ggplot2.
#' @param label_size Font size of treatment labels, in points.
#'   Defaults to 15.
#' @param label_angle Rotation angle of treatment labels,
#'   in degrees. Defaults to 0 (horizontal).
#'
#' @return A ggplot object that can be further customized
#'   using standard ggplot2 functions.
#'
#' @references
#' Coombes KR, Brock G, Abrams ZB, Abruzzo LV (2019).
#' Polychrome: Creating and Assessing Qualitative Palettes
#' with Many Colors.
#' \emph{Journal of Statistical Software, Code Snippets},
#' 90(1), 1--23.
#' \doi{10.18637/jss.v090.c01}.
#'
#' @examples
#' P <- matrix(
#'   c(0.6, 0.3, 0.1,
#'     0.3, 0.4, 0.3,
#'     0.1, 0.3, 0.6),
#'   nrow = 3,
#'   byrow = TRUE,
#'   dimnames = list(c("A", "B", "C"), 1:3)
#' )
#'
#' # Default rankogram
#' bar_ranko(P)
#'
#' # Customize treatment order
#' bar_ranko(P, order = c("C", "A", "B"))
#'
#' # Customize treatment colors
#' bar_ranko(P, colors = c("steelblue", "orange", "darkgreen"))
#'
#' # Display all treatments in one row
#' bar_ranko(P, nrow = 1)
#'
#' # Display all treatments in one column
#' bar_ranko(P, ncol = 1)
#'
#' # Customize treatment labels
#' bar_ranko(P, label_size = 12, label_angle = 45)
#'
#' # Customize axis titles and font sizes
#' bar_ranko(P) +
#'   ggplot2::labs(x = "Treatment rank", y = "Ranking probability") +
#'   ggplot2::theme(
#'     axis.title.x = ggplot2::element_text(size = 22),
#'     axis.title.y = ggplot2::element_text(size = 22),
#'     axis.text.x = ggplot2::element_text(size = 18),
#'     axis.text.y = ggplot2::element_text(size = 18)
#'   )
#' @export

bar_ranko <- function(
    data,
    order = NULL,
    colors = NULL,
    nrow = NULL,
    ncol = NULL,
    label_size = 15,
    label_angle = 0
) {

  # --------------------------------------------------
  # 1. Data preparation
  # --------------------------------------------------

  plot_data <- prepare_data(data, order)

  # --------------------------------------------------
  # 2. Shared graphical components
  # --------------------------------------------------

  base_plot <- base_rank_plot(
    plot_data,
    colors
  )

  # --------------------------------------------------
  # 3. Core Grammar of Graphics construction
  # --------------------------------------------------

  p <- base_plot +
    ggplot2::geom_col(
      position = "identity",
      width = 0.9,
      alpha = 0.75,
      colour = "black",
      linewidth = 0.20
    ) +
    ggplot2::facet_wrap(
      ~ treatment,
      nrow = nrow,
      ncol = ncol,
      strip.position = "bottom",
      labeller = ggplot2::label_wrap_gen(width = 15)
    )

  # --------------------------------------------------
  # 4. Appearance
  # --------------------------------------------------

  p <- p +
    ggplot2::theme(
      legend.position = "none",
      panel.spacing.x = grid::unit(0.30, "lines"),
      strip.placement = "outside",
      strip.background = ggplot2::element_blank(),
      strip.text.x.bottom = ggplot2::element_text(
        size = label_size,
        angle = label_angle,
        colour = "black"
      )
    )

  return(p)
}
