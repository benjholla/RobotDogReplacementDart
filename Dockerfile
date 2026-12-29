# Reproducible CAD build environment for Tueesn Robot Dog Replacement Dart
# Produces Bambu-ready .3mf and compact Binary .stl files from cad/robot_dog_dart.scad
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/tmp \
    XDG_CACHE_HOME=/tmp/.cache \
    MPLCONFIGDIR=/tmp/.matplotlib

RUN apt-get update -qq && \
    apt-get install -y --no-install-recommends \
        openscad \
        fonts-liberation \
        fontconfig \
        python3 \
        python3-numpy \
        python3-matplotlib \
        python3-pil && \
    fc-cache -f && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /work

# Invoke via bash so execute-bit differences on Windows volume mounts never fail
ENTRYPOINT ["bash", "/work/scripts/build_models.sh"]
