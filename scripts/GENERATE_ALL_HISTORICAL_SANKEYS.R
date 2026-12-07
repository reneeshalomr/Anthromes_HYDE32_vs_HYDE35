# GENERATE_ALL_HISTORICAL_SANKEYS.R
# Purpose: generate area-weighted Sankey diagrams for every historical HYDE 3.2 vs HYDE 3.5
# time slice, plus an index for selecting representative paper figures.
#
# Expected project root:
# Anthromes_2025/
#   test_results/
#     hyde32_<time>_anthromes.rds
#     hyde35_<time>_anthromes.rds
#     hyde32_<time>_dgg_reconstructed.rds
#     hyde35_<time>_dgg.rds
#
# If your local filenames differ, edit the four patterns below.

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(ggplot2)
  library(ggalluvial)
})

root <- normalizePath(".", winslash="/")
test_dir <- file.path(root, "test_results")
out_dir <- file.path(root, "FINAL_FOR_ERLE", "HISTORICAL_SANKEYS_ALL")
dir.create(out_dir, recursive=TRUE, showWarnings=FALSE)

names_map <- c(
  "11"="Urban","12"="Mixed settlements","21"="Rice villages",
  "22"="Irrigated villages","23"="Rainfed villages","24"="Pastoral villages",
  "31"="Residential irrigated croplands","32"="Residential rainfed croplands",
  "33"="Populated croplands","34"="Remote croplands",
  "41"="Residential rangelands","42"="Populated rangelands",
  "43"="Remote rangelands","51"="Residential woodlands",
  "52"="Populated woodlands","53"="Remote woodlands",
  "54"="Inhabited drylands","61"="Wild woodlands",
  "62"="Wild drylands","63"="Ice"
)

anthrome_colors <- c(
 "Urban"="#A80000","Mixed settlements"="#FF0000","Rice villages"="#0070FF",
 "Irrigated villages"="#00A9E6","Rainfed villages"="#A900E6","Pastoral villages"="#FF73DF",
 "Residential irrigated croplands"="#00FFC5","Residential rainfed croplands"="#E6E600",
 "Populated croplands"="#FFFF73","Remote croplands"="#FFFFBE","Residential rangelands"="#E69800",
 "Populated rangelands"="#FFD37F","Remote rangelands"="#FFEBAF","Residential woodlands"="#38A800",
 "Populated woodlands"="#A5F57A","Remote woodlands"="#D3FFB2","Inhabited drylands"="#D9BD75",
 "Wild woodlands"="#DAF2EA","Wild drylands"="#E1E1E1","Ice"="#FAFFFF"
)

# Historical order from the project: 75 slices, 10,000 BC through 2017 AD.
time_labels <- c(
  "10000BC","9000BC","8000BC","7000BC","6000BC","5000BC","4000BC","3000BC","2000BC","1000BC",
  "1AD","100AD","200AD","300AD","400AD","500AD","600AD","700AD","800AD","900AD","1000AD",
  "1100AD","1200AD","1300AD","1400AD","1500AD","1600AD","1700AD","1710AD","1720AD","1730AD",
  "1740AD","1750AD","1760AD","1770AD","1780AD","1790AD","1800AD","1810AD","1820AD","1830AD",
  "1840AD","1850AD","1860AD","1870AD","1880AD","1890AD","1900AD","1910AD","1920AD","1930AD",
  "1940AD","1950AD","1960AD","1970AD","1980AD","1990AD","2000AD","2001AD","2002AD","2003AD",
  "2004AD","2005AD","2006AD","2007AD","2008AD","2009AD","2010AD","2011AD","2012AD","2013AD",
  "2014AD","2015AD","2016AD","2017AD"
)

find_file <- function(patterns) {
  for (pat in patterns) {
    x <- list.files(test_dir, pattern=pat, full.names=TRUE, ignore.case=TRUE)
    if(length(x)) return(x[1])
  }
  NA_character_
}

read_transition <- function(label) {
  old_file <- find_file(c(
    paste0("^hyde32_", label, "_anthromes\\.rds$"),
    paste0("^hyde32_", label, ".*anthromes.*\\.rds$")
  ))
  new_file <- find_file(c(
    paste0("^hyde35_", label, "_anthromes\\.rds$"),
    paste0("^hyde35_", label, ".*anthromes.*\\.rds$")
  ))
  old_dgg <- find_file(c(
    paste0("^hyde32_", label, "_dgg_reconstructed\\.rds$"),
    paste0("^hyde32_", label, ".*dgg.*\\.rds$")
  ))
  new_dgg <- find_file(c(
    paste0("^hyde35_", label, "_dgg\\.rds$"),
    paste0("^hyde35_", label, ".*dgg.*\\.rds$")
  ))
  if(any(is.na(c(old_file,new_file,old_dgg,new_dgg)))) return(NULL)

  a <- readRDS(old_file)
  b <- readRDS(new_file)
  # Prefer HYDE 3.5 DGG area because it is the project area source for the 2017
  # area-weighted analysis. Area is joined by the common DGG identifier.
  d <- readRDS(new_dgg)

  stopifnot("ANL12_ID" %in% names(a), "ANL12_ID" %in% names(b))
  if(!"anthrome" %in% names(a) || !"anthrome" %in% names(b))
    stop("anthrome column missing for ", label)

  area_col <- intersect(c("land_area","area_km2","area"), names(d))[1]
  if(is.na(area_col)) stop("No area column found in ", new_dgg)

  aa <- a %>% select(ANL12_ID, old=anthrome)
  bb <- b %>% select(ANL12_ID, new=anthrome)
  dd <- d %>% select(ANL12_ID, area=.data[[area_col]])

  x <- inner_join(aa, bb, by="ANL12_ID") %>%
       inner_join(dd, by="ANL12_ID") %>%
       filter(!is.na(old), !is.na(new), old != new)

  if(!nrow(x)) return(NULL)

  x %>%
    mutate(
      old=as.character(old),
      new=as.character(new),
      from=unname(names_map[old]),
      to=unname(names_map[new])
    ) %>%
    filter(!is.na(from), !is.na(to)) %>%
    group_by(from,to) %>%
    summarise(area_km2=sum(area, na.rm=TRUE), cells=n(), .groups="drop") %>%
    arrange(desc(area_km2))
}

make_sankey <- function(tab, label) {
  total <- sum(tab$area_km2)
  # Display enough pathways to reach >=75% changed area, capped at 35;
  # this keeps the full stack readable while preventing "Other" from dominating.
  tab <- tab %>%
    mutate(cum=cumsum(area_km2)/total) %>%
    filter(cum <= 0.75 | row_number()==1)
  if(nrow(tab) > 35) tab <- tab[1:35,]
  displayed <- sum(tab$area_km2)
  other <- total - displayed

  sankey <- bind_rows(
    tab %>% transmute(from,to,value=area_km2),
    if(other > 0) tibble(from="Other", to="Other", value=other) else tibble()
  )
  nodes <- unique(c(sankey$from,sankey$to))
  sankey$from <- factor(sankey$from, levels=nodes)
  sankey$to <- factor(sankey$to, levels=nodes)

  p <- ggplot(sankey,
              aes(axis1=from, axis2=to, y=value)) +
    geom_alluvium(aes(fill=from), alpha=.75, width=1/12) +
    geom_stratum(aes(fill=after_stat(stratum)), width=1/10, color="grey30") +
    geom_text(stat="stratum", aes(label=after_stat(stratum)), size=2.7) +
    scale_x_discrete(limits=c("HYDE 3.2","HYDE 3.5"), expand=c(.08,.08)) +
    scale_fill_manual(values=anthrome_colors, na.value="grey70", drop=FALSE) +
    scale_y_continuous(labels=scales::label_number(big.mark=",")) +
    labs(
      title=paste("HYDE 3.2 → HYDE 3.5 Anthrome reassignments:", label),
      subtitle=paste0(
        format(round(total), big.mark=","),
        " km² changed area; displayed pathways = ",
        scales::percent(displayed/total, accuracy=.01),
        "; Other = ", scales::percent(other/total, accuracy=.01)
      ),
      x=NULL, y="Changed DGG-cell area (km²)"
    ) +
    theme_minimal(base_size=10) +
    theme(legend.position="none", panel.grid.major.x=element_blank(),
          axis.text.x=element_text(face="bold"))

  ggsave(file.path(out_dir,paste0("SANKEY_",label,".png")),p,width=12,height=8,dpi=300)
  ggsave(file.path(out_dir,paste0("SANKEY_",label,".pdf")),p,width=12,height=8)
  invisible(c(total_area=total, displayed_area=displayed, other_area=other,
              pathways=nrow(tab)))
}

index <- list()
for(label in time_labels) {
  tab <- tryCatch(read_transition(label), error=function(e) {warning(label,": ",e$message); NULL})
  if(is.null(tab)) next
  info <- make_sankey(tab,label)
  index[[length(index)+1]] <- tibble(
    time=label,
    changed_area_km2=as.numeric(info["total_area"]),
    displayed_area_km2=as.numeric(info["displayed_area"]),
    other_area_km2=as.numeric(info["other_area"]),
    displayed_fraction=as.numeric(info["displayed_area"])/as.numeric(info["total_area"]),
    pathways_displayed=as.integer(info["pathways"])
  )
}

index <- bind_rows(index)
write_csv(index,file.path(out_dir,"ALL_HISTORICAL_SANKEY_INDEX.csv"))

# Representative selection requested in the meeting:
# 1000 AD = early significant period; 1890 AD = peak global difference;
# 2017 AD = present endpoint. 8000 BC is retained as an optional fourth
# early-Holocene panel because it has a simple, highly concentrated transition structure.
representative <- index %>%
  filter(time %in% c("8000BC","1000AD","1890AD","2017AD"))
write_csv(representative,file.path(out_dir,"REPRESENTATIVE_SANKEYS.csv"))
