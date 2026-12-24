# Debian's own Ruby packages lag well behind upstream, so take Ruby from the
# official image. Keep RUBY_VERSION in sync with .ruby-version, which Cloudflare
# Pages reads, and keep both images on the same Debian release.
ARG RUBY_VERSION=4.0.10
FROM ruby:${RUBY_VERSION}-trixie AS ruby

FROM node:26-trixie

ARG TZ
ENV TZ="$TZ"
ENV LANG="en_US.UTF-8"
ENV LC_ALL="en_US.UTF-8"


ARG CLAUDE_CODE_VERSION=latest

# Install basic development tools and iptables/ipset
RUN apt-get update && apt-get install -y --no-install-recommends \
  aggregate \
  dnsutils \
  emacs \
  fzf \
  gh \
  git \
  gnupg2 \
  iproute2 \
  ipset \
  iptables \
  jq \
  less \
  man-db \
  nano \
  procps \
  sudo \
  tmux \
  unzip \
  vim \
  zsh \
  locales-all \
  && apt-get clean && rm -rf /var/lib/apt/lists/*


# Install project dependencies: Python, image processing, and gem build tools
RUN apt-get update && apt-get install -y --no-install-recommends \
  build-essential \
  imagemagick \
  libffi-dev \
  libyaml-dev \
  python-is-python3 \
  python3 \
  python3-yaml \
  zlib1g-dev \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# Ruby, including its bundled Bundler
COPY --from=ruby /usr/local/ /usr/local/
RUN ldconfig && ruby --version && bundle --version

# Gem install path writable by the node user
ENV BUNDLE_PATH=/home/node/.bundle

# Ensure default node user has access to /usr/local/share
RUN mkdir -p /usr/local/share/npm-global && \
  chown -R node:node /usr/local/share

ARG USERNAME=node

# Persist bash history.
RUN SNIPPET="export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
  && mkdir /commandhistory \
  && touch /commandhistory/.bash_history \
  && chown -R $USERNAME /commandhistory

# Set `DEVCONTAINER` environment variable to help with orientation
ENV DEVCONTAINER=true

# Create workspace and config directories and set permissions
RUN mkdir -p /workspace /home/node/.claude && \
  chown -R node:node /workspace /home/node/.claude

WORKDIR /workspace

ARG GIT_DELTA_VERSION=0.25.0
RUN ARCH=$(dpkg --print-architecture) && \
  wget "https://github.com/dandavison/delta/releases/download/${GIT_DELTA_VERSION}/git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb" && \
  sudo dpkg -i "git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb" && \
  rm "git-delta_${GIT_DELTA_VERSION}_${ARCH}.deb"

# Set up non-root user
USER node

# Install global packages
ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
ENV PATH=$PATH:/usr/local/share/npm-global/bin

# Set the default shell to zsh rather than sh
ENV SHELL=/bin/zsh

# Set the default editor and visual
ENV EDITOR=emacs
ENV VISUAL=emacs

# Default powerline10k theme
ARG ZSH_IN_DOCKER_VERSION=1.2.1
RUN sh -c "$(wget -O- https://github.com/deluan/zsh-in-docker/releases/download/v${ZSH_IN_DOCKER_VERSION}/zsh-in-docker.sh)" -- \
  -p git \
  -p fzf \
  -a "source /usr/share/doc/fzf/examples/key-bindings.zsh" \
  -a "source /usr/share/doc/fzf/examples/completion.zsh" \
  -a "export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
  -x

# Install Claude
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}


# Copy and set up firewall script
COPY init-firewall.sh /usr/local/bin/
USER root
RUN chmod +x /usr/local/bin/init-firewall.sh && \
  echo "node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh" > /etc/sudoers.d/node-firewall && \
  chmod 0440 /etc/sudoers.d/node-firewall
USER node
