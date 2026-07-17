# Generate and install SSL certificates for local Nginx web server

Create root certificate and website certificates, optionally install em for preinstalled Nginx.
Useful for local web development.

## Prerequisites

- Nginx systemwide installed (like `apt install nginx` etc...)
- Make

## Installation

- Copy [cfg/sites.ext.dist](cfg/sites.ext.dist) to `cfg/sites.ext`

## Generate root certificate

```sh
make rootCA
```

It creates `out/rootCA.key` and `out/rootCA.pem` files.
In next you wish to import it to local browsers or distribute across users of your domain, so keep it somewhere
because running `make rootCA` again will recreates it without asking.

The root certificate will be used next two ways:

- a certificates will created based onto it,
- you will import it into browsers (systemwide or directly into browsers, it depends).

## Generate website certificates first time

- Modify `alt_names` section in `cfg/sites.ext` like this:

  ```txt
  [alt_names]
  ...
  DNS.2 = your-domain.local
  ...
  ```

- Generate website certificates:

  ```sh
  make certs
  ```

- Install rootCA systemwide (`/usr/local/share/ca-certificates/local-root-ca.crt`), nginx certificates (`/etc/ssl/private/nginx-selfsigned.key` and `/etc/ssl/certs/nginx-selfsigned.crt`) and nssdb (`~/.pki/nssdb`):

  ```sh
  make install
  ```

- (optional) Manually import `out/rootCA.pem` into your browser.

## Generate certificate for one more site

- Modify `alt_names` section in `cfg/sites.ext`, for example:

  ```txt
  [alt_names]
  ...
  DNS.2 = your-domain.local
  DNS.3 = another-one.local
  ...

  ```

- ```sh
  make certs
  ```

Now modify `/etc/ssl/private/nginx-selfsigned.key` and `/etc/ssl/certs/nginx-selfsigned.crt` with command:

- ```sh
  make install_sites
  ```

## Credits

Inspired by:

- <https://deliciousbrains.com/ssl-certificate-authority-for-local-https-development/>
- <https://stackoverflow.com/questions/7580508/getting-chrome-to-accept-a-self-signed-localhost-certificate/43666288#43666288>
