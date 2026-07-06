# Web Vulnerability Scanner

A Python-based web vulnerability scanner with crawler integration. This project fixes the TypeError.

## Fix Applied

Error: TypeError: vulnerability_scan() takes 1 positional argument but 2 were given

Root Cause: crawler.py was calling vulnerability_scan(all_urls_list, domain) but the function only accepted one parameter.

Solution: Modified vulnerability_scan() to accept both urls (List[str]) and domain (str) parameters.

## Files

- detectors.py - Vulnerability scanning logic (SQLi, XSS, Open Redirect, Path Traversal, Security Headers)
- crawler.py - Web crawler that discovers URLs and passes them to the scanner

## Usage

pip install requests beautifulsoup4
python crawler.py

## Requirements

- Python 3.7+
- requests
- beautifulsoup4
