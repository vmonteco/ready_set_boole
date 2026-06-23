#!/usr/bin/env bash

IMAGENAME=rsb
# Set to a non-empty value to override default in Dockerfile.
PS1=
DIRNAME=$(dirname "$0")
BUILDARGS=()
[[ -n ${PS1:-} ]] && BUILDARGS+=(--build-arg PS1="${PS1}")

set -x

docker buildx build --network=host ${BUILDARGS[@]} -t "${IMAGENAME}" "${DIRNAME}" \
	&& docker run --rm --volume "${DIRNAME}"/exercises:/app -ti "${IMAGENAME}"
