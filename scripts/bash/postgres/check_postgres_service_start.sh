#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: check_postgres_service_start.sh
# Description:
#        Starts PostgreSQL service if not already running.
#        Used as a cron job prior to database backups being run
#
# Source : http://www.github.com/kevinbowen777/toolbox.git
#
# Created: 20261031
# Dependencies:
#    bash
#
# ========================================================================== #

SERVICENAME="postgresql"

systemctl is-active --quiet $SERVICENAME
STATUS=$? # return value is 0 if running

if [[ "$STATUS" -ne "0" ]]; then
        echo "Service '$SERVICENAME' is not curently running... Starting now..."
        /usr/sbin/service $SERVICENAME start
fi
