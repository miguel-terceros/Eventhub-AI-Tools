FROM node:20-bookworm-slim

WORKDIR /app

# Copied before the tests so that editing a test does not reinstall anything
COPY package.json package-lock.json ./
RUN npm ci --ignore-scripts

# All browsers (Chromium, Firefox, WebKit) plus their OS libraries. Uses the
# Playwright version from package-lock.json, so the two can never get out of sync.
# ca-certificates: missing from the slim image, and WebKit rejects HTTPS without it.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
  && npx playwright install --with-deps \
  && rm -rf /var/lib/apt/lists/*

COPY playwright.config.ts ./
COPY tests/ ./tests/

# Never try to open the HTML report in a browser inside the container
ENV PLAYWRIGHT_HTML_OPEN=never

# ENTRYPOINT + CMD: arguments after the service name go to `playwright test`
ENTRYPOINT ["npx", "playwright", "test"]
CMD ["--reporter=list,html"]
