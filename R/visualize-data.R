#' Format an Actions Dashboard as an Interactive Table
#'
#' Creates a styled, interactive HTML table from the Actions dashboard data frame.
#'
#' @param actions_data A data frame produced by `fetch_actions_dashboard()`.
#' @return A `reactable` HTML widget object.
#' @importFrom reactable reactable colDef
#' @importFrom htmltools tags
#' @export
format_actions_dashboard <- function(actions_data) {
  if (!is.data.frame(actions_data)) {
    stop("Input must be a data frame from fetch_actions_dashboard().")
  }

  reactable::reactable(
    actions_data,
    filterable = TRUE,
    searchable = TRUE,
    showPageSizeOptions = TRUE,
    pageSizeOptions = c(10, 20, 50),
    defaultPageSize = 10,
    highlight = TRUE,
    striped = TRUE,
    bordered = TRUE,
    defaultSortOrder = "desc",
    defaultSorted = "last_run_updated_at",
    columns = list(
      repository = reactable::colDef(minWidth = 200),
      workflow_name = reactable::colDef(minWidth = 150),
      trigger_event = reactable::colDef(
        name = "Trigger",
        minWidth = 140,
        cell = function(value) {
          if (is.na(value)) return("—")
          icon <- switch(value,
                         "schedule" = "⏰",
                         "workflow_dispatch" = "👉",
                         "push" = "⬆️",
                         "pull_request" = "🔀",
                         "workflow_call" = "📞",
                         "⚙️" # Default
          )
          htmltools::tags$span(
            htmltools::tags$span(style = "margin-right: 8px;", icon),
            value
          )
        }
      ),
      last_run_status = reactable::colDef(
        name = "Last Status",
        minWidth = 120,
        style = function(value) {
          color <- switch(is.na(value), "#777",
                          switch(value,
                                 "success" = "#008000",
                                 "failure" = "#e00000",
                                 "in_progress" = "#f0ad4e",
                                 "cancelled" = "#777777",
                                 "never run" = "#aaaaaa",
                                 "#333333"
                          )
          )
          list(color = color, fontWeight = "bold")
        }
      ),
      last_run_updated_at = reactable::colDef(
        name = "Last Run (UTC)",
        minWidth = 160,
        cell = function(value) {
          if (is.na(value)) return("—")
          format(as.POSIXct(value), "%Y-%m-%d %H:%M")
        }
      )
    )
  )
}
