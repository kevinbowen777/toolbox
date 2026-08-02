#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: docker_clean.sh
# Description:
#   Clean up intermediate docker images
#
# Created: 20221016
# Last modified: 20260801
# Dependencies:
#    bash >= 4.0.0
#    docker
#
# ========================================================================== #

docker image ls | grep none | awk  '{ print $3 }' > results.txt

awk '{cmd="docker rmi " $1; system(cmd)}' results.txt

rm results.txt
