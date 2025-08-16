#' Fetch Data for All GitHub Actions Statuses
#'
#' Retrieves the latest run status for every workflow across all repositories
#' for the authenticated user, printing live feedback to the console.
#'
#' @return A single data frame summarizing the status of all workflows.
#' @importFrom gh gh
#' @importFrom purrr map_chr map
#' @importFrom dplyr bind_rows
#' @importFrom rlang `%||%`
#' @export
fetch_actions_data <- function() {
  # --- Helper function defined inside the main function ---
  # This keeps it internal without needing a separate file.
  get_workflow_statuses_for_repo <- function(repo_full_name) {
    tryCatch({
      workflows <- gh::gh(
        "/repos/{owner}/{repo}/actions/workflows",
        owner = strsplit(repo_full_name, "/")[[1]][1],
        repo = strsplit(repo_full_name, "/")[[1]][2],
        .limit = Inf
      )
      if (workflows$total_count == 0) return(NULL)

      purrr::map_df(workflows$workflows, function(wf) {
        latest_run <- gh::gh(
          "/repos/{owner}/{repo}/actions/workflows/{workflow_id}/runs",
          owner = strsplit(repo_full_name, "/")[[1]][1],
          repo = strsplit(repo_full_name, "/")[[1]][2],
          workflow_id = wf$id,
          .limit = 1
        )
        if (latest_run$total_count > 0) {
          run_details <- latest_run$workflow_runs[[1]]
          data.frame(
            repository = repo_full_name,
            workflow_name = wf$name,
            trigger_event = run_details$event,
            last_run_status = rlang::`%||%`(run_details$conclusion, run_details$status),
            last_run_updated_at = run_details$updated_at
          )
        } else {
          data.frame(
            repository = repo_full_name,
            workflow_name = wf$name,
            trigger_event = NA_character_,
            last_run_status = "never run",
            last_run_updated_at = NA_character_
          )
        }
      })
    }, error = function(e) {
      return(NULL)
    })
  }
  # --- End of helper function ---

  cat("Fetching all repositories for the authenticated user...\n")
  all_repos <- gh::gh("/user/repos", .limit = Inf)
  repo_names <- purrr::map_chr(all_repos, "full_name")

  cat(paste("Found", length(repo_names), "repositories. Checking each for workflows...\n\n"))

  # Map over repo names, get statuses, and provide immediate feedback
  all_results <- purrr::map(repo_names, function(repo) {
    res <- get_workflow_statuses_for_repo(repo)
    if (is.null(res) || nrow(res) == 0) {
      cat(sprintf("❌ Repo '%s' has no Actions.\n", repo))
      return(NULL)
    } else {
      cat(sprintf("✅ Repo '%s' has Actions.\n", repo))
      return(res)
    }
  })

  # Bind all the data frames together into one
  dashboard_data <- dplyr::bind_rows(all_results)

  cat(glue::glue("\nDone. Found {nrow(dashboard_data)} workflows. Returning data frame.\n"))
  return(dashboard_data)
}

