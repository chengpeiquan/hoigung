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
      en: 'Hoigung',
      zh: 'Hoigung',
    },
    description: {
      en: '“Start work” in Cantonese — a macOS menu bar bridge between Codex and your editor.',
      zh: '粤语「开工」—— 常驻 macOS 菜单栏，连接 Codex 与代码编辑器。',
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
    highlights: [],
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
