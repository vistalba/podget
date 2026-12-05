FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0
LABEL org.opencontainers.image.authors="vistalba"
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get upgrade -qqy && apt-get install -qqy --no-install-recommends podget perl coreutils vim curl openssh-client locales ca-certificates wget && sed -i "s/^# *de_CH.UTF-8 UTF-8/de_CH.UTF-8 UTF-8/" /etc/locale.gen && locale-gen && apt-get autoremove -y && apt-get autoremove -y --purge && apt-get autoclean -y && rm -rf /var/cache/apt /var/cache/debconf/* /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/log/*

ENV LANG=de_CH.UTF-8
ENV LANGUAGE=de_CH:de
ENV LC_ALL=de_CH.UTF-8

ENTRYPOINT ["/usr/bin/podget"]
