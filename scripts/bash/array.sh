#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: array.sh
# Description:
#        Example of setting up a counter and iterating through bash array
#        values.
#
# Source : http://www.github.com/kevinbowen777/toolbox.git
# Last modified: 20260801
# Dependencies:
#    bash >= 4.0.0
#
# ========================================================================== #

# declare an array variable
declare -a dwarves=("Doc" "Grumpy" "Happy" "Sleepy" "Bashful" "Sneezy" "Dopey")

# get length of an array
length=${#dwarves[@]}

# use C style for loop syntax to read all values and indexes
for (( i=0; i<length; i++ ));
do
  printf "Current index %d with value %s\n" $i "${dwarves[$i]}"
done
