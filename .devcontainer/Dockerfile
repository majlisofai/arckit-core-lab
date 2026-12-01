# ArcKit Core Lab DevContainer
# Based on Alpine with Python, uv, git, and build tools
# Used for GitHub Codespaces - services run as processes, not Docker

FROM alpine:3.20

# Install base tools
RUN apk add --no-cache \
    python3 \
    py3-pip \
    py3-uv \
    git \
    bash \
    curl \
    procps \
    build-base \
    linux-headers \
    openssl-dev \
    libffi-dev

# Copy and install Python dependencies
COPY requirements.txt /tmp/requirements.txt
RUN uv pip install --system --no-cache -r /tmp/requirements.txt

# Set working directory
WORKDIR /workspace

# Default command
CMD ["bash"]