FROM dockershelf/python:3.12
LABEL maintainer="Luis Alejandro Martínez Faneyth <luis@luisalejandro.org>"

ARG UID=1000
ARG GID=1000

RUN apt-get update && apt-get install -y --no-install-recommends \
    sudo git make gcc python3-dev pkg-config libyaml-dev libxml2-dev libxslt1-dev \
    && rm -rf /var/lib/apt/lists/*

ADD requirements.txt requirements-dev.txt /root/
RUN pip3 install -r /root/requirements.txt -r /root/requirements-dev.txt
RUN rm -rf /root/requirements.txt /root/requirements-dev.txt

RUN EXISTUSER=$(getent passwd | awk -F':' '$3 == '$UID' {print $1}') && \
    [ -n "${EXISTUSER}" ] && deluser ${EXISTUSER} || true

RUN EXISTGROUP=$(getent group | awk -F':' '$3 == '$GID' {print $1}') && \
    [ -n "${EXISTGROUP}" ] && delgroup ${EXISTGROUP} || true

RUN groupadd -g "${GID}" spices || true
RUN useradd -u "${UID}" -g "${GID}" -ms /bin/bash spices
RUN echo "spices ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/spices

USER spices

RUN mkdir -p \
    /home/spices/app \
    /home/spices/.cache/pip

WORKDIR /home/spices/app

CMD ["tail", "-f", "/dev/null"]
