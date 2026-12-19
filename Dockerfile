FROM ghcr.io/openai/codex-universal:latest
RUN bash -lc 'nvm use 20 && npm install -g @openai/codex'
