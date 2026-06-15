#!/usr/bin/env awk

# ------------------------------------------------------------------------ #
# author: Kevin Bowen <kevin.bowen@gmail.com>
# name: webinfo.awk
# description: Input a csv file of website URLs, make a series of API calls, and
#           output a csv containing a website's:
#           URL,
#           Status,
#           Title,
#           ContentType,
#           IP,
#           City,
#           Country,
#           PhoneCode
#
# updated: 20260609
# created: 20240905
# repository : http://www.github.com/kevinbowen777/toolbox.git
# original source: https://web.archive.org/web/20240917122044/https://0t1.me/blog/2024/09/01/practical-awk/
# dependencies:
#   csview - https://github.com/wfxr/csview
#   curl - https://curl.se/
#   dig - found in the bind9-dnsutils package on Debian
#   htmlq - https://github.com/mgdm/htmlq
#   jq - https://jqlang.org/
#
#
# This script executes the following steps to achieve its output:
#
#  1. Read list of websites from `websites.csv` file.
#       Format of `websites.csv` file:
#
#       Website
#       https://www.hachyderm.io
#       https://www.xfce.org
#       ...
#
#  2. Check the website status by looking at the HTTP code.
#  3. Retrieve the website's title by parsing the <title> tag.
#  4. Get the website's content type by reading the Content-Type header.
#  5. Find the website's IP address.
#  6. Use the IP address from step 5 to determine the geo location.
#  7. Use the geo location from step 6 to find the phone code for that area.
#
#  usage:
#     webinfo.awk websites.csv > webinfo.csv
#     csview -s ascii2 webinfo.csv
# The csview command can be modified direct its output to a file:
#    csview -n -P -s rounded webinfo.csv > webinfo_results.txt`
# Note the use of the `-P` flag to disable the pager. This will produce a more
# legible text file.
# ------------------------------------------------------------------------ #

# Set field separators and print header
BEGIN {
    FS = ","
    OFS = ""
    print "Website,Status,Title,ContentType,IP,City,Country,PhoneCode"
}

# Clean up input addresses - remove www from the URL.
function normalize_url(website) {
    sub(/www./, "", website)
    return website
}

function get_website_status(website) {
    command = "curl -s -w '%{http_code}' -L '" website "' -o /dev/null"
    command | getline status_code
    close (command)

    if (status_code == "200") {
        return "OK"
    }
    return "ERR"
}

function fetch_website_title(website) {
    command = "curl -s -L '" website "' | htmlq title -t"
    if ((command | getline title) > 0) {
        gsub(/,/, " ", title)
    } else {
        title = "couldn't fetch it"
    }
    close(command)

    return title
}

function fetch_website_content_type(website) {
    command = "curl -s -L -I '" website "' | grep -i '^Content-Type: ' | cut -d' ' -f2"
    if ((command | getline content_type) > 0) {
        sub(/;/, "", content_type)
    }
    close(command)

    return content_type
}

function find_website_ip(website) {
    sub(/http(s)?:\/\//, "", website) # remove website's prefix
    command = "dig +short '" website "'"
    if ((command | getline ip) == 0) {
        ip = "-"
    }
    close(command)

    return ip
}

function find_ip_location(ip_address) {
    command = "curl -s http://ip-api.com/json/'" ip_address "' | jq -r '.city + \",\" + .country'"
    if ((command | getline location) == 0) {
        location = "unknown"
    }
    close(command)

    return location
}

function find_location_phone_code(country) {
    if (country == "United States") {
        country = "usa"
    }
    command = "curl -s 'https://www.countrycode.org/" tolower(country) "' | htmlq 'h2.text-center' -t"
    if ((command | getline phone_code) == 0) {
        phone_code = "unknown"
    }
    close(command)

    return phone_code
}

{
    # Ignore the header line.
    if (NR == 1) {
        next
    }

    Origin = normalize_url($1)
    Status = get_website_status(Origin)
    Title = fetch_website_title(Origin)
    Content_type = fetch_website_content_type(Origin)
    IP = find_website_ip(Origin)
    Location = find_ip_location(IP)
    split(Location, Location_parts, ",")
    Phone_code = find_location_phone_code(Location_parts[2])

    print Origin, ",", Status, ",", Title, ",", Content_type, ",", IP, ",", Location, ",", Phone_code
}
