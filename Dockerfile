FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
LABEL org.opencontainers.image.authors="vistalba"
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get upgrade -qqy && apt-get install -qqy --no-install-recommends podget perl coreutils vim curl openssh-client locales ca-certificates wget && sed -i "s/^# *de_CH.UTF-8 UTF-8/de_CH.UTF-8 UTF-8/" /etc/locale.gen && locale-gen && apt-get autoremove -y && apt-get autoremove -y --purge && apt-get autoclean -y && rm -rf /var/cache/apt /var/cache/debconf/* /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/log/*

ENV LANG=de_CH.UTF-8
ENV LANGUAGE=de_CH:de
ENV LC_ALL=de_CH.UTF-8

ENTRYPOINT ["/usr/bin/podget"]
