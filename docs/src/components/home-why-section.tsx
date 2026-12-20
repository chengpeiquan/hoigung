interface WhyCopy {
  readonly eyebrow: string
  readonly title: string
  readonly vibeTitle: string
  readonly vibeCaption: string
  readonly vibePills: readonly [string, string]
  readonly vibeDiagramLabel: string
  readonly vibeHiddenLabel: string
  readonly geekTitle: string
  readonly geekCaption: string
  readonly geekPills: readonly [string, string]
  readonly geekDiagramLabel: string
  readonly teamBadge: string
  readonly teamTitle: string
  readonly teamCaption: string
  readonly upstreamLabel: string
  readonly upstreamItems: readonly string[]
  readonly codexNode: string
  readonly editorNode: string
  readonly downstreamLabel: string
  readonly comparisonHref: string
  readonly comparisonLabel: string
}

const COPY: Readonly<Record<'zh' | 'en', WhyCopy>> = {
  zh: {
    eyebrow: '为什么叫 Hoigung（开工）',
    title: '为每天在团队里「开工」的人而做',
    vibeTitle: '纯 Vibe Coding',
    vibeCaption: '只靠对话生成，弱化代码层',
    vibePills: ['不看代码', '轻原型'],
    vibeDiagramLabel: '对话驱动',
    vibeHiddenLabel: '代码层隐藏',
    geekTitle: '高频开源 / 极客',
    geekCaption: '多仓库极速迭代，交给自动化',
    geekPills: ['多库并行', 'Bot 托管'],
    geekDiagramLabel: '并行流水线',
    teamBadge: 'Hoigung · 开工',
    teamTitle: '团队协作里的业务研发',
    teamCaption: '上下游都有约束，对话与看代码缺一不可',
    upstreamLabel: '上游约束',
    upstreamItems: ['PRD', '设计稿', '接口文档'],
    codexNode: 'Codex 对话',
    editorNode: '代码编辑器',
    downstreamLabel: '联调 · 测试验收',
    comparisonHref: '/zh/guide/comparison',
    comparisonLabel: '查看完整场景对比',
  },
  en: {
    eyebrow: 'Why “Hoigung” (开工)',
    title: 'Built for engineers who ship inside real teams',
    vibeTitle: 'Pure Vibe Coding',
    vibeCaption: 'Chat-only flow with code hidden away',
    vibePills: ['No code review', 'Prototypes'],
    vibeDiagramLabel: 'Chat-first',
    vibeHiddenLabel: 'Code hidden',
    geekTitle: 'High-Velocity OSS',
    geekCaption: 'Many repos moving fast on autopilot',
    geekPills: ['Many repos', 'Bot-driven'],
    geekDiagramLabel: 'Autopilot',
    teamBadge: 'Hoigung · Start Work',
    teamTitle: 'Product Engineering in a Team',
    teamCaption: 'Real specs upstream, code review & QA downstream',
    upstreamLabel: 'Specs',
    upstreamItems: ['PRD', 'Figma', 'API Docs'],
    codexNode: 'Codex Chat',
    editorNode: 'Code Editor',
    downstreamLabel: 'Integration · QA Sign-off',
    comparisonHref: '/guide/comparison',
    comparisonLabel: 'Full comparison',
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

const ChatBubbleIcon = () => (
  <svg
    width="15"
    height="15"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="1.75"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <path d="M7.9 20A9 9 0 1 0 4 16.1L2 22Z" />
  </svg>
)

const BotFlowIcon = () => (
  <svg
    width="15"
    height="15"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="1.75"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <circle cx="6" cy="6" r="2.5" />
    <circle cx="18" cy="6" r="2.5" />
    <circle cx="12" cy="18" r="2.5" />
    <path d="M8 7.5 11 16" />
    <path d="M16 7.5 13 16" />
  </svg>
)

const CodeWindowIcon = () => (
  <svg
    width="13"
    height="13"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <path d="m8 9-3 3 3 3" />
    <path d="m16 9 3 3-3 3" />
    <path d="m13.5 7-3 10" />
  </svg>
)

const SparkIcon = () => (
  <svg
    width="13"
    height="13"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <path d="M12 3v4" />
    <path d="M12 17v4" />
    <path d="M3 12h4" />
    <path d="M17 12h4" />
    <circle cx="12" cy="12" r="2.5" />
  </svg>
)

const CheckCircleIcon = () => (
  <svg
    width="13"
    height="13"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <circle cx="12" cy="12" r="9" />
    <path d="m9 12 2 2 4-4" />
  </svg>
)

export function HomeWhySection({ locale }: Readonly<{ locale: string }>) {
  const copy = locale.startsWith('zh') ? COPY.zh : COPY.en

  return (
    <div
      data-docs-region="home-why"
      className="flex w-full flex-col items-center gap-7 text-left"
    >
      {/* Architectural section header */}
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

      {/* Unified Next.js-style architectural hairline grid with corner crosshairs */}
      <div className="relative w-full border border-border/80 bg-background/60 backdrop-blur-xs">
        <CornerCross className="-top-[6px] -left-[6px]" />
        <CornerCross className="-top-[6px] -right-[6px]" />
        <CornerCross className="-bottom-[6px] -left-[6px]" />
        <CornerCross className="-right-[6px] -bottom-[6px]" />

        <div className="grid divide-y divide-border/80 lg:grid-cols-[1fr_1.48fr_1fr] lg:divide-x lg:divide-y-0">
          {/* 01 · Pure Vibe Coding */}
          <div className="flex flex-col justify-between gap-6 p-6 transition-colors hover:bg-card/40">
            <div className="flex flex-col gap-3">
              <div className="flex items-center justify-between">
                <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                  01
                </span>
                <span className="inline-flex size-7 items-center justify-center rounded-md border border-border/70 bg-card/70 text-muted-foreground">
                  <ChatBubbleIcon />
                </span>
              </div>
              <div>
                <h3 className="text-sm font-semibold tracking-tight text-foreground">
                  {copy.vibeTitle}
                </h3>
                <p className="mt-1 text-xs leading-5 text-muted-foreground">
                  {copy.vibeCaption}
                </p>
              </div>
            </div>

            {/* Minimal wireframe: prompt bubble above faded hidden code */}
            <div
              aria-hidden="true"
              className="flex flex-col gap-2.5 border border-border/70 bg-card/40 p-3.5"
            >
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2">
                  <span className="size-1.5 rounded-full bg-foreground/70" />
                  <span className="h-1.5 w-20 rounded-full bg-foreground/25" />
                </div>
                <span className="font-mono text-[10px] text-muted-foreground">
                  {copy.vibeDiagramLabel}
                </span>
              </div>
              <div className="flex items-center justify-between border-t border-dashed border-border/80 pt-2.5 opacity-55">
                <div className="flex items-center gap-1.5">
                  <span className="h-1 w-8 rounded-full bg-muted-foreground/40" />
                  <span className="h-1 w-12 rounded-full bg-muted-foreground/25" />
                </div>
                <span className="font-mono text-[10px] text-muted-foreground/80">
                  {copy.vibeHiddenLabel}
                </span>
              </div>
            </div>

            <div className="flex flex-wrap gap-1.5">
              {copy.vibePills.map((pill) => (
                <span
                  key={pill}
                  className="border border-border/70 bg-card/50 px-2 py-0.5 font-mono text-[11px] text-muted-foreground"
                >
                  {pill}
                </span>
              ))}
            </div>
          </div>

          {/* 02 · Center Hero: Team Product Engineering (Hoigung) */}
          <div className="hoigung-dot-surface relative flex flex-col justify-between gap-5 overflow-hidden p-6">
            {/* Subtle top beam + radial spotlight */}
            <div
              aria-hidden="true"
              className="pointer-events-none absolute inset-x-0 top-0 h-px bg-gradient-to-r from-transparent via-foreground/60 to-transparent"
            />
            <div
              aria-hidden="true"
              className="pointer-events-none absolute -top-20 left-1/2 h-40 w-72 -translate-x-1/2 rounded-full bg-foreground/[0.06] blur-3xl"
            />

            <div className="relative flex flex-col gap-2.5">
              <div className="flex items-center justify-between gap-2">
                <span className="font-mono text-[11px] tracking-widest text-foreground/70">
                  02
                </span>
                <span className="inline-flex items-center gap-1.5 border border-foreground/20 bg-foreground px-2.5 py-0.5 text-[11px] font-medium text-background">
                  <img
                    src="/icon.png"
                    alt=""
                    aria-hidden="true"
                    className="size-3.5 rounded-[3px]"
                  />
                  {copy.teamBadge}
                </span>
              </div>
              <div>
                <h3 className="text-base font-semibold tracking-tight text-foreground">
                  {copy.teamTitle}
                </h3>
                <p className="mt-0.5 text-xs leading-5 text-muted-foreground">
                  {copy.teamCaption}
                </p>
              </div>
            </div>

            {/* Precision bridge diagram */}
            <div className="relative flex flex-col items-center border border-border/80 bg-background/85 p-4 shadow-[inset_0_1px_0_0_rgba(255,255,255,0.06)]">
              {/* Upstream specs */}
              <div className="flex flex-wrap items-center justify-center gap-1.5 text-[11px]">
                <span className="font-mono text-[10px] tracking-wide text-muted-foreground uppercase">
                  {copy.upstreamLabel}
                </span>
                {copy.upstreamItems.map((item) => (
                  <span
                    key={item}
                    className="border border-border bg-card px-2 py-0.5 font-mono text-[11px] font-medium text-foreground"
                  >
                    {item}
                  </span>
                ))}
              </div>

              {/* Vertical hairline connector with node */}
              <div
                aria-hidden="true"
                className="flex flex-col items-center py-1"
              >
                <span className="h-3.5 w-px bg-gradient-to-b from-border to-foreground/50" />
                <span className="size-1 rounded-full bg-foreground/60" />
              </div>

              {/* Center bridge: Codex <--- [Hoigung] ---> Editor */}
              <div className="grid w-full grid-cols-[1fr_auto_1fr] items-center">
                <div className="flex items-center justify-center gap-1.5 border border-border/80 bg-card/90 px-2.5 py-2 text-xs font-medium text-foreground">
                  <SparkIcon />
                  <span className="truncate">{copy.codexNode}</span>
                </div>

                <div className="flex items-center">
                  <span
                    aria-hidden="true"
                    className="h-px w-3 bg-gradient-to-r from-border to-foreground/50 sm:w-4"
                  />
                  <div className="flex size-9 items-center justify-center border border-foreground/30 bg-card shadow-[0_0_24px_-4px_rgba(255,255,255,0.28)]">
                    <img
                      src="/icon.png"
                      alt=""
                      aria-hidden="true"
                      className="size-5 rounded-[4px]"
                    />
                  </div>
                  <span
                    aria-hidden="true"
                    className="h-px w-3 bg-gradient-to-l from-border to-foreground/50 sm:w-4"
                  />
                </div>

                <div className="flex items-center justify-center gap-1.5 border border-border/80 bg-card/90 px-2.5 py-2 text-xs font-medium text-foreground">
                  <CodeWindowIcon />
                  <span className="truncate">{copy.editorNode}</span>
                </div>
              </div>

              {/* Vertical hairline connector with node */}
              <div
                aria-hidden="true"
                className="flex flex-col items-center py-1"
              >
                <span className="size-1 rounded-full bg-foreground/60" />
                <span className="h-3.5 w-px bg-gradient-to-b from-foreground/50 to-border" />
              </div>

              {/* Downstream verification */}
              <div className="inline-flex items-center gap-1.5 font-mono text-[11px] text-foreground/85">
                <CheckCircleIcon />
                <span>{copy.downstreamLabel}</span>
              </div>
            </div>
          </div>

          {/* 03 · High-Velocity / Open Source */}
          <div className="flex flex-col justify-between gap-6 p-6 transition-colors hover:bg-card/40">
            <div className="flex flex-col gap-3">
              <div className="flex items-center justify-between">
                <span className="font-mono text-[11px] tracking-widest text-muted-foreground/70">
                  03
                </span>
                <span className="inline-flex size-7 items-center justify-center rounded-md border border-border/70 bg-card/70 text-muted-foreground">
                  <BotFlowIcon />
                </span>
              </div>
              <div>
                <h3 className="text-sm font-semibold tracking-tight text-foreground">
                  {copy.geekTitle}
                </h3>
                <p className="mt-1 text-xs leading-5 text-muted-foreground">
                  {copy.geekCaption}
                </p>
              </div>
            </div>

            {/* Minimal wireframe: parallel bot lanes */}
            <div
              aria-hidden="true"
              className="flex flex-col gap-2 border border-border/70 bg-card/40 p-3.5"
            >
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-1.5">
                  <span className="size-1.5 rounded-full bg-foreground/60" />
                  <span className="h-1.5 w-10 rounded-full bg-foreground/30" />
                  <span className="h-1.5 w-8 rounded-full bg-muted-foreground/25" />
                </div>
                <span className="font-mono text-[10px] text-muted-foreground">
                  {copy.geekDiagramLabel}
                </span>
              </div>
              <div className="flex items-center gap-1.5">
                <span className="size-1.5 rounded-full bg-muted-foreground/50" />
                <span className="h-1.5 w-6 rounded-full bg-muted-foreground/30" />
                <span className="h-1.5 w-14 rounded-full bg-foreground/25" />
              </div>
              <div className="flex items-center gap-1.5">
                <span className="size-1.5 rounded-full bg-muted-foreground/40" />
                <span className="h-1.5 w-12 rounded-full bg-muted-foreground/25" />
                <span className="h-1.5 w-6 rounded-full bg-muted-foreground/20" />
              </div>
            </div>

            <div className="flex flex-wrap gap-1.5">
              {copy.geekPills.map((pill) => (
                <span
                  key={pill}
                  className="border border-border/70 bg-card/50 px-2 py-0.5 font-mono text-[11px] text-muted-foreground"
                >
                  {pill}
                </span>
              ))}
            </div>
          </div>
        </div>
      </div>

      {/* Quiet link to full comparison */}
      <a
        href={copy.comparisonHref}
        className="inline-flex items-center gap-1.5 font-mono text-xs text-muted-foreground transition-colors hover:text-foreground"
      >
        <span>{copy.comparisonLabel}</span>
        <span aria-hidden="true">→</span>
      </a>
    </div>
  )
}
