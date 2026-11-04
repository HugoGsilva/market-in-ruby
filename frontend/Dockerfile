# Build stage
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm install

# Copy source files
COPY . .

# Baked into the Vite bundle at build time
ARG VITE_API_URL=http://127.0.0.1:3000
ENV VITE_API_URL=$VITE_API_URL

# Build the app
RUN npm run build

# Production stage
FROM nginx:alpine

# Template is rendered on startup so API_UPSTREAM can point at the API service
COPY nginx.conf /etc/nginx/templates/default.conf.template
ENV API_UPSTREAM=market-api-zpvghg

# Copy built assets from builder stage
COPY --from=builder /app/dist /usr/share/nginx/html

# Expose port
EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
