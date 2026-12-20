FROM alpine:3.25.1 AS assets

WORKDIR /app

COPY frontend/index.html .
COPY frontend/styles.css .

# RUN sed -i -e '/<footer class="site-footer">/d' -e '#<script src="script.js"></script>#d' index.html

FROM httpd:2.4.72 AS base

FROM base AS test

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    vim \
    curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=assets /app/ /usr/local/apache2/htdocs/

FROM base AS prod

COPY --from=assets /app/ /usr/local/apache2/htdocs/

RUN chown -R 33:33 /usr/local/apache2/

USER 33