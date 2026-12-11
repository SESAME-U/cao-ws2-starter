FROM mcr.microsoft.com/devcontainers/universal:2

RUN for source in /etc/apt/sources.list.d/*; do \
      if [ -f "$source" ] && grep -q 'dl.yarnpkg.com' "$source"; then \
        rm "$source"; \
      fi; \
    done
