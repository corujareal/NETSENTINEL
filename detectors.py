import requests
from urllib.parse import urlparse
from typing import List, Dict

def vulnerability_scan(urls, domain):
    results = {
        'sql_injection': [],
        'xss': [],
        'open_redirects': [],
        'path_traversal': [],
        'misconfigurations': []
    }

    for url in urls:
        try:
            parsed = urlparse(url)
            if parsed.netloc != domain and not url.startswith(domain):
                continue

            sql_payloads = ["' OR '1'='1", "' OR 1=1 --", '" OR 1=1 --']
            for payload in sql_payloads:
                test_url = f"{url}?test={payload}"
                response = requests.get(test_url, timeout=5, allow_redirects=False)
                if "error in your SQL syntax" in response.text.lower() or "syntax error" in response.text.lower():
                    results['sql_injection'].append({
                        'url': url,
                        'vulnerability': 'SQL Injection',
                        'payload': payload,
                        'evidence': response.text[:200]
                    })

            xss_payloads = ["<script>alert(1)</script>", "'><script>alert(1)</script>", '" onerror="alert(1)"]
            for payload in xss_payloads:
                test_url = f"{url}?test={payload}"
                response = requests.get(test_url, timeout=5, allow_redirects=False)
                if payload.strip('"') in response.text:
                    results['xss'].append({
                        'url': url,
                        'vulnerability': 'XSS',
                        'payload': payload,
                        'evidence': response.text[:200]
                    })

            redirect_payloads = ["//evil.com", "https://evil.com", "http://evil.com"]
            for payload in redirect_payloads:
                test_url = f"{url}?redirect={payload}"
                response = requests.get(test_url, timeout=5, allow_redirects=False)
                if response.status_code in [301, 302, 307] and payload in response.headers.get('Location', ''):
                    results['open_redirects'].append({
                        'url': url,
                        'vulnerability': 'Open Redirect',
                        'payload': payload,
                        'redirect_to': response.headers.get('Location', '')
                    })

            traversal_payloads = ["../../../../etc/passwd", "..%2F..%2Fetc%2Fpasswd", "....//....//etc/passwd"]
            for payload in traversal_payloads:
                test_url = f"{url}/{payload}"
                response = requests.get(test_url, timeout=5, allow_redirects=False)
                if "root:" in response.text or "bin/" in response.text:
                    results['path_traversal'].append({
                        'url': url,
                        'vulnerability': 'Path Traversal',
                        'payload': payload,
                        'evidence': response.text[:200]
                    })

            response = requests.get(url, timeout=5)
            missing_headers = []
            security_headers = {
                'X-XSS-Protection': '1; mode=block',
                'X-Content-Type-Options': 'nosniff',
                'X-Frame-Options': 'DENY',
                'Content-Security-Policy': 'default-src',
                'Strict-Transport-Security': 'max-age=31536000'
            }
            for header, expected in security_headers.items():
                if header not in response.headers or response.headers[header] != expected:
                    missing_headers.append(header)

            if missing_headers:
                results['misconfigurations'].append({
                    'url': url,
                    'vulnerability': 'Missing Security Headers',
                    'missing': ', '.join(missing_headers)
                })

        except requests.RequestException:
            continue
        except Exception:
            continue

    return results

if __name__ == "__main__":
    test_urls = ["http://example.com/login", "http://example.com/search"]
    test_domain = "example.com"
    scan_results = vulnerability_scan(test_urls, test_domain)
    for vuln_type, findings in scan_results.items():
        if findings:
            print(f"Found {len(findings)} {vuln_type} vulnerabilities:")
            for finding in findings:
                print(f"  - {finding}")
