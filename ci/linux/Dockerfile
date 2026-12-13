# Build image of the Linux job (self-hosted runners `zshot-ci`): Ubuntu 24.04,
# Qt 6 from the distribution, linuxdeploy for the AppImage, clang-format 11
# (the version the style check pins). The workflow tags the image with the
# hash of this file and rebuilds it when the file changes.
FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y --no-install-recommends \
      build-essential cmake ninja-build git ca-certificates curl file \
      dpkg-dev fakeroot ccache python3-pip \
      qt6-base-dev qt6-tools-dev qt6-tools-dev-tools libqt6svg6-dev \
      qt6-l10n-tools qt6-wayland libgl-dev libxkbcommon-dev \
      appstream desktop-file-utils hicolor-icon-theme \
 && rm -rf /var/lib/apt/lists/*

RUN pip3 install --break-system-packages --no-cache-dir clang-format==11.1.0.2

# linuxdeploy + Qt plugin (run with APPIMAGE_EXTRACT_AND_RUN=1: no FUSE needed)
RUN cd /usr/local/bin \
 && for t in linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage \
             linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-x86_64.AppImage \
             linuxdeploy-plugin-appimage/releases/download/continuous/linuxdeploy-plugin-appimage-x86_64.AppImage; do \
      curl -fsSLO "https://github.com/linuxdeploy/$t"; \
    done \
 && chmod a+x linuxdeploy*.AppImage

ENV APPIMAGE_EXTRACT_AND_RUN=1 \
    CCACHE_DIR=/ccache \
    CCACHE_MAXSIZE=1500M
