 #  Wallpapers Wide
# This looks like it would be amenable to the same treatment as wallpaperscraft
# but with the advantage that it includes a dual screen resolution (3840x1080)
# Need to write this.
# Sample wallpaper:
# https://wallpaperswide.com/download/mirror_of_the_mountains_lake_reflections-wallpaper-3840x1080.jpg
#
# 26/12/2025 UPDATE to make the common folder ~/pictures/wallpaper
# 27/06/2026 UPDATE web site seemingly no longer allows download.  Getting messages: Remote File Does not Exist
#  - fixed this.  Remote file names had changed.

library(rvest)
library(dplyr)
library(xml2)
library(stringr)
library(tidyr)
library(data.table)

PROJECT_DIR <- "c:/R/Webrip"
#FILE_DIR    <- "d:/pictures/wallpaperswide"
FILE_DIR    <- "d:/pictures/wallpapers"
dir.create(FILE_DIR,showWarnings = FALSE)

# Test URL
url <- 'https://wallpaperswide.com/page/2'
url <- 'https://wallpaperswide.com/1080x2400-wallpapers-r/page/2'
url <- 'https://wallpaperswide.com/3840x1080-wallpapers-r/page/2' # select the resolution wanted
url <- 'https://wallpaperswide.com/2560x1440-wallpapers-r/page/2' 

# Set D/L Resolution
#res <- "1080x2400"   # Oppo a96/ Ulefone Resolution
res <- "3840x1080"   # Dual Screen Resolution
#res <- "2560x1440" # QHD Resolution (new desktop computer - Quad HD)

rip_url <- function(url){
  webpage  <- read_html(url)
  image_list  <- html_nodes(webpage,'.thumb_img')
  thumbs <- xml_attr(image_list,'src')
  return(data.frame(thumbnail=thumbs))
}

#  Get list of image pages from Start to Stop

start <- 1
#stop  <- 10
#stop  <- 192 # Total for A96 
#stop  <- 840 # for dual screen As at 12/12/2025 
#stop  <- 926 # for dual screen As at 27/06/2026
stop  <- 990 # for dual screen As at 01/01/2027
#stop <- 1277 # for res = 3440x1440
#stop <- 4495 # for res = 2560x1440


if (file.exists(paste0(PROJECT_DIR,"/wallpaperswide-",res,".RData"))){
  load(paste0(PROJECT_DIR,"/wallpaperswide-",res,".RData"))  # Load the data file if it exists
} else {
#  wallpaperswide <- rip_url('https://wallpaperswide.com/3840x1080-wallpapers-r/page/1')  # Initialise with  first page
  wallpaperswide <- rip_url(paste0('https://wallpaperswide.com/',res,'-wallpapers-r/page/1'))  # Initialise with  first page
}

cume <- 0

for (i in start:stop){
  before <- nrow(wallpaperswide)
#  url <- paste0('https://wallpaperswide.com/page/',i)
  url <- paste0('https://wallpaperswide.com/',res,'-wallpapers-r/page/',i)
  cat(paste("Ripping page",i,"of",stop,"url",url))
  thumbs <- tryCatch({rip_url(url)},error=function(e){}) 
  wallpaperswide <- rbind(wallpaperswide,thumbs) %>% unique() %>% arrange(thumbnail)
  after <- nrow(wallpaperswide)
  added <- after-before
  cume <- cume+added
  cat(paste(" Added",added,"images, cume",cume,'\n'))
}

save(wallpaperswide,file=paste0(PROJECT_DIR,"/wallpaperswide-",res,".RData"))

# Filter list for the desired resolution? - Do not need this if we extract desired resultion in the first place.

# create image links
links <- wallpaperswide %>% 
  separate(col=thumbnail,
           into = c("var1","var2","var3","var4","image_name"),
           sep="/") %>%
  mutate(image_name=sub('t1',res,image_name),
         link=paste0('https://wallpaperswide.com/download/',image_name) ) %>% 
  select(link)

keywords <- "(moon|earth|space|rocket|star|planet|mars|robot|scifi|frog)"

selected <- subset(links, grepl(pattern= keywords, link))

write.table(selected,paste0(PROJECT_DIR,'/wallpaperswidesubset.txt'),col.names = F, row.names=F, quote=F)

# Download
# Download the files 
for (i in 1:nrow(wallpaperswide)){
  dir.create(paste0(FILE_DIR,"/",res),showWarnings = FALSE)
  thumbnail <- wallpaperswide$thumbnail[i]
  # Get the address for the resolution we want
  thumb_name <- strsplit(thumbnail,'[/]')[[1]][5]
  image_name <- sub('t1',res,thumb_name)
  image_res  <- paste0('https://wallpaperswide.com/download/',sub('t1',paste0("wallpaper-",res),thumb_name))
  
  if (file.exists(paste0(FILE_DIR,"/",res,"/",image_name))){
    print(paste("File",paste0(FILE_DIR,"/",image_name),"Already Exists"))
  } else{
    cat(paste("downloading file",i,"of",nrow(wallpaperswide),image_name))
    tryCatch({download.file(image_res,
                            paste0(FILE_DIR,"/",res,"/",image_name),
                            quiet=TRUE, mode="wb")},error=function(e){cat(' - Remote File Does not Exist')})
    cat('\n')
  }
}

# Purge the Downloaded files for those that are too small

filelist <- list.files(path = paste0(FILE_DIR,"/",res), full.names = TRUE )
summary(file.size(filelist))
hist(file.size(filelist))

smallfiles <- filelist[file.size(filelist) < 120000]
# file.remove(smallfiles)
