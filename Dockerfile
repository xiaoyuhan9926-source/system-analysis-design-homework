FROM docker.m.daocloud.io/library/node:20-alpine
WORKDIR /app
COPY package.json ./
RUN npm config set registry https://registry.npmmirror.com && npm install --omit=dev
COPY server.js ./
RUN mkdir -p /app/data
EXPOSE 3000
CMD ["node", "server.js"]
