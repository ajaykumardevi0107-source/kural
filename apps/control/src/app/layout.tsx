import type { Metadata } from "next";
import { Geist, Noto_Sans_Tamil } from "next/font/google";
import "./globals.css";

const geist = Geist({ subsets: ["latin"], variable: "--font-geist" });
const notoTamil = Noto_Sans_Tamil({ subsets: ["tamil"], variable: "--font-noto-tamil" });

export const metadata: Metadata = {
  title: "KURAL Control — Eagle Eye Operations Dashboard",
  description: "Supervisor operations dashboard, pending approvals, and full AI action audit trail.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${geist.variable} ${notoTamil.variable}`}>
      <body className="min-h-screen bg-[#FAFAFA] font-sans text-zinc-900 antialiased">
        {children}
      </body>
    </html>
  );
}
