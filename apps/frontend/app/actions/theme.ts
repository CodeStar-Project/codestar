"use server";

/**
 * Non-httpOnly so the inline <ThemeScript> can read the cookie.
 */

import { cookies } from "next/headers";
import { revalidatePath } from "next/cache";

import { THEME_COOKIE, isTheme } from "@/lib/theme";

export async function setThemeAction(value: string) {
  if (!isTheme(value)) return;
  const cookieStore = await cookies();
  cookieStore.set(THEME_COOKIE, value, {
    path: "/",
    maxAge: 60 * 60 * 24 * 365,
    sameSite: "lax",
    httpOnly: false,
  });
  revalidatePath("/", "layout");
}
