FROM debian:jessie@sha256:c97c52dd1fc0a75628ae46bee296f1f6abf16767a02c5430e4aa2db376c172a2

RUN printf '%s\n' 'deb http://archive.debian.org/debian jessie main' \
        'deb http://archive.debian.org/debian-security jessie/updates main' > /etc/apt/sources.list \
    && apt-get -o Acquire::Check-Valid-Until=false -o Acquire::GzipIndexes=false update \
    && cd /var/lib/apt/lists \
    && printf '%s\n' \
        '30e2b7e3f7e10b76942bb00f1e065ad533271f9a6df8aef1828467d3314fbe9f  archive.debian.org_debian_dists_jessie_main_binary-armel_Packages' \
        'e50ee6628dc27cc78685a2741dcf0529bac64dfb6a53b321e8e91f79f9223f1d  archive.debian.org_debian-security_dists_jessie_updates_main_binary-armel_Packages' \
        | sha256sum -c - \
    && apt-get install --allow-unauthenticated --no-install-recommends -y \
        build-essential cmake gettext pkg-config libfontconfig1-dev libxcb1-dev \
        libxcb-util0-dev libxcb-image0-dev libxcb-keysyms1-dev libxcb-randr0-dev \
        libxcb-shm0-dev zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*
