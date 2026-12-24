FROM cgr.dev/chainguard/wolfi-base:latest AS builder

ADD . /work
WORKDIR /work

RUN set -eux \
  && apk add --no-cache python-3.14 py3.14-pip py3.14-virtualenv build-base \
  && python3.14 -m virtualenv /opt/virtualenv \
  && /opt/virtualenv/bin/pip install -r requirements.txt \
  && /opt/virtualenv/bin/python -c "import gps"

FROM cgr.dev/chainguard/wolfi-base:latest

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PATH=/opt/virtualenv/bin:${PATH}

RUN set -eux \
  && mkdir -p /work \
  && apk add --no-cache python-3.14 bash

ADD entrypoint.sh /work
ADD gpsd_exporter.py /work

WORKDIR /work

COPY --from=builder /opt/virtualenv /opt/virtualenv

EXPOSE 9015

CMD [ "bash", "/work/entrypoint.sh" ]
