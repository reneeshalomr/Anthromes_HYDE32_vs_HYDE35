library(tidyverse)

data_file <- "../UPDATED_2025/data/HYDE35_HISTORICAL_ANTHROME_AREA_TIMECOURSES_LONG.csv"
pop_file <- "../UPDATED_2025/data/HYDE35_POPULATION_CURVE.csv"
out_dir <- "figures"
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

anthrome_colors <- c(
  "Urban"="#A80000","Mixed settlements"="#FF0000","Rice villages"="#0070FF","Irrigated villages"="#00A9E6",
  "Rainfed villages"="#A900E6","Pastoral villages"="#FF73DF","Residential irrigated croplands"="#00FFC5",
  "Residential rainfed croplands"="#E6E600","Populated croplands"="#FFFF73","Remote croplands"="#FFFFBE",
  "Residential rangelands"="#E69800","Populated rangelands"="#FFD37F","Remote rangelands"="#FFEBAF",
  "Residential woodlands"="#38A800","Populated woodlands"="#A5F57A","Remote woodlands"="#D3FFB2",
  "Inhabited drylands"="#D9BD75","Wild woodlands"="#DAF2EA","Wild drylands"="#E1E1E1","Ice"="#FAFFFF"
)

time_steps <- c(paste0(seq(10000,1000,-1000),"BC"), paste0(seq(0,1600,100),"AD"),
                paste0(seq(1700,2010,10),"AD"), "2017AD")
millennia <- c(paste0(seq(10000,1000,-1000),"BC"), "0AD")
centuries <- paste0(seq(100,1700,100),"AD")
decades <- c(paste0(seq(1710,2010,10),"AD"), "2017AD")

x <- read_csv(data_file, show_col_types = FALSE) %>%
  distinct(year, anthrome, .keep_all = TRUE) %>%
  mutate(year=as.character(year), class=class_name,
         percent_land_area=area_km2/sum(area_km2,na.rm=TRUE),
         time_step=factor(year,levels=time_steps),
         period=case_when(year %in% millennia~"Millennia",
                          year %in% centuries~"Centuries",
                          year %in% decades~"Decades",
                          TRUE~NA_character_)) %>%
  filter(!is.na(period), class!="Ice")

pop <- read_csv(pop_file, show_col_types = FALSE) %>%
  distinct(year,.keep_all=TRUE) %>%
  mutate(year=factor(as.character(year),levels=time_steps)) %>%
  filter(!is.na(year))

p <- ggplot(x,aes(time_step,percent_land_area)) +
  geom_col(aes(fill=class,color=class),position="fill",width=.8,linewidth=.1) +
  geom_hline(yintercept=.5,linetype=2,color="black",alpha=.25) +
  geom_line(data=pop,aes(x=year,y=pop_percent,group=1),color="darkred",linewidth=.8) +
  scale_fill_manual(values=anthrome_colors,name="Anthrome") +
  scale_color_manual(values=anthrome_colors,name="Anthrome") +
  facet_grid(~period,scales="free_x",space="free") +
  theme_classic() +
  scale_y_continuous(expand=c(.01,.01),labels=scales::percent_format(accuracy=1),n.breaks=3) +
  scale_x_discrete(breaks=c("8000BC","0AD","800AD","1700AD","1800AD","1900AD","2000AD"),
                   labels=c("8000 BCE","1 CE","800 CE","1700 CE","1800 CE","1900 CE","2000 CE")) +
  labs(x="Year",y="Percent land area") +
  theme(legend.position="none",strip.text.x=element_text(hjust=0),
        panel.spacing.x=unit(.1,"lines"),strip.background=element_blank(),
        axis.line.y=element_blank(),axis.text=element_text(size=rel(.7)),
        panel.border=element_rect(colour="grey20",fill=NA,linewidth=1))

ggsave(file.path(out_dir,"Figure_1_Global_UPDATED_2025_NICK_STYLE.png"),
       p,width=9,height=3.5,dpi=600,bg="white")
cat("Figure 1 complete.\n")
