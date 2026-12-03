/**
 * Inline blocking script: when the theme cookie is "system" the server cannot
 * know the OS preference, so this reads `matchMedia` before the first paint to
 * avoid a flash of the wrong theme.
 */

import { THEME_COOKIE } from "@/lib/theme";

export function ThemeScript() {
  const js = `(function(){try{var m=document.cookie.match(/(?:^|; )${THEME_COOKIE}=([^;]+)/);var v=m?decodeURIComponent(m[1]):null;if(v==="system"||!v&&false){var d=window.matchMedia("(prefers-color-scheme: dark)").matches;document.documentElement.dataset.theme=d?"dark":"light";}}catch(e){}})();`;
  return <script dangerouslySetInnerHTML={{ __html: js }} />;
}
