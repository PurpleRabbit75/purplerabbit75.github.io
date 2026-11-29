#!/bin/bash

# Generate the new tree file. 
#   Links start from directory /
#   the output file is written to ../sitemap.html
#   --noreport means do not list the number of files and directories present
#   --hintro gives the path to the HTML file to be included before the tree dump
#   --houtro is the same, but for the end of the outputted file
#   .. specifies that the target directory of the scan is one level up (since we're in /maintenance)
tree -H / -o ../sitemap.html --noreport --hintro=sitemap_header.html --houtro=sitemap_footer.html ..