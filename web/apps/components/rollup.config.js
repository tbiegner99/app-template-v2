import resolve from '@rollup/plugin-node-resolve';
import commonjs from '@rollup/plugin-commonjs';
import typescript from '@rollup/plugin-typescript';
import postcss from 'rollup-plugin-postcss';
import postcssUrl from 'postcss-url';
import url from '@rollup/plugin-url';

export default {
  input: 'src/index.ts',
  output: [
    // {
    //   file: "dist/index.js",
    //   format: "cjs",
    //   sourcemap: true,
    //   exports: "named",
    // },
    {
      format: 'esm',
      sourcemap: true,
      preserveModules: true,
      dir: 'dist',
    },
  ],
  external: [
    'react',
    'react-dom',
    'react/jsx-runtime',
    'react/jsx-dev-runtime',
    'react-dom/client',
  ],
  plugins: [
    resolve(),
    commonjs(),
    postcss({ extract: 'style.css', plugins: [postcssUrl({ url: 'inline' })] }),
    // Inline images up to 40KB as data URIs. A copied file is referenced by a relative
    // './assets/<hash>.png' string, which a consuming app's bundler doesn't treat as an asset,
    // so the browser resolved it against the current page and the image 404'd.
    url({ include: ['**/*.png', '**/*.svg'], limit: 40 * 1024, destDir: 'dist/assets', publicPath: './assets/' }),
    typescript({ tsconfig: './tsconfig.json' }),
  ],
};
