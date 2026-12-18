# Step 1:
# Create a free github account and make a public github repository, for example `bien_relay`. 
#
# Step 2:
# Add a file .github/workflows/bien.yml:
# See for example: https://github.com/mhoehle/bien_relay/blob/main/.github/workflows/bien.yml
#
# Step 3: Create a github API token: 
# Choose Settings → Developer settings → Fine-grained personal access tokens. Limit it to this one repository, with permission Actions: Read and write.
# Store your token locally or use usethis::edit_r_environ()
# after which you might have to restart R.
#
# Step 4: Run the following R code (I have my token locally)

library(httr2)
library(tidyverse)

Sys.setenv(GITHUB_TOKEN = readLines("~/Secrets/github/bien_relay-api.txt"))
Sys.getenv("GITHUB_TOKEN")

# Function to run the query
run_bien <- function(sql, owner = "<your-name>", repo = "bien_relay") {
  request(sprintf("https://api.github.com/repos/%s/%s/actions/workflows/bien.yml/dispatches",
                  owner, repo)) |>
    req_auth_bearer_token(Sys.getenv("GITHUB_TOKEN")) |>
    req_body_json(list(ref = "main", inputs = list(sql = sql))) |>
    req_perform()
  message("Started. Check the Actions tab on GitHub; it usually takes 2-4 minutes.")
}

# The result of the query is made public. That is fine 
# for BIEN's public data, but GitHub rejects files over 100 MB, so filter the query with WHERE or LIMIT.

run_bien("SELECT scrubbed_species_binomial, latitude, longitude
          FROM view_full_occurrence_individual
          WHERE scrubbed_species_binomial = 'Fagus sylvatica' LIMIT 1000",
         owner = "mhoehle")

# once the run is finished (this might take several minutes)
df <- read.csv(sprintf("https://raw.githubusercontent.com/%s/bien_relay/main/result.csv",
                       "mhoehle"))
View(df)
