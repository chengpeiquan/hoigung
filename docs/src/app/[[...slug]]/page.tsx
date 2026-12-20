import {
  DocsPage,
  type DocsRouteParams,
  generateMetadata as generateDocsMetadata,
  generateStaticParams as generateDocsStaticParams,
} from '@blackwork/docs'
import type { Metadata } from 'next'
import { notFound, redirect } from 'next/navigation'
import { docsConfig } from '../../../docs.config'
import { HomeFeaturesGrid } from '../../components/home-features-grid'
import { SiteFooter } from '../../components/site-footer'

type PageProps = Readonly<{ params: Promise<DocsRouteParams> }>

export const dynamicParams = false

const SITE_URL = 'https://hoigung.chengpeiquan.com'
const options = { config: docsConfig, rootDir: '.' }

export const generateStaticParams = async () => {
  const routes = await generateDocsStaticParams(options)
  return routes.map(({ slug }: { readonly slug?: readonly string[] }) => ({
    slug: slug ?? [],
  }))
}

export const generateMetadata = async ({
  params,
}: PageProps): Promise<Metadata> => {
  const [resolved, base] = await Promise.all([
    params,
    generateDocsMetadata({ ...options, params }),
  ])
  const isZh = resolved.slug?.[0] === 'zh'
  const ogImageUrl = `${SITE_URL}/og/${isZh ? 'zh' : 'en'}.png`
  const ogImageAlt = isZh
    ? 'Hoigung（开工）— 常驻 macOS 菜单栏，连接 Codex 与代码编辑器'
    : 'Hoigung (“Start work” in Cantonese) — a macOS menu bar bridge between Codex and your code editor'

  const canonical =
    typeof base.alternates?.canonical === 'string'
      ? base.alternates.canonical
      : isZh
        ? `${SITE_URL}/zh/`
        : `${SITE_URL}/`

  const rawTitle = typeof base.title === 'string' ? base.title : 'Hoigung'
  const title =
    rawTitle === 'Hoigung | Hoigung'
      ? isZh
        ? 'Hoigung — 粤语「开工」'
        : 'Hoigung — “Start work” in Cantonese'
      : rawTitle
  const description = base.description ?? ''

  return {
    ...base,
    openGraph: {
      type: 'website',
      siteName: 'Hoigung',
      locale: isZh ? 'zh_CN' : 'en_US',
      url: canonical,
      title,
      description,
      images: [
        {
          url: ogImageUrl,
          width: 1200,
          height: 630,
          alt: ogImageAlt,
        },
      ],
    },
    twitter: {
      card: 'summary_large_image',
      title,
      description,
      images: [ogImageUrl],
    },
  }
}

const DocsRoutePage = async ({ params }: PageProps) => {
  const resolved = await params
  const slug = resolved.slug ?? []
  const isHome =
    slug.length === 0 ||
    (slug.length === 1 && (slug[0] === 'en' || slug[0] === 'zh'))

  const page = await DocsPage({
    ...options,
    params: resolved,
    onNotFound: notFound,
    onRedirect: redirect,
  })

  if (!isHome) return page

  const locale = slug[0] === 'zh' ? 'zh' : 'en'

  return (
    <>
      {page}
      <HomeFeaturesGrid locale={locale} />
      <SiteFooter locale={locale} />
    </>
  )
}

export default DocsRoutePage
