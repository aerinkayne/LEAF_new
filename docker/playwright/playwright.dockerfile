FROM node:24-slim
WORKDIR /usr/app/leaf

# Install the committed dependency versions, including the matching Playwright version.
COPY LEAF-Automated-Tests/end2end/package.json LEAF-Automated-Tests/end2end/package-lock.json ./

RUN npm ci

# Install Playwright browsers
RUN npx playwright install --with-deps

# Command
CMD ["node", "main.js"]