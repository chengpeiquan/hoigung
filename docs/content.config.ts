import type { DocsContentConfig } from '@blackwork/docs'

export const docsContentConfig = {
  root: 'src/contents',
  defaultLocale: 'en',
  locales: {
    en: { code: 'en', lang: 'en-US', label: 'English' },
    zh: { code: 'zh', lang: 'zh-CN', label: '简体中文' },
  },
  sections: {
    guide: {
      layout: 'docs',
      label: { en: 'Guide', zh: '使用指南' },
      sidebar: [
        {
          type: 'group',
          label: { en: 'Getting Started', zh: '新手入门' },
          items: [
            {
              type: 'item',
              href: '/guide',
              label: { en: 'Installation', zh: '安装指南' },
            },
            {
              type: 'item',
              href: '/guide/first-card',
              label: { en: 'First Card', zh: '创建卡片' },
            },
          ],
        },
        {
          type: 'group',
          label: { en: 'Daily Workflow', zh: '日常工作流' },
          items: [
            {
              type: 'item',
              href: '/guide/context-workflow',
              label: { en: 'Context Workflow', zh: '上下文工作流' },
            },
            {
              type: 'item',
              href: '/guide/workspaces',
              label: { en: 'Workspaces & Editors', zh: '工作区与编辑器' },
            },
            {
              type: 'item',
              href: '/guide/templates',
              label: { en: 'Prompt Templates', zh: '开场白模板' },
            },
          ],
        },
        {
          type: 'group',
          label: { en: 'Background', zh: '了解更多' },
          items: [
            {
              type: 'item',
              href: '/guide/comparison',
              label: { en: 'When to Use', zh: '适用场景与对比' },
            },
          ],
        },
      ],
    },
  },
} satisfies DocsContentConfig
