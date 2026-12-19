import { defineDocsConfig } from '@blackwork/docs'
import { DocsLink, LATEST_RELEASE_URL } from './src/components/docs-link'
import { HomePreview } from './src/components/home-preview'
import { DocsFooterSlot } from './src/components/site-footer'
import { TemplatePlayground } from './src/components/template-playground'

const REPO_URL = 'https://github.com/chengpeiquan/hoigung'
const RELEASES_URL = `${REPO_URL}/releases`

export const docsConfig = defineDocsConfig({
  site: {
    title: 'Hoigung',
    description:
      'Hoigung (开工, "start work" in Cantonese) — a macOS menu bar app to launch Codex chats in the right Git worktree with task context prefilled.',
    url: 'https://hoigung.chengpeiquan.com',
  },
  home: {
    badge: {
      src: '/icon.png',
      alt: 'Hoigung',
    },
    eyebrow: {
      en: 'macOS 26+ · MIT Open Source',
      zh: 'macOS 26+ · MIT 开源',
    },
    title: {
      en: 'Launch Codex drafts\nin the right worktree.',
      zh: '打开正确的工作树，\n在 Codex 中一键开工。',
    },
    description: {
      en: 'Hoigung (开工, "start work" in Cantonese) sits in your macOS menu bar and opens a fresh Codex draft with your Git worktree and context links prefilled.',
      zh: 'Hoigung（开工）常驻 macOS 菜单栏，点击任务卡片即可校验分支并在 Codex 中预填工作树与上下文链接，随时开始新对话。',
    },
    primaryAction: {
      href: LATEST_RELEASE_URL,
      label: {
        en: 'Download for macOS',
        zh: '下载 macOS 版',
      },
    },
    secondaryAction: {
      href: '/guide',
      label: {
        en: 'Read the Guide',
        zh: '查看使用指南',
      },
    },
    highlights: [
      {
        href: '/guide/first-card',
        title: {
          en: 'One card per task',
          zh: '一张卡片对应一个任务',
        },
        description: {
          en: 'Bind a local Git worktree, branch check, and optional context links in one entry.',
          zh: '将本地 Git 工作树、分支校验和可选上下文链接绑在一起。',
        },
      },
      {
        href: '/guide/workspaces',
        title: {
          en: 'Main repo or direct diff',
          zh: '主仓库复用或直开 Diff',
        },
        description: {
          en: 'Open the main repository to group related chats, or open the worktree directly to review its diff.',
          zh: '默认在主仓库打开以归类对话，也可切换为直接打开工作树目录看 Diff。',
        },
      },
      {
        href: '/guide/templates',
        title: {
          en: 'Custom prompt templates',
          zh: '自定义开场白模板',
        },
        description: {
          en: 'Insert worktree, branch, path, and URL variables with live preview. Drafts stay unsent.',
          zh: '支持插入工作树、分支、路径与链接变量并实时预览，草稿不会自动发送。',
        },
      },
      {
        href: '/guide/workspaces#open-in-your-code-editor',
        title: {
          en: 'Per-repo code editor',
          zh: '按仓库切换代码编辑器',
        },
        description: {
          en: 'Open any worktree in VS Code, Cursor, Zed, Xcode, or any app with global, group, and repo overrides.',
          zh: '支持全局、分组、仓库三级编辑器覆盖，自动识别 VS Code、Cursor、Zed、Xcode 等。',
        },
      },
    ],
  },
  theme: {
    defaultTheme: 'dark',
    appearance: 'glass',
    nav: [
      {
        href: '/guide',
        label: { en: 'Guide', zh: '指南' },
      },
      {
        href: RELEASES_URL,
        label: { en: 'Changelog', zh: '更新日志' },
      },
    ],
    socialLinks: [
      {
        type: 'github',
        link: REPO_URL,
        label: 'GitHub',
      },
    ],
  },
  mdx: {
    components: {
      TemplatePlayground,
    },
  },
  slots: {
    link: DocsLink,
    footer: DocsFooterSlot,
    homePreview: HomePreview,
  },
})
