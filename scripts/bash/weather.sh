#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: weather.sh
# Description:
#   Pull weather data from wttr.in
#
# Created: 2018?
# Last modified: 20260801
# Dependencies:
#    bash >= 4.0.0
#    curl
#
# ========================================================================== #

# Thrown into bashrc 
clear
date
curl -s wttr.in/bothell | head -7
