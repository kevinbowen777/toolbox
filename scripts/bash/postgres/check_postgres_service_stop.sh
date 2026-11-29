#!/usr/bin/env bash

# ========================================================================== #
# Author: Kevin Bowen <kevin.bowen@gmail.com>
# Script Name: check_postgres_service_stop.sh
# Description:
#        Stops PostgreSQL service if it is running.
#        Used as a cron job after databases backups being run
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

if [[ "$STATUS" -eq "0" ]]; then
        echo "Service '$SERVICENAME' is now curently running... Stopping now..."
        /usr/sbin/service $SERVICENAME stop
fi
