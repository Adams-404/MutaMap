#!/bin/bash
# Setup script for MutaMap

echo "🧬 Setting up MutaMap dependencies..."

# 1. Install system dependencies (Fedora)
echo "Step 1: Installing system libraries (requires sudo)..."
sudo dnf install -y libcurl-devel openssl-devel libxml2-devel fontconfig-devel harfbuzz-devel fribidi-devel freetype-devel libpng-devel libtiff-devel libjpeg-turbo-devel libuv-devel libsass-devel --nogpgcheck

# 2. Install R packages
echo "Step 2: Installing R packages..."
mkdir -p rlib
R -e '.libPaths("rlib"); install.packages(c("shiny", "shinydashboard", "shinycssloaders", "shinyFeedback", "ggplot2", "plotly", "dplyr"), lib="rlib", repos="https://cloud.r-project.org")'

echo "✅ Setup complete! You can now run the app with:"
echo "R -e \".libPaths('rlib'); shiny::runApp(port=8080, host='0.0.0.0')\""
