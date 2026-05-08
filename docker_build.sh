#!/bin/bash
# Rebuilds the Docker image on the current machine.
# Must be run on a Linux/amd64 server — do NOT run on Apple Silicon Mac.
# The image is built on top of hotcoke77/neuroimaging_py311_update:latest,
# adding bc and dc which are required by the preprocessing pipeline scripts.

docker image build \
    --build-arg USER_ID=$(id -u) \
    --build-arg GROUP_ID=$(id -g) \
    --build-arg U=${USER} \
    -t hotcoke77/neuroimaging_py311_update:latest \
    -f neuroimaging_py311_update.Dockerfile \
    .
