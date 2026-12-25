# Use official Node.js image
FROM node:22

# Set working directory
WORKDIR /app

# Copy package files
COPY --chown=node:node package*.json ./

# Install dependencies
RUN npm install

# Copy application code
COPY --chown=node:node . .

# Run as non-root user
USER node

# Start application
CMD ["npm", "start"]