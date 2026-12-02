import { Outfit, Instrument_Serif } from "next/font/google";

// Declared once and imported by the root layout and global-error, so each
// font is downloaded and self-hosted a single time (next/font hosts one
// instance per loader call).

export const outfit = Outfit({
  variable: "--font-outfit",
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700", "800", "900"],
  display: "swap",
});

export const instrumentSerif = Instrument_Serif({
  variable: "--font-instrument-serif",
  subsets: ["latin"],
  weight: ["400"],
  style: ["normal", "italic"],
  display: "swap",
});
