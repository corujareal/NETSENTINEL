from typing import List
from detectors import vulnerability_scan
import requests
from bs4 import BeautifulSoup
from urllib.parse import urljoin, urlparse


def crawl_website(start_url, domain, max_pages=50):
    visited = set()
    queue = [start_url]
    all_urls = []

    while queue and len(all_urls) < max_pages:
        url = queue.pop(0)
        
        if url in visited:
            continue
        
        visited.add(url)
        
        try:
            parsed = urlparse(url)
            if parsed.netloc != domain and not url.startswith(domain):
                continue
            
            response = requests.get(url, timeout=10)
            all_urls.append(url)
            
            soup = BeautifulSoup(response.text, 'html.parser')
            
            for link in soup.find_all('a', href=True):
                href = link['href']
                absolute_url = urljoin(url, href)
                
                link_parsed = urlparse(absolute_url)
                if link_parsed.netloc == domain or absolute_url.startswith(domain):
                    if absolute_url not in visited and absolute_url not in queue:
                        queue.append(absolute_url)
                        
        except Exception:
            continue
    
    return all_urls


def main():
    target_domain = "example.com"
    start_url = f"http://{target_domain}"
    
    print(f"Starting crawl of {target_domain}...")
    all_urls_list = crawl_website(start_url, target_domain, max_pages=20)
    
    print(f"Found {len(all_urls_list)} URLs")
    print("Starting vulnerability scan...")
    
    scan_results = vulnerability_scan(all_urls_list, target_domain)
    
    print("\nScan Results:")
    for vuln_type, findings in scan_results.items():
        if findings:
            print(f"\n[vulnerability_scan] {len(findings)} {vuln_type} vulnerabilities found:")
            for finding in findings:
                print(f"  URL: {finding.get('url', 'N/A')}")
                print(f"  Type: {finding.get('vulnerability', 'N/A')}")
                print(f"  Payload: {finding.get('payload', 'N/A')}")
                print(f"  Evidence: {finding.get('evidence', finding.get('missing', 'N/A'))[:100]}...")
                print("-" * 50)
        else:
            print(f"[vulnerability_scan] No {vuln_type} vulnerabilities found")


if __name__ == "__main__":
    main()
