import { LayoutFooter } from 'blackwork/rsc'

const REPO_URL = 'https://github.com/chengpeiquan/hoigung'
const AUTHOR_URL = 'https://chengpeiquan.com'

export function DocsFooterSlot({ homeHref }: Readonly<{ homeHref: string }>) {
  return <SiteFooter locale={homeHref.startsWith('/zh') ? 'zh' : 'en'} />
}

export function SiteFooter({ locale = 'en' }: Readonly<{ locale?: string }>) {
  const isZh = locale.startsWith('zh')
  const year = new Date().getFullYear()

  return (
    <LayoutFooter
      data-docs-region="footer"
      className="h-auto min-h-16 border-t border-border/60 bg-background py-6"
    >
      <div className="mx-auto flex w-full max-w-6xl flex-col items-center justify-between gap-3 px-6 text-xs text-muted-foreground sm:flex-row">
        <p className="flex flex-wrap items-center justify-center gap-x-2 gap-y-1">
          <span>
            © {year}{' '}
            <a
              href={AUTHOR_URL}
              target="_blank"
              rel="noreferrer"
              className="transition-colors hover:text-foreground"
            >
              chengpeiquan
            </a>
          </span>
          <span aria-hidden="true">·</span>
          <a
            href={`${REPO_URL}/blob/main/LICENSE`}
            target="_blank"
            rel="noreferrer"
            className="transition-colors hover:text-foreground"
          >
            MIT License
          </a>
        </p>
        <div className="flex items-center gap-5">
          <a
            href={REPO_URL}
            target="_blank"
            rel="noreferrer"
            className="transition-colors hover:text-foreground"
          >
            GitHub
          </a>
          <a
            href={`${REPO_URL}/releases`}
            target="_blank"
            rel="noreferrer"
            className="transition-colors hover:text-foreground"
          >
            {isZh ? '更新日志' : 'Releases'}
          </a>
          <a
            href={`${REPO_URL}/issues`}
            target="_blank"
            rel="noreferrer"
            className="transition-colors hover:text-foreground"
          >
            {isZh ? '问题反馈' : 'Issues'}
          </a>
        </div>
      </div>
    </LayoutFooter>
  )
}
