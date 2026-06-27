# Program to read a web comic from webtoons.com  
# Adapting this code from the code previously used for mangakakalot before that site shut down
# Developed to rip the Dungeon Crawler Carl webcomic.
# First Story starts at:
# https://www.webtoons.com/en/fantasy/dungeon-crawler-carl/episode-1/viewer?title_no=8177&episode_no=1
#
# Comic URLs have the same structure, differing only with the chapter number.
# This code starts at the first page of a comic 
# and then crawls through it page by page to identify 
# the link to the next page, then the comic images.
#
# After getting the code to read through a webtoon from the first page and 
# identify the urls of the image files, I find that actually downloading 
# the images runs into '403 Forbidden' errors.  So this one is a bust
#
# March 2026

library(rvest)
library(dplyr)
library(xml2)
library(stringr)

url<- "https://www.webtoons.com/en/fantasy/dungeon-crawler-carl/episode-1/viewer?title_no=8177&episode_no=1"
#https://www.webtoons.com/en/fantasy/dungeon-crawler-carl/episode-2/viewer?title_no=8177&episode_no=2
#https://www.webtoons.com/en/fantasy/dungeon-crawler-carl/episode-30/viewer?title_no=8177&episode_no=30

rip_url <- function(url){
  chapter=str_split(url,"=")[[1]][3]
  webpage <- read_html(url)
  images <- data.frame()
  image_xml <- xml_attrs(html_nodes(webpage,'._images'))
  for (i in seq(1,999)){
    try({
      image <- as.character(image_xml[[i]][6])
      images <- rbind(images,data.frame(chapter,i,image,stringsAsFactors = F))
    },silent=TRUE)
  }
  
  results = images
  #  results = data.frame(url,next_url,image,image_name,stringsAsFactors = F)
  return(results)
}

# In previous program this was a function. Ignore this for now.
toonrip <- function(filename,base_url,title){
  PROJECT_DIR <- "c:/R/Webrip/Webtoons"
  FILE_DIR    <- paste0(PROJECT_DIR,"/",filename)
  dir.create(FILE_DIR, showWarnings = FALSE)  # Create directory if it doesn't exist
  
  url <- paste0(base_url,"episide-1/viewer?title_no=",title,"&episode_no=1")
  
  # Read the existing data frame if it exists
  if (file.exists(paste0(PROJECT_DIR,"/",filename,".RData"))){
    load(paste0(PROJECT_DIR,"/",filename,".RData"))
  } else {
    df <- rip_url(url)  # Save the first page
  }
  
  continue=TRUE
  
  # Continue until no more rows added
  episode=1
  while (continue==TRUE){
    rows = nrow(df)
    episode <- episode+1
    tryCatch({
      url <- paste0(base_url,"episide-",episode,"/viewer?title_no=",title,"&episode_no=",episode)
      if (nchar(url)>0){
        print(paste("Web Comic",filename,"Episode",episode,"Looking up page",url))
        df <- rbind(df,rip_url(url))
        df <- unique(df)
        save(df,file=paste0(PROJECT_DIR,"/",filename,".RData"))
        if (nrow(df)==rows) continue <- FALSE
      } else continue <- FALSE
    })
  }
  
  df <- unique(df)
  save(df,file=paste0(PROJECT_DIR,"/",filename,".RData"))
  
  # Copy the images
  #Download the Images
#  for (i in 1:nrow(df)){
    for (i in 1:10){
      if (file.exists(paste0(FILE_DIR,"/",df$chapter[i],"-",str_pad(df$i[i],3,pad="0"),".jpg"))){
      # print(paste(filename,df$chapter[i],"image #",df$i[i],"already downloaded"))
    } else{
      print(paste("downloading",filename,df$chapter[i],"image #",df$i[i]))
      try({download.file(df$image[i],
                         paste0(FILE_DIR,"/",df$chapter[i],"-",str_pad(df$i[i],3,pad="0"),".jpg"),
                         quiet=TRUE, mode="wb")},silent = FALSE)
    }
  }
  
}

toonrip("dungeon-crawler-carl","https://www.webtoons.com/en/fantasy/dungeon-crawler-carl/",8177)
