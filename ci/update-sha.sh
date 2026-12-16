#!/usr/bin/env bash

set -eou pipefail

DEP=$1
OLD_VERSION=$2
NEW_VERSION=$3
NEW_DIGEST=$4
URL=""
ARG=""
DOCKERFILES=()
README=""

# Function to update the Dockerfile(s) ARG SHA256 value
update_dockerfile_sha() {
  local URL="$1"
  local ARG="$2"
  local DOCKERFILES=("${@:3}")
  local SHA
  SHA=$(curl -fsSL "$URL" | shasum -a 256 | awk '{print $1}')

  if [[ "$OSTYPE" == "darwin"* ]]; then
    sed -i '' 's|^ARG '"$ARG"'=.*|ARG '"$ARG"'="'"$SHA"'"|g' "${DOCKERFILES[@]}"
  else
    sed -i 's|^ARG '"$ARG"'=.*|ARG '"$ARG"'="'"$SHA"'"|g' "${DOCKERFILES[@]}"
  fi
}

update_readme() {
  local README="$1"
  local OLD_VERSION="$2"
  local NEW_VERSION="$3"
  # update the README to specify the new version
  if [ "$README" != "" ]; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
      sed -i '' "s/${OLD_VERSION}\.$/${NEW_VERSION}\./" "$README"
    else
      sed -i "s/${OLD_VERSION}\.$/${NEW_VERSION}\./" "$README"
    fi
  fi
}

echo "Updating SHA for $DEP@$NEW_VERSION"

if [ "$DEP" = "alpaca" ] ; then
  URL="https://github.com/islandora/alpaca/archive/refs/tags/${NEW_VERSION}.tar.gz"
  ARG=ALPACA_SHA256
  DOCKERFILES=("images/alpaca/Dockerfile")

elif [ "$DEP" = "apache-tomcat" ]; then
  URL="https://downloads.apache.org/tomcat/tomcat-11/v$NEW_VERSION/bin/apache-tomcat-$NEW_VERSION.tar.gz"
  ARG="TOMCAT_FILE_SHA256"
  DOCKERFILES=("images/tomcat/Dockerfile")
  README="images/tomcat/README.md"

elif [ "$DEP" = "apache-activemq" ]; then
  URL="https://downloads.apache.org/activemq/$NEW_VERSION/apache-activemq-$NEW_VERSION-bin.tar.gz"
  ARG="ACTIVEMQ_FILE_SHA256"
  DOCKERFILES=("images/activemq/Dockerfile")
  README="images/activemq/README.md"

elif [ "$DEP" = "apache-solr" ]; then
  URL="https://downloads.apache.org/solr/solr/$NEW_VERSION/solr-$NEW_VERSION.tgz"
  ARG="SOLR_FILE_SHA256"
  DOCKERFILES=("images/solr/Dockerfile")
  README="images/solr/README.md"

elif [ "$DEP" = "custom-composer" ]; then
  URL="https://getcomposer.org/download/${NEW_VERSION}/composer.phar"
  ARG="COMPOSER_SHA256"
  DOCKERFILES=("images/nginx/Dockerfile")

elif [ "$DEP" = "solr-ocrhighlighting" ]; then
  URL=https://github.com/dbmdz/solr-ocrhighlighting/releases/download/${NEW_VERSION}/solr-ocrhighlighting-${NEW_VERSION}.jar
  ARG="OCRHIGHLIGHT_FILE_SHA256"
  DOCKERFILES=("images/solr/Dockerfile")

elif [ "$DEP" = "fcrepo" ]; then
  URL="https://github.com/fcrepo/fcrepo/releases/download/fcrepo-${NEW_VERSION}/fcrepo-webapp-${NEW_VERSION}.war"
  ARG="FCREPO_SHA256"
  DOCKERFILES=("images/fcrepo/Dockerfile")
  README="images/fcrepo/README.md"

elif [ "$DEP" = "islandora-syn" ]; then
  URL="https://github.com/Islandora/Syn/releases/download/v${NEW_VERSION}/islandora-syn-${NEW_VERSION}-all.jar"
  ARG="SYN_SHA256"
  DOCKERFILES=("images/fcrepo/Dockerfile")

elif [ "$DEP" = "fcrepo-import-export" ]; then
  URL="https://github.com/fcrepo-exts/fcrepo-import-export/releases/download/fcrepo-import-export-${NEW_VERSION}/fcrepo-import-export-${NEW_VERSION}.jar"
  ARG="IMPORT_EXPORT_SHA256"
  DOCKERFILES=("images/fcrepo/Dockerfile")

elif [ "$DEP" = "fcrepo-upgrade-utils" ]; then
  URL="https://github.com/fcrepo-exts/fcrepo-upgrade-utils/releases/download/fcrepo-upgrade-utils-${NEW_VERSION}/fcrepo-upgrade-utils-${NEW_VERSION}.jar"
  ARG="UPGRADE_UTILS_SHA256"
  DOCKERFILES=("images/fcrepo/Dockerfile")

elif [ "$DEP" = "cantaloupe" ]; then
  URL="https://github.com/cantaloupe-project/cantaloupe/releases/download/v${NEW_VERSION}/cantaloupe-${NEW_VERSION}.zip"
  ARG="CANTALOUPE_SHA256"
  DOCKERFILES=("images/cantaloupe/Dockerfile")
  README="images/cantaloupe/README.md"

elif [ "$DEP" = "crayfish" ]; then
  URL="https://github.com/Islandora/Crayfish/archive/refs/tags/${NEW_VERSION}.tar.gz"
  ARG="CRAYFISH_SHA256"
  DOCKERFILES=("images/milliner/Dockerfile")

elif [ "$DEP" = "grok" ]; then
  URL="https://github.com/GrokImageCompression/grok/archive/refs/tags/${NEW_VERSION}.zip"
  ARG="GROK_SHA256"
  DOCKERFILES=("images/cantaloupe/Dockerfile")

elif [ "$DEP" = "cli11" ]; then
  URL="https://github.com/CLIUtils/CLI11/archive/refs/tags/${NEW_VERSION}.zip"
  ARG="CLI11_SHA256"
  DOCKERFILES=("images/cantaloupe/Dockerfile")

elif [ "$DEP" = "fits-servlet" ]; then
  URL="https://github.com/harvard-lts/FITSservlet/releases/download/${NEW_VERSION}/fits-service-${NEW_VERSION}.war"
  ARG="FITSSERVLET_SHA256"
  DOCKERFILES=("images/fits/Dockerfile")

elif [ "$DEP" = "fits" ]; then
  URL="https://github.com/harvard-lts/fits/releases/download/${NEW_VERSION}/fits-${NEW_VERSION}.zip"
  ARG="FITS_SHA256"
  DOCKERFILES=("images/fits/Dockerfile")
  README="images/fits/README.md"

elif [ "$DEP" = "apache-log4j" ]; then
  URL="https://archive.apache.org/dist/logging/log4j/${NEW_VERSION}/apache-log4j-${NEW_VERSION}-bin.zip"
  ARG="LOG4J_FILE_SHA256"
  DOCKERFILES=("images/fits/Dockerfile")

elif [ "$DEP" = "islandora-starter-site" ]; then
  URL=https://github.com/Islandora-Devops/islandora-starter-site/archive/${NEW_DIGEST}.tar.gz
  ARG="SHA256"
  DOCKERFILES=("images/test/Dockerfile")

elif [ "$DEP" = "handle" ]; then
  URL="https://handle.net/hnr-source/handle-${NEW_VERSION}-distribution.tar.gz"
  ARG=HANDLE_FILE_SHA256
  DOCKERFILES=("images/handle/Dockerfile")

elif [ "$DEP" = "jdbc-mysql" ]; then
  URL="https://dev.mysql.com/get/Downloads/Connector-J/mysql-connector-j-${NEW_VERSION}.tar.gz"
  ARG=MYSQL_DRIVER_FILE_SHA256
  DOCKERFILES=("images/handle/Dockerfile")

elif [ "$DEP" = "jdbc-postgres" ]; then
  URL="https://jdbc.postgresql.org/download/postgresql-${NEW_VERSION}.jar"
  ARG=POSTGRES_DRIVER_FILE_SHA256
  DOCKERFILES=("images/handle/Dockerfile")

elif [ "$DEP" = "mergepdf" ]; then
  VERSION="${NEW_VERSION#v}"
  BASE_URL="https://github.com/lehigh-university-libraries/mergepdf/releases/download/v${VERSION}"
  # Publish the pair only after both release archives are available.
  DOCKERFILE="images/mergepdf/Dockerfile"
  TMP_FILE=$(mktemp)
  trap 'rm -f "$TMP_FILE"' EXIT
  cp "$DOCKERFILE" "$TMP_FILE"
  for arch in amd64 arm64; do
    URL="${BASE_URL}/mergepdf_${VERSION}_linux_${arch}.tar.gz"
    update_dockerfile_sha "$URL" "MERGEPDF_${arch^^}_SHA256" "$TMP_FILE"
  done
  cat "$TMP_FILE" > "$DOCKERFILE"
  exit 0

elif [ "$DEP" = "scyllaridae" ] ; then
  URL="https://github.com/islandora/scyllaridae/archive/refs/tags/${NEW_VERSION}.tar.gz"
  ARG=SCYLLARIDAE_SHA256
  DOCKERFILES=("images/scyllaridae/Dockerfile")
  README="images/scyllaridae/README.md"

elif [ "$DEP" = "transkribus-process" ]; then
  URL="https://github.com/ulsdevteam/transkribus-process/archive/refs/tags/v${NEW_VERSION}.tar.gz"
  ARG="TRANSKRIBUS_PROCESS_SHA256"
  DOCKERFILES=("transkribus/Dockerfile")
  README="images/transkribus/README.md"

elif [ "$DEP" = "whisper.cpp" ] ; then
  URL="https://github.com/ggml-org/whisper.cpp/archive/refs/tags/${NEW_VERSION}.tar.gz"
  ARG=WHISPER_SHA256
  DOCKERFILES=("images/transcriber/Dockerfile")

elif [ "$DEP" = "s6-overlay" ]; then
  BASE_URL="https://github.com/just-containers/s6-overlay/releases/download/v${NEW_VERSION}"
  declare -A URLS_AND_ARGS=(
    ["S6_OVERLAY_NOARCH_SHA256"]="$BASE_URL/s6-overlay-noarch.tar.xz"
    ["S6_OVERLAY_SYMLINKS_ARCH_SHA256"]="$BASE_URL/s6-overlay-symlinks-arch.tar.xz"
    ["S6_OVERLAY_SYMLINKS_NOARCH_SHA256"]="$BASE_URL/s6-overlay-symlinks-noarch.tar.xz"
    ["S6_OVERLAY_AMD64_SHA256"]="$BASE_URL/s6-overlay-x86_64.tar.xz"
    ["S6_OVERLAY_ARM64_SHA256"]="$BASE_URL/s6-overlay-aarch64.tar.xz"
  )

  for ARG in "${!URLS_AND_ARGS[@]}"; do
    URL="${URLS_AND_ARGS[$ARG]}"
    update_dockerfile_sha "$URL" "$ARG" "images/base/Dockerfile"
  done

  exit 0
else
  echo "DEP not found"
  exit 0
fi

update_dockerfile_sha "$URL" "$ARG" "${DOCKERFILES[@]}"
update_readme "$README" "$OLD_VERSION" "$NEW_VERSION"
