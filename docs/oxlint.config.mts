import preset from '@bassist/lint/oxlint' with { type: 'json' }

export default {
  ...preset,
  ignorePatterns: ['.next/**', '.blackwork/**', 'out/**', 'next-env.d.ts'],
  overrides: [
    {
      files: ['src/app/**/page.tsx', 'src/app/layout.tsx'],
      rules: {
        'typescript/prefer-readonly-parameter-types': [
          'warn',
          {
            allow: [
              { from: 'lib', name: 'Promise' },
              { from: 'package', package: 'react', name: 'ReactNode' },
            ],
          },
        ],
      },
    },
  ],
}
