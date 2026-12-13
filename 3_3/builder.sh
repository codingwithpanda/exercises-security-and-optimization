#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <github-repo> <dockerhub-repo>" >&2
  exit 1
fi

GITHUB_REPO="$1"
DOCKERHUB_REPO="$2"

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

git clone "https://github.com/${GITHUB_REPO}.git" "$TMP_DIR"
cd "$TMP_DIR"
docker build -t "$DOCKERHUB_REPO" .

if [ -n "${DOCKER_USER:-}" ] && [ -n "${DOCKER_PWD:-}" ]; then
  echo "$DOCKER_PWD" | docker login -u "$DOCKER_USER" --password-stdin
fi

docker push "$DOCKERHUB_REPO"
