# Copyright 2022 Ben Woodward. All rights reserved.
# Use of this source code is governed by a GPL style
# license that can be found in the LICENSE file.
HUGO_VERSION=0.85.0

# Reproducible archive: fixed file order, owners and timestamps.
TAR_FLAGS = --sort=name --owner=0 --group=0 --numeric-owner --mtime='@0' --format=gnu

all: dev

# Build public/ from clean with Hugo $(HUGO_VERSION) and package it as
# dist/site.tar.gz, with its checksum. CI runs this; a v* tag releases it.
.PHONY: package
package:
	@hugo version | grep -q "v$(HUGO_VERSION)" || { echo "want Hugo $(HUGO_VERSION), have: $$(hugo version)"; exit 1; }
	rm -rf public dist
	hugo
	mkdir -p dist
	tar $(TAR_FLAGS) -C public -cf - . | gzip -n > dist/site.tar.gz
	cd dist && sha256sum site.tar.gz > site.tar.gz.sha256 && cat site.tar.gz.sha256

.PHONY: dev
dev:
	open http://localhost:1313
	hugo server
