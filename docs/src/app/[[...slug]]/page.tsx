import {
  DocsPage,
  type DocsRouteParams,
  generateMetadata as generateDocsMetadata,
  generateStaticParams as generateDocsStaticParams,
} from '@blackwork/docs'
import { notFound, redirect } from 'next/navigation'
import { docsConfig } from '../../../docs.config'
import { SiteFooter } from '../../components/site-footer'

type PageProps = Readonly<{ params: Promise<DocsRouteParams> }>

export const dynamicParams = false

const options = { config: docsConfig, rootDir: '.' }

export const generateStaticParams = async () => {
  const routes = await generateDocsStaticParams(options)
  return routes.map(({ slug }: { readonly slug?: readonly string[] }) => ({
    slug: slug ?? [],
  }))
}

export const generateMetadata = ({ params }: PageProps) =>
  generateDocsMetadata({ ...options, params })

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

  return (
    <>
      {page}
      <SiteFooter locale={slug[0] === 'zh' ? 'zh' : 'en'} />
    </>
  )
}

export default DocsRoutePage
