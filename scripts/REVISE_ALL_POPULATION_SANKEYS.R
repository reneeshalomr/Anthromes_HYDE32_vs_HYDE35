library(dplyr)
library(ggplot2)
library(ggalluvial)

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
indir <- file.path(root,"FINAL_FOR_ERLE","POPULATION_ANALYSIS","SANKEYS")
outdir <- indir

anthrome_colors <- c(
"Urban"="#A80000","Mixed settlements"="#FF0000","Rice villages"="#0070FF",
"Irrigated villages"="#00A9E6","Rainfed villages"="#A900E6",
"Pastoral villages"="#FF73DF","Residential irrigated croplands"="#00FFC5",
"Residential rainfed croplands"="#E6E600","Populated croplands"="#FFFF73",
"Remote croplands"="#FFFFBE","Residential rangelands"="#E69800",
"Populated rangelands"="#FFD37F","Remote rangelands"="#FFEBAF",
"Residential woodlands"="#38A800","Populated woodlands"="#A5F57A",
"Remote woodlands"="#D3FFB2","Inhabited drylands"="#D9BD75",
"Wild woodlands"="#DAF2EA","Wild drylands"="#E1E1E1","Ice"="#FAFFFF"
)

years <- c("8000BC","1000AD","1890AD")

for(y in years){

  d <- read.csv(
    file.path(indir,paste0("POPULATION_SANKEY_",y,"_DATA.csv")),
    stringsAsFactors=FALSE
  )

  d$old_name <- as.character(d$old_name)
  d$new_name <- as.character(d$new_name)

  d <- d %>% arrange(desc(population))

  other_row <- d %>% filter(old_name=="Other")
  top <- d %>% filter(old_name!="Other")

  other_population <- if(nrow(other_row)>0) other_row$population[1] else 0
  total_population <- sum(d$population)

  p <- ggplot(
    d,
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
      values=anthrome_colors,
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
    file.path(outdir,paste0("POPULATION_SANKEY_",y,"_REVISED.png")),
    p,width=15,height=9,dpi=300
  )

  ggsave(
    file.path(outdir,paste0("POPULATION_SANKEY_",y,"_REVISED.pdf")),
    p,width=15,height=9
  )

  cat("\nCompleted:",y,"\n")
}

cat("\n============================================\n")
cat("ALL REMAINING POPULATION SANKEYS COMPLETE\n")
cat("============================================\n")
