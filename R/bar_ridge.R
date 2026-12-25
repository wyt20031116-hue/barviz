#' Bar-Based Ridgeline Plot
#'
#' Visualizes posterior treatment ranking probabilities
#' using probability bars arranged along treatment-specific
#' baselines.
#'
#' @param data A numeric matrix of ranking probabilities,
#'   with treatments in rows and ranks in columns.
#'   Row names must specify treatment names, and columns
#'   must be arranged in increasing rank order.
#'   Alternatively, a data frame containing treatment,
#'   rank, and prob is accepted.
#' @param order A character vector specifying the treatment order
#'   from top to bottom. If NULL (default), the original
#'   treatment order is used.
#' @param spacing A finite positive numeric value specifying the
#'   distance between adjacent treatment baselines.
#'   Values in (0, 1] are generally recommended.
#'   If NULL (default), spacing is automatically determined from
#'   the ranking probabilities to avoid overlapping bars.
#'   Smaller values may result in overlapping bars.
#' @param colors A character vector of valid R color names
#'   or hexadecimal color codes.
#'   If NULL (default), 34 colors from Palette36
#'   (Coombes et al., 2019) are used, excluding the first
#'   two colors.
#'   Colors are assigned sequentially according to the treatment
#'   order. If fewer colors than treatments are provided,
#'   the colors are recycled and a warning is issued.
#' @param label_size Font size of treatment labels, in points.
#'   Defaults to 15.
#' @param label_angle Rotation angle of treatment labels,
#'   in degrees. Defaults to 0 (horizontal).
#' @param show_arrows Logical. Whether to display the spacing
#'   arrows and their numerical labels. Defaults to TRUE.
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
#' # Default ridgeline plot
#' bar_ridge(P)
#'
#' # Customize treatment order and spacing
#' bar_ridge(P, order = c("C", "A", "B"), spacing = 0.5)
#'
#' # Customize treatment colors
#' bar_ridge(P, colors = c("steelblue", "orange", "darkgreen"))
#'
#' # Customize treatment labels
#' bar_ridge(P, label_size = 12, label_angle = 45)
#'
#' # Hide spacing arrows
#' bar_ridge(P, show_arrows = FALSE)
#'
#' # Customize axis titles and font sizes
#' bar_ridge(P) +
#'   ggplot2::labs(x = "Treatment rank", y = "Treatment") +
#'   ggplot2::theme(
#'     axis.title.x = ggplot2::element_text(size = 22),
#'     axis.title.y = ggplot2::element_text(size = 22),
#'     axis.text.x = ggplot2::element_text(size = 18)
#'   )
#' @export

bar_ridge <- function(
    data,
    order = NULL,
    spacing = NULL,
    colors = NULL,
    label_size = 15,
    label_angle = 0,
    show_arrows = TRUE
) {

  # --------------------------------------------------
  # 1. Data preparation
  # --------------------------------------------------

  if (!is.logical(show_arrows) ||
      length(show_arrows) != 1L ||
      is.na(show_arrows)) {
    stop("show_arrows must be TRUE or FALSE.", call. = FALSE)
  }

  plot_data <- prepare_data(data, order)

  if (is.null(spacing)) spacing <- default_spacing(plot_data, "ridge")

  treatment_labels <- levels(plot_data$treatment)
  J <- length(treatment_labels)

  guides <- prepare_guides(spacing, "ridge")

  plot_data$treatment_pos <-
    (J - plot_data$treatment_index + 1) * spacing

  # Arrange rows in treatment order for consistent drawing
  plot_data <- plot_data[
    base::order(
      plot_data$treatment_index,
      plot_data$rank
    ),
    , drop = FALSE
  ]

  baselines <- rev(seq_len(J)) * spacing

  treatment_colors <- stats::setNames(
    resolve_palette(J, colors),
    treatment_labels
  )

  # --------------------------------------------------
  # 2. Core Grammar of Graphics construction
  # --------------------------------------------------

  p <- ggplot2::ggplot(
    plot_data,
    ggplot2::aes(
      x = rank_factor,
      y = prob,
      group = treatment,
      fill = treatment,
      nudge_y = treatment_pos
    )
  ) +
    ggplot2::geom_col(
      width = 1,
      orientation = "x",
      position = ggplot2::position_nudge(),
      alpha = 0.75,
      colour = "black",
      linewidth = 0.20
    ) +
    ggplot2::scale_x_discrete(
      drop = FALSE
    ) +
    ggplot2::scale_y_continuous(
      breaks = baselines,
      labels = treatment_labels
    ) +
    ggplot2::scale_fill_manual(
      values = treatment_colors,
      guide = "none",
      drop = FALSE
    )

  # --------------------------------------------------
  # 3. Auxiliary graphical layers
  # --------------------------------------------------

  # Baseline reference lines
  p <- p +
    ggplot2::geom_segment(
      data = data.frame(y = baselines),
      mapping = ggplot2::aes(
        x = 0.5,
        xend = J + 0.5,
        y = y,
        yend = y
      ),
      inherit.aes = FALSE,
      colour = "black",
      linewidth = 0.20
    )

  # Probability guides between adjacent baselines
  ridge_guides <- as.vector(
    outer(
      baselines[-1L],
      guides$offsets,
      "+"
    )
  )

  # Probability guides above the top treatment
  top_prob <- max(
    plot_data$prob[plot_data$treatment_index == 1L]
  )

  top_guides <- baselines[1L] +
    probability_steps(top_prob, guides$step)

  ridge_guides <- c(ridge_guides, top_guides)

  # Draw probability guides
  if (length(ridge_guides) > 0L) {

    p <- p +
      ggplot2::annotate(
        "segment",
        x = 0.5,
        xend = J + 0.5,
        y = ridge_guides,
        yend = ridge_guides,
        colour = "grey30",
        alpha = 0.45,
        linewidth = 0.23,
        linetype = "longdash"
      )
  }

  # --------------------------------------------------
  # 4. Arrow annotations
  # --------------------------------------------------

  arrows <- prepare_arrows(J)

  if (show_arrows && !is.null(arrows)) {

    major_pair <- J - 1L
    minor_pair <- max(1L, J - 2L)

    arrow_x <- J + 0.63
    label_x <- arrow_x + 0.17

    # Major arrow
    major <- data.frame(
      x = arrow_x,
      xend = arrow_x,
      y = baselines[major_pair + 1L],
      yend = baselines[major_pair]
    )

    p <- p +
      ggplot2::geom_segment(
        data = major,
        mapping = ggplot2::aes(
          x = x,
          xend = xend,
          y = y,
          yend = yend
        ),
        inherit.aes = FALSE,
        arrow = grid::arrow(
          ends = "both",
          type = "closed",
          length = grid::unit(0.10, "cm")
        ),
        linewidth = 0.40
      )

    # Major arrow label
    p <- p +
      ggplot2::annotate(
        "text",
        x = label_x,
        y = mean(c(major$y, major$yend)),
        label = format(signif(spacing, 4), trim = TRUE),
        hjust = 0,
        size = 4
      )

    # Minor arrows
    # Separate gap required to avoid overlapping labels
    if (J >= 3L) {

      minor_y <- baselines[minor_pair + 1L] +
        c(2, 3) * guides$step

      minor <- data.frame(
        x = arrow_x,
        xend = arrow_x,
        y = minor_y +
          c(-1, 1) * 1.25 * guides$step,
        yend = minor_y
      )

      extensions <- data.frame(
        x = J + 0.5,
        xend = arrow_x,
        y = minor_y,
        yend = minor_y
      )

      p <- p +
        ggplot2::geom_segment(
          data = extensions,
          mapping = ggplot2::aes(
            x = x,
            xend = xend,
            y = y,
            yend = yend
          ),
          inherit.aes = FALSE,
          colour = "grey30",
          linewidth = 0.23,
          linetype = "longdash"
        ) +
        ggplot2::geom_segment(
          data = minor,
          mapping = ggplot2::aes(
            x = x,
            xend = xend,
            y = y,
            yend = yend
          ),
          inherit.aes = FALSE,
          arrow = grid::arrow(
            ends = "last",
            type = "closed",
            length = grid::unit(0.10, "cm")
          ),
          linewidth = 0.40
        ) +
        ggplot2::annotate(
          "text",
          x = label_x,
          y = mean(minor_y),
          label = format(
            signif(guides$step, 4),
            trim = TRUE
          ),
          hjust = 0,
          size = 4
        )
    }
  }

  # --------------------------------------------------
  # 5. Appearance
  # --------------------------------------------------

  p <- p +
    ggplot2::coord_cartesian(
      xlim = c(0.5, J + 1.6),
      expand = FALSE,
      clip = "on"
    ) +
    ggplot2::labs(
      x = "Rank",
      y = NULL
    ) +
    ggplot2::theme_minimal(base_size = 12) +
    ggplot2::theme(
      panel.grid.major = ggplot2::element_blank(),
      panel.grid.minor = ggplot2::element_blank(),
      axis.text.y = ggplot2::element_text(
        size = label_size,
        colour = "black",
        angle = label_angle,
        hjust = 1,
        vjust = 0.5
      ),
      axis.text.x = ggplot2::element_text(
        size = 15,
        colour = "black"
      ),
      axis.title.x = ggplot2::element_text(
        size = 17,
        colour = "black"
      ),
      plot.margin = ggplot2::margin(
        10, 16, 10, 10,
        unit = "pt"
      )
    )

  return(p)
}
