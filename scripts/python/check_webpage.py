#!/usr/bin/env python

# https://realpython.com/python-sleep/

import time
import urllib.error
import urllib.request


def sleep(timeout, retry=3):
    def sleep_doctor(function):
        def wrapper(*args, **kwargs):
            retries = 0
            while retries < retry:
                try:
                    value = function(*args, **kwargs)
                    if value is None:
                        return
                except:
                    print(f"Sleeping for {timeout} seconds")
                    time.sleep(timeout)
                    retries += 1

        return wrapper

    return sleep_doctor


@sleep(4)
def uptime_bot(url):
    try:
        urllib.request.urlopen(url)  # ruff:ignore[suspicious-url-open-usage]

    except urllib.error.HTTPError as e:
        # Email admin / log
        print(f"HTTPError: {e.code} for {url}")

    except urllib.error.URLError as e:
        # Email admin / log
        print(f"URLError: {e.reason} for {url}")

    else:
        # Website is up
        print(f"{url} is up")


if __name__ == "__main__":
    url = "http://www.xfce.org/"
    uptime_bot(url)
