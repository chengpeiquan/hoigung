'use client'

import { useEffect, useRef, useState } from 'react'

const COMMAND = 'xattr -d com.apple.quarantine /Applications/Hoigung.app'

const CopyIcon = () => (
  <svg
    width="14"
    height="14"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <rect width="14" height="14" x="8" y="8" rx="2" ry="2" />
    <path d="M4 16c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2h10c1.1 0 2 .9 2 2" />
  </svg>
)

const CheckIcon = () => (
  <svg
    width="14"
    height="14"
    viewBox="0 0 24 24"
    fill="none"
    stroke="currentColor"
    strokeWidth="2"
    strokeLinecap="round"
    strokeLinejoin="round"
    aria-hidden="true"
  >
    <path d="M20 6 9 17l-5-5" />
  </svg>
)

export function UnsignedLaunchTip({ locale }: Readonly<{ locale: string }>) {
  const isZh = locale.startsWith('zh')
  const [copied, setCopied] = useState(false)
  const timerRef = useRef<ReturnType<typeof setTimeout> | null>(null)

  useEffect(() => {
    return () => {
      if (timerRef.current) clearTimeout(timerRef.current)
    }
  }, [])

  const handleCopy = () => {
    void navigator.clipboard
      .writeText(COMMAND)
      .then(() => {
        setCopied(true)
        if (timerRef.current) clearTimeout(timerRef.current)
        timerRef.current = setTimeout(() => {
          setCopied(false)
        }, 2000)
      })
      .catch(() => {
        // Ignore clipboard failures in restricted contexts
      })
  }

  const guideHref = isZh
    ? '/zh/guide#首次打开未签名版本'
    : '/guide#first-launch-unsigned-build'

  const copyLabel = copied
    ? isZh
      ? '已复制'
      : 'Copied'
    : isZh
      ? '复制命令'
      : 'Copy command'

  return (
    <div className="mx-auto mt-1 flex w-full max-w-2xl flex-col items-center gap-2.5">
      <div className="relative flex w-full max-w-full items-center gap-2.5 overflow-hidden rounded-full border border-border/80 bg-card/80 py-1.5 pr-1.5 pl-4 text-left shadow-[0_8px_30px_-12px_rgba(0,0,0,0.45)] backdrop-blur-md sm:w-auto">
        <span
          aria-hidden="true"
          className="pointer-events-none absolute inset-x-6 top-0 h-px bg-gradient-to-r from-transparent via-foreground/25 to-transparent"
        />
        <span
          aria-hidden="true"
          className="shrink-0 font-mono text-xs text-muted-foreground/60 select-none"
        >
          ▲
        </span>
        <code className="min-w-0 flex-1 overflow-x-auto font-mono text-xs whitespace-nowrap sm:flex-none sm:text-[13px]">
          <span className="text-foreground">xattr</span>{' '}
          <span className="text-muted-foreground">-d com.apple.quarantine</span>{' '}
          <span className="text-foreground/90">/Applications/Hoigung.app</span>
        </code>
        <button
          type="button"
          onClick={handleCopy}
          aria-label={copyLabel}
          title={copyLabel}
          className="inline-flex h-7 shrink-0 cursor-pointer items-center gap-1.5 rounded-full border border-border/70 bg-background/85 px-3 text-xs font-medium text-muted-foreground transition-colors hover:border-foreground/25 hover:bg-accent hover:text-foreground focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2"
        >
          {copied ? <CheckIcon /> : <CopyIcon />}
          <span className="hidden sm:inline">{copyLabel}</span>
        </button>
      </div>

      <p className="text-[11px] leading-5 text-muted-foreground/75">
        {isZh
          ? '未签名版本首次打开拦截时执行'
          : 'Unsigned build — run in Terminal if blocked on first launch'}
        {' · '}
        <a
          href={guideHref}
          className="underline decoration-border underline-offset-4 transition-colors hover:text-foreground"
        >
          {isZh ? '安装说明' : 'Install guide'}
        </a>
      </p>
    </div>
  )
}
