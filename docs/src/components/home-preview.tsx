import { HomeWhySection } from './home-why-section'
import { UnsignedLaunchTip } from './unsigned-launch-tip'

const MenuBarApple = () => (
  <svg
    width="11"
    height="13"
    viewBox="0 0 24 24"
    fill="currentColor"
    aria-hidden="true"
    className="-mt-0.5 shrink-0 text-zinc-200"
  >
    <path d="M12.152 6.896c-.948 0-2.415-1.078-3.96-1.04-2.04.027-3.91 1.183-4.961 3.014-2.117 3.675-.546 9.103 1.519 12.09 1.013 1.454 2.208 3.09 3.792 3.039 1.52-.065 2.09-.987 3.935-.987 1.831 0 2.35.987 3.96.948 1.637-.026 2.676-1.48 3.676-2.948 1.156-1.688 1.636-3.325 1.662-3.415-.039-.013-3.182-1.221-3.22-4.857-.026-3.04 2.48-4.494 2.597-4.559-1.429-2.09-3.623-2.324-4.39-2.376-2-.156-3.675 1.09-4.61 1.09zM15.53 3.83c.843-1.012 1.4-2.427 1.245-3.83-1.207.052-2.662.805-3.532 1.818-.78.896-1.454 2.338-1.273 3.714 1.338.104 2.715-.688 3.559-1.701" />
  </svg>
)

const HoigungTrayIcon = () => (
  <svg
    width="14"
    height="14"
    viewBox="0 0 36 36"
    fill="none"
    aria-hidden="true"
    className="shrink-0"
  >
    <rect
      x="4.5"
      y="4.5"
      width="27"
      height="27"
      rx="7"
      stroke="currentColor"
      strokeWidth="2.8"
    />
    <path
      d="M12 13 L18 18 L12 23"
      stroke="currentColor"
      strokeWidth="3"
      strokeLinecap="round"
      strokeLinejoin="round"
    />
    <path
      d="M20 23 H25.5"
      stroke="currentColor"
      strokeWidth="3"
      strokeLinecap="round"
    />
  </svg>
)

export function HomePreview({ locale }: Readonly<{ locale: string }>) {
  const isZh = locale.startsWith('zh')
  const lang = isZh ? 'zh' : 'en'

  return (
    <div className="flex w-full max-w-6xl flex-col items-center gap-16 sm:gap-24">
      <UnsignedLaunchTip locale={locale} />

      <HomeWhySection locale={locale} />

      {/* Strictly centered macOS Desktop Frame with original dark twilight wallpaper */}
      <div className="w-full max-w-5xl">
        <div
          className="overflow-hidden rounded-2xl border border-white/[0.14] bg-[#0B0816] bg-cover bg-center shadow-[0_32px_90px_-24px_rgba(0,0,0,0.88)]"
          style={{ backgroundImage: "url('/screenshots/wallpaper.jpg')" }}
        >
          {/* Translucent macOS Menu Bar */}
          <div className="flex h-8 items-center justify-between border-b border-white/[0.1] bg-black/35 px-4 text-[11.5px] text-zinc-200 backdrop-blur-xl select-none">
            <div className="flex items-center gap-3.5">
              <MenuBarApple />
              <span className="font-semibold text-white">Hoigung</span>
              <span className="hidden sm:inline text-zinc-300/80">
                {isZh ? '文件' : 'File'}
              </span>
              <span className="hidden sm:inline text-zinc-300/80">
                {isZh ? '编辑' : 'Edit'}
              </span>
              <span className="hidden sm:inline text-zinc-300/80">
                {isZh ? '视图' : 'View'}
              </span>
            </div>

            <div className="flex items-center gap-3">
              {/* Highlighted Hoigung tray icon anchored directly above the popover */}
              <span className="inline-flex items-center rounded-md bg-white/[0.2] px-2 py-0.5 text-white ring-1 ring-white/25">
                <HoigungTrayIcon />
              </span>
              <span className="hidden font-mono text-[11px] text-zinc-200/85 sm:inline">
                ⌃⌥H
              </span>
              <span className="font-mono text-[11px] text-zinc-200/85">
                09:42
              </span>
            </div>
          </div>

          {/* Desktop stage */}
          <div className="relative flex flex-col items-center gap-5 p-4 sm:p-6 lg:block lg:min-h-[590px] lg:px-7 lg:pt-10 lg:pb-8">
            {/* Menu Bar Popover anchored directly under the top-right tray icon */}
            <div className="z-10 w-[268px] overflow-hidden rounded-[16px] border border-white/[0.16] bg-[#1c1c20] shadow-[0_24px_64px_-12px_rgba(0,0,0,0.92)] sm:w-[290px] lg:absolute lg:top-2 lg:right-6 lg:w-[268px]">
              <img
                src={`/screenshots/${lang}-popover.png`}
                alt={
                  isZh
                    ? 'Hoigung 菜单栏弹窗：点击托盘图标一键打开 Codex 草稿'
                    : 'Hoigung menu bar popover anchored below the macOS menu bar icon'
                }
                width={620}
                height={724}
                className="block h-auto w-full"
              />
            </div>

            {/* Main Manager Window on the desktop */}
            <div className="w-full overflow-hidden rounded-[16px] border border-white/[0.12] bg-[#18181b] shadow-[0_28px_72px_-18px_rgba(0,0,0,0.85)] lg:w-[77%]">
              <img
                src={`/screenshots/${lang}-window.png`}
                alt={
                  isZh
                    ? 'Hoigung 主窗口界面：按分组管理本地 Git 工作树卡片'
                    : 'Hoigung main window organizing local Git worktree cards by group'
                }
                width={1960}
                height={1320}
                className="block h-auto w-full"
              />
            </div>
          </div>
        </div>

        {/* Quiet transparency & trust strip */}
        <p className="mt-5 text-center text-xs text-muted-foreground">
          {isZh
            ? '纯本地运行 · 无遥测与账号登录 · 仅读取你手动添加的仓库 · 完整开源可自行编译'
            : '100% local · No telemetry or sign-in · Only reads repositories you add · Open source & buildable from source'}
        </p>
      </div>
    </div>
  )
}
