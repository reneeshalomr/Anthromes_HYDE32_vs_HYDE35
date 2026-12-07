library(dplyr)
library(ggplot2)
library(ggalluvial)
library(scales)

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
outdir <- file.path(root,"FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES/HISTORICAL_SANKEYS")
dir.create(outdir,recursive=TRUE,showWarnings=FALSE)

trans <- read.csv(
  file.path(root,"test_results/full_historical_comparison/ALL_75_transitions.csv"),
  stringsAsFactors=FALSE
)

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
"Wild drylands"="#E1E1E1","Ice"="#FAFFFF","Other"="#BDBDBD"
)

years <- c("10000BC","1000AD","1890AD","2017AD")

for(yr in years){

  cat("\n===== ",yr," =====\n")

  y <- trans %>%
    filter(year==yr) %>%
    mutate(
      cells=as.numeric(cells),
      old_id=as.character(old_anthrome),
      new_id=as.character(new_anthrome)
    ) %>%
    arrange(desc(cells)) %>%
    mutate(
      pct=100*cells/sum(cells),
      cumulative=cumsum(pct)
    )

  cutoff <- which(y$cumulative >= 75)[1]

  shown <- y[1:cutoff,]
  other <- if(cutoff < nrow(y)) y[(cutoff+1):nrow(y),] else y[0,]

  # Convert everything to names before combining.
  shown_plot <- shown %>%
    transmute(
      old_name=unname(names_map[old_id]),
      new_name=unname(names_map[new_id]),
      cells=cells
    )

  if(nrow(other)>0){
    other_row <- data.frame(
      old_name="Other",
      new_name="Other",
      cells=sum(other$cells),
      stringsAsFactors=FALSE
    )
    plotdata <- bind_rows(shown_plot,other_row)
  } else {
    plotdata <- shown_plot
  }

  plotdata$old_name <- as.character(plotdata$old_name)
  plotdata$new_name <- as.character(plotdata$new_name)

  plotdata <- plotdata %>%
    mutate(
      old_name=factor(old_name,levels=unique(c(shown_plot$old_name,"Other"))),
      new_name=factor(new_name,levels=unique(c(shown_plot$new_name,"Other")))
    )

  p <- ggplot(
    plotdata,
    aes(axis1=old_name,axis2=new_name,y=cells)
  ) +
    geom_alluvium(aes(fill=old_name),width=.24,alpha=.85) +
    geom_stratum(aes(fill=after_stat(stratum)),
                 width=.24,color="grey25") +
    geom_text(
      stat="stratum",
      aes(label=after_stat(stratum)),
      size=3
    ) +
    scale_fill_manual(values=colors,drop=FALSE) +
    scale_x_discrete(
      limits=c("HYDE 3.2","HYDE 3.5"),
      expand=c(.15,.15)
    ) +
    scale_y_continuous(labels=label_number(big.mark=",")) +
    labs(
      title=paste0("Major Anthrome reassignment pathways: ",yr),
      subtitle=paste0(
        "Transitions accounting for ",
        round(sum(shown$cells)/sum(y$cells)*100,1),
        "% of differing DGG cells; Other = ",
        round(ifelse(nrow(other)>0,sum(other$cells)/sum(y$cells)*100,0),1),
        "%"
      ),
      x=NULL,
      y="Differing DGG cells"
    ) +
    theme_minimal(base_size=12) +
    theme(
      legend.position="none",
      panel.grid.minor=element_blank(),
      axis.text.x=element_text(size=12,face="bold"),
      plot.title=element_text(face="bold",size=15)
    )

  ggsave(
    file.path(outdir,paste0("SANKEY_",yr,".png")),
    p,width=14,height=10,dpi=300
  )

  ggsave(
    file.path(outdir,paste0("SANKEY_",yr,".pdf")),
    p,width=14,height=10
  )

  cat(
    "Difference cells:",sum(y$cells),
    "\nTransition types:",nrow(y),
    "\nDisplayed:",cutoff,
    "\nOther:",
    round(ifelse(nrow(other)>0,sum(other$cells)/sum(y$cells)*100,0),2),
    "%\n"
  )
}