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

# Bake build/verify scripts directly into the image so the entrypoint never
# depends on host mount permissions or Windows/Git Bash path translation quirks
COPY scripts/ /opt/dart-builder/scripts/
RUN sed -i 's/\r$//' /opt/dart-builder/scripts/*.sh && \
    chmod +x /opt/dart-builder/scripts/*.sh

WORKDIR /work

ENTRYPOINT ["bash", "/opt/dart-builder/scripts/build_models.sh"]
