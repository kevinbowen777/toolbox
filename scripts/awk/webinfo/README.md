# webinfo_pipeline.sh

The Bash script `webinfo_pipeline.sh` calls `webinfo.awk`, reads a csv file of website URLs, make a series of API calls, and outputs a csv of website information. Finally, the results are formatted using a call to `csview`.

## Dependencies

- csview - <https://github.com/wfxr/csview>
- htmlq - <https://github.com/mgdm/htmlq>
- jq - <https://jqlang.org/>

## Application flow

 We need to follow these steps to achieve the output:

1. Read a list of websites from `websites.csv` file.
   Format of `websites.csv` file:

```text
     Website
     https://www.xfce.org
     https://www.hachyderm.io
     ...
```

2. Check the website status by looking at the HTTP code.
3. Retrieve the website's title by parsing the `<title>` tag.
4. Get the website's content type by reading the Content-Type header.
5. Find the website's IP address.
6. Use the IP address from step 5 to determine the geo location.
7. Use the geo location from step 6 to find the phone code for that area.

## Usage

 `./webinfo_pipeline.sh`

### Under the hood

This script issues the following commands to generate its output:
 `webinfo.awk websites.csv > webinfo.csv`
 `csview -n -s rounded webinfo.csv`

The `csview` command can be modified direct its output to a file:
 `csview -n -P -s rounded webinfo.csv > webinfo_results.txt`
Note the use of the `-P` flag to disable the pager. This will produce a more
legible text file.

## Screenshot

![webinfo_pipeline results](images/webinfo_results.png)

---

### Contributions

At this time, this project is not accepting pull-requests. You are free to fork
this repository and modify as you see fit.

---

### Reporting Bugs

   Visit the [Issues page](https://github.com/kevinbowen777/toolbox/issues)
      to view currently open bug reports or open a new issue.
