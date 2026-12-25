'use client'

import { useRef, useState } from 'react'

interface TemplatePlaygroundProps {
  readonly locale?: string
}

type ContextMode = 'multi' | 'single' | 'none'

const COPY = {
  en: {
    editorLabel: 'Opening Prompt',
    previewLabel: 'Live Preview (Sample Card)',
    restore: 'Restore Default',
    clear: 'Clear',
    modeMulti: 'Multiple links',
    modeSingle: '1 link',
    modeNone: 'No links',
    hint: 'Click any variable pill to insert at cursor. Switch link counts above to preview how {{context}} formats single vs. multiple links.',
    emptyPreview: '(Opens a blank Codex draft)',
    invalidError: 'Check template variables and double braces {{...}}.',
    defaultTemplate: 'Continue in worktree {{worktree}}. Context: {{context}}',
    worktreeOnlyTemplate: 'Work in {{worktree}}.',
    sample: {
      worktree: '.worktrees/search-index',
      branch: 'feat/search-index',
      category: 'Web',
      name: 'Search Indexing',
      path: '/Users/alex/code/acme-web/.worktrees/search-index',
    },
    contextSamples: {
      single: 'https://linear.app/acme/issue/WEB-142',
      multi:
        '\n- PRD: https://linear.app/acme/issue/WEB-142\n- Design: https://figma.com/file/acme-search',
      none: '',
    },
    variables: [
      { key: 'worktree', label: 'Worktree' },
      { key: 'branch', label: 'Branch' },
      { key: 'context', label: 'Context Links' },
      { key: 'category', label: 'Group' },
      { key: 'name', label: 'Task Name' },
      { key: 'path', label: 'Full Path' },
    ],
  },
  zh: {
    editorLabel: '开场白模板',
    previewLabel: '实时预览（示例卡片）',
    restore: '恢复默认',
    clear: '清空',
    modeMulti: '多条链接',
    modeSingle: '单条链接',
    modeNone: '无链接',
    hint: '点击下方变量按钮在光标处插入；切换右上角链接数量，实时查看 {{context}} 的单条与多条展开效果。',
    emptyPreview: '（将在 Codex 打开空白草稿）',
    invalidError: '请检查变量名称与双大括号 {{...}} 格式。',
    defaultTemplate: '继续在 {{worktree}} 这个 worktree，上下文：{{context}}',
    worktreeOnlyTemplate: '继续在 {{worktree}} 这个 Worktree 中处理任务。',
    sample: {
      worktree: '.worktrees/search-index',
      branch: 'feat/search-index',
      category: 'Web',
      name: '全文搜索索引',
      path: '/Users/alex/code/acme-web/.worktrees/search-index',
    },
    contextSamples: {
      single: 'https://linear.app/acme/issue/WEB-142',
      multi:
        '\n- PRD: https://linear.app/acme/issue/WEB-142\n- 设计稿: https://figma.com/file/acme-search',
      none: '',
    },
    variables: [
      { key: 'worktree', label: 'Worktree' },
      { key: 'branch', label: '分支' },
      { key: 'context', label: '上下文链接' },
      { key: 'category', label: '分组' },
      { key: 'name', label: '需求名称' },
      { key: 'path', label: '完整路径' },
    ],
  },
} as const

function renderTemplate(
  rawTemplate: string,
  fields: Readonly<Record<string, string>>,
  defaultTemplate: string,
  worktreeOnlyTemplate: string,
  contextMode: ContextMode,
  contextValue: string,
): { readonly ok: true; readonly text: string } | { readonly ok: false } {
  const effective =
    contextMode === 'none' && rawTemplate.trim() === defaultTemplate
      ? worktreeOnlyTemplate
      : rawTemplate

  const activeFields: Record<string, string> = {
    ...fields,
    context: contextValue,
  }

  let rest = effective
  let output = ''

  while (true) {
    const openIdx = rest.indexOf('{{')
    if (openIdx === -1) break
    const literal = rest.slice(0, openIdx)
    if (literal.includes('}}')) return { ok: false }
    rest = rest.slice(openIdx + 2)
    const closeIdx = rest.indexOf('}}')
    if (closeIdx === -1) return { ok: false }
    const key = rest.slice(0, closeIdx)
    if (!(key in activeFields)) return { ok: false }
    output += literal + (activeFields[key] ?? '')
    rest = rest.slice(closeIdx + 2)
  }

  if (rest.includes('}}') || effective.length > 2000) {
    return { ok: false }
  }

  return { ok: true, text: (output + rest).trim() }
}

export function TemplatePlayground({ locale = 'en' }: TemplatePlaygroundProps) {
  const lang = locale.startsWith('zh') ? 'zh' : 'en'
  const copy = COPY[lang]
  const [template, setTemplate] = useState<string>(copy.defaultTemplate)
  const [contextMode, setContextMode] = useState<ContextMode>('multi')
  const textareaRef = useRef<HTMLTextAreaElement>(null)

  const insertVariable = (key: string) => {
    const token = `{{${key}}}`
    const el = textareaRef.current
    if (!el) {
      setTemplate((prev) => prev + token)
      return
    }
    const start = el.selectionStart ?? template.length
    const end = el.selectionEnd ?? template.length
    const next = template.slice(0, start) + token + template.slice(end)
    setTemplate(next)
    requestAnimationFrame(() => {
      el.focus()
      const caret = start + token.length
      el.setSelectionRange(caret, caret)
    })
  }

  const result = renderTemplate(
    template,
    copy.sample,
    copy.defaultTemplate,
    copy.worktreeOnlyTemplate,
    contextMode,
    copy.contextSamples[contextMode],
  )

  const modes: readonly { readonly id: ContextMode; readonly label: string }[] =
    [
      { id: 'multi', label: copy.modeMulti },
      { id: 'single', label: copy.modeSingle },
      { id: 'none', label: copy.modeNone },
    ]

  return (
    <div className="not-prose my-6 overflow-hidden rounded-2xl border border-border/80 bg-card/70 p-4 shadow-sm sm:p-5">
      {/* Editor header */}
      <div className="mb-2.5 flex flex-wrap items-center justify-between gap-2">
        <span className="text-xs font-semibold tracking-wide text-foreground">
          {copy.editorLabel}
        </span>
        <div className="inline-flex rounded-lg border border-border/70 bg-background/60 p-0.5 text-[11px]">
          {modes.map((m) => (
            <button
              key={m.id}
              type="button"
              onClick={() => {
                setContextMode(m.id)
              }}
              className={`rounded-md px-2.5 py-1 transition-colors ${
                contextMode === m.id
                  ? 'bg-foreground text-background font-medium'
                  : 'text-muted-foreground hover:text-foreground'
              }`}
            >
              {m.label}
            </button>
          ))}
        </div>
      </div>

      {/* Textarea + variable chips */}
      <div className="rounded-xl border border-border/70 bg-background/80">
        <textarea
          ref={textareaRef}
          value={template}
          onChange={(e) => {
            setTemplate(e.target.value)
          }}
          rows={3}
          spellCheck={false}
          className="block w-full resize-none bg-transparent px-3.5 py-3 font-mono text-[13px] leading-6 text-foreground outline-none placeholder:text-muted-foreground/60"
        />
        <div className="flex flex-wrap items-center gap-1.5 border-t border-border/60 px-3 py-2.5">
          {copy.variables.map((v) => (
            <button
              key={v.key}
              type="button"
              onClick={() => {
                insertVariable(v.key)
              }}
              className="rounded-md border border-border/70 bg-secondary/70 px-2.5 py-1 text-xs font-medium text-foreground transition-colors hover:bg-accent"
            >
              {v.label}
            </button>
          ))}
        </div>
      </div>

      <p className="mt-2.5 text-xs text-muted-foreground">{copy.hint}</p>

      {/* Live Preview box */}
      <div className="mt-4">
        <div className="mb-1.5 flex items-center justify-between text-xs font-semibold text-foreground">
          <span>{copy.previewLabel}</span>
          <span className="font-mono text-[11px] font-normal text-muted-foreground">
            {template.length} / 2000
          </span>
        </div>
        <div
          className={`min-h-[52px] whitespace-pre-wrap rounded-xl border px-3.5 py-3 font-mono text-[13px] leading-6 break-words ${
            result.ok
              ? 'border-border/70 bg-background/60 text-foreground'
              : 'border-destructive/50 bg-destructive/10 text-destructive'
          }`}
        >
          {result.ok
            ? result.text || (
                <span className="font-sans text-muted-foreground">
                  {copy.emptyPreview}
                </span>
              )
            : copy.invalidError}
        </div>
      </div>

      {/* Action bar */}
      <div className="mt-3.5 flex items-center justify-between gap-2">
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => {
              setTemplate(copy.defaultTemplate)
            }}
            className="rounded-md border border-border/70 bg-secondary/60 px-3 py-1.5 text-xs font-medium text-foreground transition-colors hover:bg-accent"
          >
            {copy.restore}
          </button>
          <button
            type="button"
            onClick={() => {
              setTemplate('')
            }}
            className="rounded-md px-2.5 py-1.5 text-xs text-muted-foreground transition-colors hover:text-foreground"
          >
            {copy.clear}
          </button>
        </div>
        <span className="font-mono text-[11px] text-muted-foreground">
          codex://threads/new
        </span>
      </div>
    </div>
  )
}
