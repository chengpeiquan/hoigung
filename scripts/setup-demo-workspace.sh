#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEMO_DIR="$ROOT_DIR/.demo-workspace"

create_repo() {
  local name="$1"
  shift
  local repo_dir="$DEMO_DIR/$name"

  if [ -d "$repo_dir/.git" ]; then
    echo "Skipping existing repo: $repo_dir"
    return 0
  fi

  mkdir -p "$repo_dir"
  git -C "$repo_dir" init -q -b main
  git -C "$repo_dir" config user.name "Hoigung Demo"
  git -C "$repo_dir" config user.email "demo@hoigung.local"
  printf "# %s\n" "$name" > "$repo_dir/README.md"
  git -C "$repo_dir" add README.md
  git -C "$repo_dir" commit -q -m "chore: init $name"

  mkdir -p "$repo_dir/.worktrees"
  for pair in "$@"; do
    local wt_name="${pair%%:*}"
    local branch="${pair#*:}"
    git -C "$repo_dir" worktree add -q -b "$branch" "$repo_dir/.worktrees/$wt_name" main
  done

  echo "Created demo repo: $repo_dir"
}

write_demo_config() {
  local lang="$1"
  local config_dir="$DEMO_DIR/config-$lang"
  mkdir -p "$config_dir"

  if [ -f "$config_dir/cards.json" ]; then
    echo "Skipping existing config: $config_dir/cards.json"
    return 0
  fi

  if [ "$lang" = "zh" ]; then
    local g_web="Web"
    local g_core="核心"
    local g_mobile="移动端"
    local n1="用户中心改版"
    local n2="音频缓冲优化"
    local n3="OAuth 登录改造"
    local n4="深色主题适配"
    local l_prd="PRD"
    local l_design="设计稿"
    local l_api="接口文档"
  else
    local g_web="Web"
    local g_core="Core"
    local g_mobile="Mobile"
    local n1="User Center Redesign"
    local n2="Audio Buffer Fix"
    local n3="OAuth PKCE Login"
    local n4="Dark Theme Polish"
    local l_prd="PRD"
    local l_design="Figma"
    local l_api="API Docs"
  fi

  cat > "$config_dir/cards.json" <<EOF
{
  "cards": [
    {
      "id": "demo-card-1",
      "name": "$n1",
      "category": "$g_web",
      "path": "$DEMO_DIR/acme-web/.worktrees/user-center",
      "branch": "feat/user-center",
      "projectRoot": "$DEMO_DIR/acme-web",
      "favorite": true,
      "pinnedAt": 790000000,
      "contextLinks": [
        { "id": "link-1", "label": "$l_prd", "url": "https://example.com/prd/user-center" },
        { "id": "link-2", "label": "$l_design", "url": "https://example.com/figma/user-center" },
        { "id": "link-3", "label": "$l_api", "url": "https://example.com/api/user-center" }
      ]
    },
    {
      "id": "demo-card-2",
      "name": "$n2",
      "category": "$g_core",
      "path": "$DEMO_DIR/acme-engine/.worktrees/buffer-fix",
      "branch": "fix/buffer-fix",
      "projectRoot": "$DEMO_DIR/acme-engine",
      "contextLinks": [
        { "id": "link-4", "label": "Issue", "url": "https://example.com/issues/418" }
      ]
    },
    {
      "id": "demo-card-3",
      "name": "$n3",
      "category": "$g_mobile",
      "path": "$DEMO_DIR/acme-ios/.worktrees/oauth-pkce",
      "branch": "feat/oauth-pkce",
      "projectRoot": "$DEMO_DIR/acme-ios",
      "favorite": true,
      "contextLinks": [
        { "id": "link-5", "label": "$l_prd", "url": "https://example.com/prd/oauth-pkce" },
        { "id": "link-6", "label": "$l_api", "url": "https://example.com/api/oauth" }
      ]
    },
    {
      "id": "demo-card-4",
      "name": "$n4",
      "category": "$g_web",
      "path": "$DEMO_DIR/acme-web/.worktrees/dark-theme",
      "branch": "feat/dark-theme",
      "projectRoot": "$DEMO_DIR/acme-web",
      "contextLinks": [
        { "id": "link-7", "label": "$l_design", "url": "https://example.com/figma/dark-theme" }
      ]
    }
  ],
  "repositories": [
    "$DEMO_DIR/acme-web",
    "$DEMO_DIR/acme-engine",
    "$DEMO_DIR/acme-ios"
  ],
  "repositoryGroups": {
    "$DEMO_DIR/acme-web": "$g_web",
    "$DEMO_DIR/acme-engine": "$g_core",
    "$DEMO_DIR/acme-ios": "$g_mobile"
  },
  "groupOrder": [
    "$g_web",
    "$g_core",
    "$g_mobile"
  ]
}
EOF

  echo "Created demo config: $config_dir/cards.json"
}

mkdir -p "$DEMO_DIR"

create_repo "acme-web" \
  "user-center:feat/user-center" \
  "dark-theme:feat/dark-theme"

create_repo "acme-ios" \
  "oauth-pkce:feat/oauth-pkce"

create_repo "acme-engine" \
  "buffer-fix:fix/buffer-fix"

write_demo_config "zh"
write_demo_config "en"

echo ""
echo "Demo workspace ready at: $DEMO_DIR"
echo "Run ./scripts/launch-demo.sh [zh|en] to launch Hoigung in isolated demo mode."
