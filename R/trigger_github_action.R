#' Trigger a GitHub Action workflow
#'
#' Triggers a GitHub Actions workflow dispatch event via the GitHub API.
#' Requires a GITHUB_PAT environment variable with appropriate permissions
#' (workflow or repo scope). 
#'
#' @param repo Character string. A GitHub repository name in "owner/repo" format (e.g., "smach/actionsMonitoR").
#' @param workflow_file Character string. The GitHub Action workflow filename (e.g., "deploy.yml").
#' @param ref Character string. The git reference (branch or tag) to run the workflow on. Defaults to "main".
#'
#' @return Logical. TRUE if the workflow was triggered successfully (HTTP 204), FALSE otherwise.
#' @export
#'
#' @examples
#' \dontrun{
#' # Trigger a workflow on the main branch
#' trigger_github_action("smach/myrepo", "build.yml")
#'
#' # Trigger a workflow on a specific branch
#' trigger_github_action("smach/myrepo", "deploy.yml", ref = "develop")
#' }
#'
trigger_github_action <- function(repo, workflow_file, ref = "main") {
  token <- Sys.getenv("GITHUB_PAT")
  
  if (token == "") {
    message(paste("WARNING: GITHUB_PAT not set, cannot trigger", repo))
    return(FALSE)
  }
  
  gh_api_url <- paste0(
    "https://api.github.com/repos/", repo,
    "/actions/workflows/", workflow_file, "/dispatches"
  )
  
  response <- tryCatch({
    httr::POST(
      gh_api_url,
      httr::add_headers(
        Authorization = paste("Bearer", token),
        Accept = "application/vnd.github.v3+json"
      ),
      body = list(ref = ref),
      encode = "json"
    )
  }, error = function(e) {
    message(paste("ERROR triggering", repo, ":", e$message))
    return(NULL)
  })
  
  if (is.null(response)) return(FALSE)
  
  success <- httr::status_code(response) == 204
  if (success) {
    message(paste("Successfully triggered", workflow_file, "in", repo))
  } else {
    message(paste("Failed to trigger", repo, "- status:", httr::status_code(response)))
  }
  
  return(success)
}
