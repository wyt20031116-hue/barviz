#' Stacked Bar Chart of Ranking Probabilities
#'
#' Visualizes posterior treatment ranking probabilities
#' using stacked probability bars for each rank.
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
#'   If NULL (default), 34 colors from the Polychrome Palette36
#'   are used, excluding the first two colors.
#'   Colors are assigned sequentially according to the treatment
#'   order. If fewer colors than treatments are provided,
#'   the colors are recycled and a warning is issued.
#'
#' @return A ggplot object.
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
#' # Default stacked bar chart
#' bar_stacked(P)
#'
#' # Customize treatment order
#' bar_stacked(P, order = c("C", "A", "B"))
#'
#' # Customize treatment colors
#' bar_stacked(
#'   P,
#'   colors = c("steelblue", "orange", "darkgreen")
#' )
#'
#' @export

bar_stacked <- function(
    data,
    order = NULL,
    colors = NULL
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
      position = "stack",
      width = 0.9,
      alpha = 0.75,
      colour = "black",
      linewidth = 0.15
    )

  return(p)
}
