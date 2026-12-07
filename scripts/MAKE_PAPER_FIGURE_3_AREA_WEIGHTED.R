library(dplyr)
library(readr)
library(ggplot2)
library(ggalluvial)
library(scales)

root <- "C:/Users/renee/OneDrive/Pictures/Desktop/Anthromes_Research/Anthromes_2025"
outdir <- file.path(root,"FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURES")
dir.create(outdir,recursive=TRUE,showWarnings=FALSE)

comp <- read.csv(file.path(root,"test_results/hyde32_vs_hyde35_2017_comparison.csv"))
dgg <- readRDS(file.path(root,"test_results/hyde35_2017AD_dgg.rds"))

x <- comp %>%
  inner_join(dgg %>% select(ANL12_ID,land_area),by="ANL12_ID") %>%
  filter(changed == TRUE) %>%
  mutate(
    old=as.character(original_2017),
    new=as.character(anthrome)
  )

trans <- x %>%
  group_by(old,new) %>%
  summarise(
    cells=n(),
    area_km2=sum(land_area,na.rm=TRUE),
    .groups="drop"
  ) %>%
  arrange(desc(area_km2)) %>%
  mutate(
    pct=100*area_km2/sum(area_km2),
    cumulative=cumsum(pct)
  )

cutoff <- which(trans$cumulative >= 75)[1]
shown <- trans[1:cutoff,]
other <- trans[(cutoff+1):nrow(trans),]

if(nrow(other)>0){
  other_row <- data.frame(
    old="Other",new="Other",
    cells=sum(other$cells),
    area_km2=sum(other$area_km2),
    pct=sum(other$pct),
    cumulative=100
  )
  plotdata <- bind_rows(shown,other_row)
} else {
  plotdata <- shown
}

plotdata <- plotdata %>%
  mutate(
    old_label=case_when(
      old=="Other"~"Other",
      TRUE~old
    ),
    new_label=case_when(
      new=="Other"~"Other",
      TRUE~new
    ),
    label=paste0(
      old," \u2192 ",new,
      "  ",format(round(area_km2),big.mark=",",scientific=FALSE),
      " km\u00b2\n(",
      format(cells,scientific=TRUE,digits=3),
      " DGG cells)"
    )
  )

names_map <- c(
"11"="Urban","12"="Mixed settlements",
"21"="Rice villages","22"="Irrigated villages","23"="Rainfed villages",
"24"="Pastoral villages",
"31"="Residential irrigated croplands","32"="Residential rainfed croplands",
"33"="Populated croplands","34"="Remote croplands",
"41"="Residential rangelands","42"="Populated rangelands",
"43"="Remote rangelands",
"51"="Residential woodlands","52"="Populated woodlands",
"53"="Remote woodlands",
"54"="Inhabited drylands",
"61"="Wild woodlands","62"="Wild drylands","63"="Ice",
"Other"="Other"
)

plotdata <- plotdata %>%
  mutate(
    old_name=names_map[old],
    new_name=names_map[new],
    transition=paste0(old_name," \u2192 ",new_name)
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

write.csv(trans,file.path(root,"FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURE_3_TRANSITIONS_ALL_2017_AREA_WEIGHTED.csv"),row.names=FALSE)
write.csv(plotdata,file.path(root,"FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURE_3_TRANSITIONS_DISPLAYED_2017_AREA_WEIGHTED.csv"),row.names=FALSE)

summary <- data.frame(
 total_changed_cells=sum(trans$cells),
 total_changed_area_km2=sum(trans$area_km2),
 transition_types=nrow(trans),
 displayed_transition_types=cutoff,
 displayed_area_percent=sum(shown$pct),
 other_area_percent=ifelse(nrow(other)>0,sum(other$pct),0),
 other_cells=ifelse(nrow(other)>0,sum(other$cells),0)
)
write.csv(summary,file.path(root,"FINAL_FOR_ERLE/PAPER_PACKAGE/FIGURE_3_AREA_WEIGHTED_SUMMARY.csv"),row.names=FALSE)

flow <- plotdata %>%
  mutate(
    alluvium=row_number(),
    old_name=factor(old_name,levels=unique(old_name)),
    new_name=factor(new_name,levels=unique(new_name))
  )

p <- ggplot(flow,
  aes(axis1=old_name,axis2=new_name,y=area_km2)) +
  geom_alluvium(aes(fill=old_name),width=0.22,alpha=0.85) +
  geom_stratum(aes(fill=after_stat(stratum)),width=0.22,color="grey25") +
  geom_text(stat="stratum",aes(label=after_stat(stratum)),size=3.1) +
  scale_x_discrete(limits=c("HYDE 3.2","HYDE 3.5"),expand=c(.12,.12)) +
  scale_fill_manual(values=colors,drop=FALSE) +
  scale_y_continuous(labels=label_number(big.mark=",")) +
  labs(
    title="Major Anthrome reassignment pathways in 2017",
    subtitle=paste0(
      "Transitions accounting for ",round(sum(shown$pct),1),
      "% of changed land area; Other = ",
      round(ifelse(nrow(other)>0,sum(other$pct),0),1),"%"
    ),
    x=NULL,y="Changed land area (km\u00b2)",fill="Anthrome"
  ) +
  theme_minimal(base_size=12) +
  theme(
    legend.position="none",
    panel.grid.minor=element_blank(),
    axis.text.x=element_text(size=12,face="bold"),
    plot.title=element_text(face="bold",size=15),
    plot.subtitle=element_text(size=11)
  )

ggsave(file.path(outdir,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.png"),p,width=14,height=10,dpi=300)
ggsave(file.path(outdir,"FIGURE_3_2017_HYDE32_HYDE35_TRANSITIONS.pdf"),p,width=14,height=10)

cat("\n===== FIGURE 3 COMPLETE =====\n")
print(summary)
cat("\nDisplayed transitions:\n")
print(plotdata %>% select(old_name,new_name,area_km2,cells,pct))