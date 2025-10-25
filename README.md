# Generate and install SSL certificates for local Nginx web server

Inspired by:

- <https://deliciousbrains.com/ssl-certificate-authority-for-local-https-development/>
- <https://stackoverflow.com/questions/7580508/getting-chrome-to-accept-a-self-signed-localhost-certificate/43666288#43666288>

## Prerequisites

- Nginx installed

## Create certificates

1. Modify `alt_names` section in [cfg/sites.ext](cfg/sites.ext).
2. `make`
3. `make install`
4. (optional) Import [out/rootCA.pem](out/rootCA.pem) into your browser.
