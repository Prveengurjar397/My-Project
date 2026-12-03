FROM node:20-alpine

WORKDIR /app

# Copy dependency files first to leverage Docker layer cache
COPY package*.json ./
RUN npm install

# Copy application source code last
COPY . .

EXPOSE 3000

CMD ["npm", "start"]
