library(dplyr)
library(ggplot2)
library(ggalluvial)
library(scales)

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
indir <- file.path(root,"FINAL_FOR_ERLE","POPULATION_ANALYSIS")
outdir <- indir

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

colors <- c(
"Urban"="#A80000","Mixed settlements"="#FF0000",
"Rice villages"="#0070FF","Irrigated villages"="#00A9E6",
"Rainfed villages"="#A900E6","Pastoral villages"="#FF73DF",
"Residential irrigated croplands"="#00FFC5",
"Residential rainfed croplands"="#E6E600",
"Populated croplands"="#FFFF73","Remote croplands"="#FFFFBE",
"Residential rangelands"="#E69800","Populated rangelands"="#FFD37F",
"Remote rangelands"="#FFEBAF","Residential woodlands"="#38A800",
"Populated woodlands"="#A5F57A","Remote woodlands"="#D3FFB2",
"Inhabited drylands"="#D9BD75","Wild woodlands"="#DAF2EA",
"Wild drylands"="#E1E1E1","Ice"="#FAFFFF","Other"="grey60"
)

years <- c("8000BC","1000AD","1890AD","2017AD")

for(y in years){

  f <- file.path(indir,paste0(y,"_POPULATION_WEIGHTED_TRANSITIONS.csv"))
  d <- read.csv(f,stringsAsFactors=FALSE)

  d <- d %>%
    filter(population > 0) %>%
    arrange(desc(population)) %>%
    mutate(
      old_name=unname(names_map[as.character(old_anthrome)]),
      new_name=unname(names_map[as.character(new_anthrome)])
    )

  if(any(is.na(d$old_name)) || any(is.na(d$new_name))){
    stop(paste("Unmapped Anthrome code detected in",y))
  }

  total_population <- sum(d$population)

  d <- d %>%
    mutate(
      pct=100*population/total_population,
      cumulative=cumsum(pct)
    )

  n_keep <- which(d$cumulative >= 75)[1]
  if(is.na(n_keep)) n_keep <- nrow(d)

  top <- d %>% slice_head(n=n_keep)

  other_population <- if(n_keep < nrow(d)){
    sum(d$population[(n_keep+1):nrow(d)])
  } else 0

  if(other_population > 0){
    other <- data.frame(
      old_name="Other",
      new_name="Other",
      population=other_population
    )
    plotdata <- bind_rows(top,other)
  } else {
    plotdata <- top
  }

  write.csv(
    plotdata,
    file.path(outdir,paste0("POPULATION_SANKEY_",y,"_CANONICAL_DATA.csv")),
    row.names=FALSE
  )

  p <- ggplot(
    plotdata,
    aes(axis1=old_name,axis2=new_name,y=population)
  ) +
    geom_alluvium(
      aes(fill=old_name),
      alpha=0.72,
      width=1/14,
      knot.pos=0.35
    ) +
    geom_stratum(
      width=1/9,
      fill="grey95",
      colour="grey30",
      linewidth=0.5
    ) +
    geom_text(
      stat="stratum",
      aes(label=after_stat(stratum)),
      size=3.4,
      lineheight=0.9
    ) +
    scale_x_discrete(
      limits=c("HYDE 3.2","HYDE 3.5"),
      expand=c(.18,.10)
    ) +
    scale_y_continuous(
      labels=scales::label_scientific(digits=2),
      expand=expansion(mult=c(0.02,0.04))
    ) +
    scale_fill_manual(
      values=colors,
      na.value="grey60"
    ) +
    labs(
      title=paste0(y,": Population-weighted Anthrome reassignment between HYDE 3.2 and HYDE 3.5"),
      subtitle=paste0(
        "Top transitions account for ",
        round(100*sum(top$population)/total_population,1),
        "% of population in DGG cells with differing classifications; Other = ",
        round(100*other_population/total_population,1),
        "%"
      ),
      x=NULL,
      y="Population residing in DGG cells with differing Anthrome classification",
      fill="HYDE 3.2 Anthrome"
    ) +
    theme_classic(base_size=13) +
    theme(
      plot.title=element_text(face="bold",size=16),
      plot.subtitle=element_text(size=12),
      axis.text.x=element_text(face="bold",size=13),
      axis.title.y=element_text(size=12),
      legend.position="right",
      legend.title=element_text(face="bold"),
      legend.text=element_text(size=10),
      plot.margin=margin(12,20,12,20)
    )

  ggsave(
    file.path(outdir,paste0("POPULATION_SANKEY_",y,"_CANONICAL.png")),
    p,width=15,height=9,dpi=300
  )

  ggsave(
    file.path(outdir,paste0("POPULATION_SANKEY_",y,"_CANONICAL.pdf")),
    p,width=15,height=9
  )

  cat("Completed:",y,
      "| transitions:",nrow(d),
      "| displayed:",n_keep,
      "| Other:",round(100*other_population/total_population,2),"%\n")
}

cat("\n============================================\n")
cat("CANONICAL POPULATION SANKEYS COMPLETE\n")
cat("============================================\n")


