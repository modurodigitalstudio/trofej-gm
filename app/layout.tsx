import type { Metadata } from "next";
import "./globals.css";
export const metadata:Metadata={title:"Trofej Gornjeg Milanovca 2026",description:"Zvanični sajt Trofeja Gornjeg Milanovca 2026 — ekipe, grupe, raspored, rezultati i završnica."};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="sr"><body>{children}</body></html>}
