library(tidyverse)

a <- read_csv("data/HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv",
              show_col_types=FALSE)

time_order <- a %>%
  distinct(year) %>%
  mutate(
    year_num = if_else(
      str_detect(year,"BC"),
      -as.numeric(str_remove(year,"BC")),
      if_else(year=="0AD",1,as.numeric(str_remove(year,"AD")))
    )
  ) %>%
  arrange(year_num) %>%
  pull(year)

a <- a %>%
  group_by(year,class_name) %>%
  summarise(area_km2=sum(area_km2),.groups="drop") %>%
  group_by(year) %>%
  mutate(percent=area_km2/sum(area_km2)) %>%
  ungroup() %>%
  mutate(x=match(year,time_order))

p <- read_csv("data/HYDE35_POPULATION_CURVE.csv",show_col_types=FALSE) %>%
  distinct(year,.keep_all=TRUE) %>%
  mutate(x=match(year,time_order))

cols <- c(
"Urban"="#C51B7D","Mixed settlements"="#DE77AE","Rice villages"="#F1B6DA",
"Irrigated villages"="#FDE0EF","Rainfed villages"="#E6F5D0",
"Pastoral villages"="#B8E186","Residential irrigated croplands"="#7FBC41",
"Residential rainfed croplands"="#4D9221","Populated croplands"="#276419",
"Remote croplands"="#00441B","Residential rangelands"="#DFC27D",
"Populated rangelands"="#C9945A","Remote rangelands"="#8C510A",
"Residential woodlands"="#80CDC1","Populated woodlands"="#35978F",
"Remote woodlands"="#01665E","Inhabited drylands"="#F6E8C3",
"Wild woodlands"="#5AB4AC","Wild drylands"="#D8B365","Ice"="#F5F5F5"
)

label_years <- c("10000BC","5000BC","0AD","1000AD","2000AD")
label_x <- match(label_years,time_order)

fig <- ggplot(a,aes(x=x,y=percent,fill=class_name)) +
  geom_area(linewidth=0) +
  geom_line(
    data=p,
    aes(x=x,y=pop_percent),
    inherit.aes=FALSE,
    color="darkred",
    linewidth=0.9
  ) +
  scale_fill_manual(values=cols) +
  scale_y_continuous(
    labels=scales::percent_format(accuracy=1),
    expand=c(0,0)
  ) +
  scale_x_continuous(
    breaks=label_x,
    labels=c("10000 BCE","5000 BCE","1 CE","1000 CE","2000 CE"),
    expand=c(0.01,0.01)
  ) +
  labs(
    x="Year",
    y="Percent of global land surface",
    fill="Anthrome"
  ) +
  theme_classic() +
  theme(
    axis.text.x=element_text(size=11,angle=45,hjust=1),
    legend.position="right"
  )

ggsave(
  "figures/Figure_1_Global_UPDATED_2025_FINAL.png",
  fig,
  width=14,
  height=7,
  dpi=600
)

cat("FINAL FIGURE 1 COMPLETE\n")

