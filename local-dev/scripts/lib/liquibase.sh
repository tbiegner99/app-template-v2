#!/usr/bin/env bash
# liquibase.sh — runs Liquibase `update` against the local database via Docker.
#
# As of 5.0, the official image no longer bundles JDBC drivers — they're
# installed on demand via the Liquibase Package Manager (lpm) instead. We
# install the postgresql driver into a named volume (`__SLUG__-liquibase-lib`,
# mounted at /liquibase/lib, Docker creates it automatically) before every
# run, so it only needs to be fetched from the network once. `lpm add` exits
# 1 when the package is already installed, so that first command's exit
# status is intentionally not checked — only the final `liquibase update`
# result matters.
#
# Requires: __SLUG_UPPER___REPO_ROOT, DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS set by env.sh

___SLUG_UPPER___LIQUIBASE_IMAGE="liquibase/liquibase:5.0.4"

___SLUG___run_liquibase_update() {
  docker run --rm \
    --network host \
    -v "$__SLUG_UPPER___REPO_ROOT/database:/liquibase/changelog" \
    -v __SLUG__-liquibase-lib:/liquibase/lib \
    --entrypoint sh \
    "$___SLUG_UPPER___LIQUIBASE_IMAGE" \
    -c "lpm add postgresql --global >/dev/null 2>&1; liquibase \
      --url='jdbc:postgresql://$DB_HOST:$DB_PORT/$DB_NAME' \
      --username='$DB_USER' \
      --password='$DB_PASS' \
      --search-path=/liquibase/changelog \
      --changelog-file=changelog-master.xml \
      update"
}
