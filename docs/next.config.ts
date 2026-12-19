import { withBlackworkDocs } from '@blackwork/docs/next'

export default withBlackworkDocs()({
  images: { unoptimized: true },
  output: 'export',
  trailingSlash: true,
  transpilePackages: ['blackwork'],
})
