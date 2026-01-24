

certs: out/sites.crt

rootCA: out/rootCA.pem

out:
	mkdir out

out/rootCA.key: | out
	openssl genrsa -out out/rootCA.key 2048

out/rootCA.pem: out/rootCA.key
	openssl req -x509 -new -sha256 \
	-days 3650 \
	-key out/rootCA.key \
	-subj "/C=CA/ST=None/L=Localhost/O=!!MasterSoftware/CN=!!Senior Localhost Development" \
	-addext "basicConstraints=CA:TRUE" \
	-out out/rootCA.pem

out/sites.key: | out
	openssl genrsa -out out/sites.key 2048

out/sites.csr: out/sites.key
	openssl req -new \
	-key out/sites.key \
	-subj "/C=CA/ST=None/L=Localhost/O=!!MasterSoftware/CN=!!Senior Localhost Development" \
	-out out/sites.csr

# required out/rootCA.pem out/rootCA.key
out/sites.crt: out/sites.csr cfg/sites.ext
	openssl x509 -req -in out/sites.csr \
	-CA out/rootCA.pem \
	-CAkey out/rootCA.key \
	-CAcreateserial \
	-days 365 \
	-sha256 \
	-extfile cfg/sites.ext \
	-extensions ext \
	-out out/sites.crt

.PHONY: install_ca_systemwide
# System CA store
# require rootCA to be ready
install_ca_systemwide:
	sudo cp out/rootCA.pem /usr/local/share/ca-certificates/local-root-ca.crt
	sudo update-ca-certificates

.PHONY: check_ca_systemwide
check_ca_systemwide:
	awk -v cmd='openssl x509 -noout -subject' '/BEGIN/{close(cmd)};{print | cmd}' < /etc/ssl/certs/ca-certificates.crt | grep MasterSoftware

.PHONY: install_sites
# Nginx certificates
install_sites: out/sites.key out/sites.crt
	sudo cp out/sites.key /etc/ssl/private/nginx-selfsigned.key
	sudo cp out/sites.crt /etc/ssl/certs/nginx-selfsigned.crt
	sudo nginx -t
	sudo systemctl restart nginx

.PHONY: install_nssdb
# Chrome/Brave CA store
# require rootCA to be ready
install_nssdb:
	certutil -d sql:$(HOME)/.pki/nssdb -A -t "TC,," -n "localhost-nginx-selfsigned" -i out/rootCA.pem

.PHONY: install
install:
	$(MAKE) install_ca_systemwide --no-print-directory
	$(MAKE) install_nssdb --no-print-directory
	$(MAKE) install_sites --no-print-directory

.PHONY: uninstall
uninstall:
	sudo rm -f /usr/local/share/ca-certificates/local-root-ca.crt
	sudo update-ca-certificates
	sudo rm -f /etc/ssl/private/nginx-selfsigned.key /etc/ssl/certs/nginx-selfsigned.crt
	certutil -d sql:$(HOME)/.pki/nssdb -n "localhost-nginx-selfsigned" -D
	sudo nginx -t
	sudo systemctl restart nginx

.PHONY: clean
clean:
	rm -rf out
