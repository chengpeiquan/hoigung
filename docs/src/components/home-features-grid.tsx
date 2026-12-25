interface FeatureCopy {
  readonly eyebrow: string
  readonly title: string
  readonly card: {
    readonly href: string
    readonly title: string
    readonly description: string
    readonly branch: string
    readonly verified: string
    readonly tags: readonly string[]
  }
  readonly workspace: {
    readonly href: string
    readonly title: string
    readonly description: string
    readonly modeMain: string
    readonly modeDiff: string
    readonly modeHint: string
  }
  readonly template: {
    readonly href: string
    readonly title: string
    readonly description: string
    readonly prefix: string
    readonly middle: string
    readonly badge: string
  }
  readonly editor: {
    readonly href: string
    readonly title: string
    readonly description: string
    readonly scope: string
  }
}

const COPY: Readonly<Record<'zh' | 'en', FeatureCopy>> = {
  zh: {
    eyebrow: '核心能力',
    title: '为真实工作流打磨的每一个细节',
    card: {
      href: '/zh/guide/first-card',
      title: '一张卡片对应一个任务',
      description:
        '绑定本地或 SSH 远程 Worktree，支持单卡关联多个本地 Worktree、打开前自动校验分支，并附带上下文链接。',
      branch: 'feat/user-center',
      verified: '分支一致',
      tags: ['PRD', 'Figma', 'API'],
    },
    workspace: {
      href: '/zh/guide/workspaces',
      title: 'Workspace 仓库与远程开发',
      description:
        '自动发现 Codex 项目下的嵌套仓库与子模块，保留顶层规范；也支持 SSH 远程项目与直开已登记 Worktree。',
      modeMain: '复用 Codex 项目',
      modeDiff: '直开 Worktree',
      modeHint: '本地 & SSH',
    },
    template: {
      href: '/zh/guide/templates',
      title: '自定义开场白模板',
      description:
        '自由组合 Worktree、分支与链接变量，支持实时预览，草稿绝不自动发送。',
      prefix: '继续在',
      middle: '开发，上下文：',
      badge: '仅预填 · 不自动发送',
    },
    editor: {
      href: '/zh/guide/workspaces#用代码编辑器打开-worktree',
      title: '按仓库切换代码编辑器',
      description:
        '全局、分组、仓库三级覆盖，支持多 Worktree 卡片的多根工作区，以及通过 Remote SSH 打开远程目录。',
      scope: '全局 → 分组 → 仓库',
    },
  },
  en: {
    eyebrow: 'Capabilities',
    title: 'Every detail built for day-to-day engineering',
    card: {
      href: '/guide/first-card',
      title: 'One card per task',
      description:
        'Bind local or SSH remote worktrees, link multiple local worktrees on one card, verify branches, and attach context links.',
      branch: 'feat/user-center',
      verified: 'Verified',
      tags: ['PRD', 'Figma', 'API'],
    },
    workspace: {
      href: '/guide/workspaces',
      title: 'Workspace repos & remote SSH',
      description:
        'Discover nested repositories and submodules inside Codex projects, or connect SSH remote projects and direct worktrees.',
      modeMain: 'Codex Project',
      modeDiff: 'Direct Worktree',
      modeHint: 'Local & SSH',
    },
    template: {
      href: '/guide/templates',
      title: 'Custom prompt templates',
      description:
        'Compose worktree, branch, and link variables with live preview. Drafts stay unsent.',
      prefix: 'Continue in',
      middle: 'with context:',
      badge: 'Prefilled · Never auto-sent',
    },
    editor: {
      href: '/guide/workspaces#open-in-your-code-editor',
      title: 'Per-repo code editor',
      description:
        'Global, group, and repo overrides, multi-root workspaces for linked worktrees, and Remote SSH in VS Code and compatible editors.',
      scope: 'Global → Group → Repo',
    },
  },
}

const CornerCross = ({ className }: Readonly<{ className: string }>) => (
  <svg
    width="11"
    height="11"
    viewBox="0 0 11 11"
    fill="none"
    aria-hidden="true"
    className={`pointer-events-none absolute z-10 text-foreground/35 ${className}`}
  >
    <path d="M5.5 0V11M0 5.5H11" stroke="currentColor" strokeWidth="1" />
  </svg>
)

const ArrowUpRightIcon = () => (
  <svg
    width="14"
    height="14"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="1.8"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
    className="shrink-0 text-muted-foreground/60 transition-transform duration-200 group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-foreground"
  >
    <path d="M7 17 17 7" />
    <path d="M7 7h10v10" />
  </svg>
)

const EDITORS = ['VS Code', 'Zed', 'Xcode', 'Android Studio'] as const

export function HomeFeaturesGrid({ locale }: Readonly<{ locale: string }>) {
  const copy = locale.startsWith('zh') ? COPY.zh : COPY.en

  return (
    <section
      data-docs-region="home-features"
      className="w-full bg-background px-6 pt-4 pb-20"
    >
      <div className="mx-auto flex w-full max-w-6xl flex-col items-center gap-7">
        {/* Section header */}
        <div className="flex flex-col items-center gap-2 text-center">
          <span className="inline-flex items-center gap-2 font-mono text-[11px] tracking-[0.14em] text-muted-foreground uppercase">
            <span
              aria-hidden="true"
              className="h-px w-5 bg-gradient-to-r from-transparent to-border"
            />
            {copy.eyebrow}
            <span
              aria-hidden="true"
              className="h-px w-5 bg-gradient-to-l from-transparent to-border"
            />
          </span>
          <h2 className="text-balance text-xl font-semibold tracking-tight text-foreground sm:text-2xl">
            {copy.title}
          </h2>
        </div>

        {/* 2x2 Architectural Bento Grid */}
        <div className="relative w-full border border-border/80 bg-background/60">
          <CornerCross className="-top-[6px] -left-[6px]" />
          <CornerCross className="-top-[6px] -right-[6px]" />
          <CornerCross className="-bottom-[6px] -left-[6px]" />
          <CornerCross className="-right-[6px] -bottom-[6px]" />

          <div className="grid divide-y divide-border/80 md:grid-cols-2 md:divide-y-0">
            {/* 01 · One card per task */}
            <a
              href={copy.card.href}
              className="group flex flex-col justify-between gap-6 border-border/80 p-6 transition-colors hover:bg-card/55 md:border-r md:border-b"
            >
              <div className="flex flex-col gap-3">
                <div className="flex items-center justify-between">
                  <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                    01
                  </span>
                  <ArrowUpRightIcon />
                </div>
                <div>
                  <h3 className="text-base font-semibold tracking-tight text-foreground">
                    {copy.card.title}
                  </h3>
                  <p className="mt-1.5 text-sm leading-6 text-muted-foreground">
                    {copy.card.description}
                  </p>
                </div>
              </div>

              {/* Mini branch check & context links wireframe */}
              <div
                aria-hidden="true"
                className="flex flex-col gap-2.5 border border-border/70 bg-card/45 p-3.5"
              >
                <div className="flex items-center justify-between gap-2 font-mono text-xs">
                  <span className="flex min-w-0 items-center gap-2 text-foreground">
                    <span className="size-1.5 shrink-0 rounded-full bg-emerald-400" />
                    <span className="truncate">{copy.card.branch}</span>
                  </span>
                  <span className="shrink-0 border border-border/70 bg-background/80 px-1.5 py-0.5 text-[10px] text-muted-foreground">
                    {copy.card.verified}
                  </span>
                </div>
                <div className="flex flex-wrap items-center gap-1.5 border-t border-border/60 pt-2.5">
                  {copy.card.tags.map((tag) => (
                    <span
                      key={tag}
                      className="border border-border/70 bg-background/70 px-2 py-0.5 font-mono text-[10px] text-muted-foreground"
                    >
                      {tag}
                    </span>
                  ))}
                  <span className="ml-auto font-mono text-[10px] text-muted-foreground/70">
                    .worktrees/user-center
                  </span>
                </div>
              </div>
            </a>

            {/* 02 · Main repo or direct diff */}
            <a
              href={copy.workspace.href}
              className="group flex flex-col justify-between gap-6 border-border/80 p-6 transition-colors hover:bg-card/55 md:border-b"
            >
              <div className="flex flex-col gap-3">
                <div className="flex items-center justify-between">
                  <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                    02
                  </span>
                  <ArrowUpRightIcon />
                </div>
                <div>
                  <h3 className="text-base font-semibold tracking-tight text-foreground">
                    {copy.workspace.title}
                  </h3>
                  <p className="mt-1.5 text-sm leading-6 text-muted-foreground">
                    {copy.workspace.description}
                  </p>
                </div>
              </div>

              {/* Mini segmented workspace mode wireframe */}
              <div
                aria-hidden="true"
                className="flex flex-col gap-2.5 border border-border/70 bg-card/45 p-3.5"
              >
                <div className="grid grid-cols-2 gap-1 border border-border/70 bg-background/80 p-1 text-center font-mono text-[11px]">
                  <span className="bg-foreground py-1 font-medium text-background">
                    {copy.workspace.modeMain}
                  </span>
                  <span className="py-1 text-muted-foreground">
                    {copy.workspace.modeDiff}
                  </span>
                </div>
                <div className="flex items-center justify-between font-mono text-[10px] text-muted-foreground/75">
                  <span>~/repo</span>
                  <span>⇄</span>
                  <span>~/repo/.worktrees/task</span>
                </div>
              </div>
            </a>

            {/* 03 · Custom prompt templates */}
            <a
              href={copy.template.href}
              className="group flex flex-col justify-between gap-6 border-border/80 p-6 transition-colors hover:bg-card/55 md:border-r"
            >
              <div className="flex flex-col gap-3">
                <div className="flex items-center justify-between">
                  <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                    03
                  </span>
                  <ArrowUpRightIcon />
                </div>
                <div>
                  <h3 className="text-base font-semibold tracking-tight text-foreground">
                    {copy.template.title}
                  </h3>
                  <p className="mt-1.5 text-sm leading-6 text-muted-foreground">
                    {copy.template.description}
                  </p>
                </div>
              </div>

              {/* Mini prompt variable template wireframe */}
              <div
                aria-hidden="true"
                className="flex flex-col gap-2.5 border border-border/70 bg-card/45 p-3.5"
              >
                <div className="flex flex-wrap items-center gap-1.5 font-mono text-[11px] leading-5 text-muted-foreground">
                  <span>{copy.template.prefix}</span>
                  <span className="border border-foreground/25 bg-background px-1.5 py-0.5 text-foreground">
                    {'{{worktree}}'}
                  </span>
                  <span>{copy.template.middle}</span>
                  <span className="border border-foreground/25 bg-background px-1.5 py-0.5 text-foreground">
                    {'{{context}}'}
                  </span>
                </div>
                <div className="flex items-center justify-between border-t border-border/60 pt-2 font-mono text-[10px] text-muted-foreground/80">
                  <span>{copy.template.badge}</span>
                  <span>codex://</span>
                </div>
              </div>
            </a>

            {/* 04 · Per-repo code editor */}
            <a
              href={copy.editor.href}
              className="group flex flex-col justify-between gap-6 p-6 transition-colors hover:bg-card/55"
            >
              <div className="flex flex-col gap-3">
                <div className="flex items-center justify-between">
                  <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                    04
                  </span>
                  <ArrowUpRightIcon />
                </div>
                <div>
                  <h3 className="text-base font-semibold tracking-tight text-foreground">
                    {copy.editor.title}
                  </h3>
                  <p className="mt-1.5 text-sm leading-6 text-muted-foreground">
                    {copy.editor.description}
                  </p>
                </div>
              </div>

              {/* Mini editor override pills wireframe */}
              <div
                aria-hidden="true"
                className="flex flex-col gap-2.5 border border-border/70 bg-card/45 p-3.5"
              >
                <div className="flex flex-wrap items-center gap-1.5 font-mono text-[11px]">
                  <span className="border border-foreground/25 bg-foreground px-2 py-0.5 font-semibold text-background">
                    {'</>'}
                  </span>
                  {EDITORS.map((ed) => (
                    <span
                      key={ed}
                      className="border border-border/70 bg-background/75 px-2 py-0.5 text-muted-foreground"
                    >
                      {ed}
                    </span>
                  ))}
                </div>
                <div className="flex items-center justify-between border-t border-border/60 pt-2 font-mono text-[10px] text-muted-foreground/80">
                  <span>{copy.editor.scope}</span>
                </div>
              </div>
            </a>
          </div>
        </div>
      </div>
    </section>
  )
}
