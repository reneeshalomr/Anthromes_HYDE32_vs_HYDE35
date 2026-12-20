# Run Nick's 2021 analysis locally
if (!requireNamespace('rmarkdown', quietly=TRUE)) install.packages('rmarkdown', repos='https://cloud.r-project.org')
compendium <- Sys.getenv('ANTHROMES_2021_COMPENDIUM', unset='')
if (compendium == '' || !dir.exists(compendium)) stop('Set ANTHROMES_2021_COMPENDIUM to the 2021 compendium folder.')
setwd(file.path(compendium, 'analysis'))
rmarkdown::render('analysis.Rmd', output_file='analysis_reproduced.html', quiet=FALSE)
