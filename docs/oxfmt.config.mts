import preset from '@bassist/lint/oxfmt' with { type: 'json' }

export default {
  ...preset,
  ignorePatterns: ['.next/**', '.blackwork/**', 'out/**', 'next-env.d.ts'],
}
