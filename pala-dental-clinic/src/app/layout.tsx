import type { Metadata, Viewport } from "next";
import localFont from "next/font/local";
import { CLINIC_INFO } from "@/data/clinic";
import { getClinicJsonLd } from "@/lib/schemas";
import "./globals.css";

const plusJakartaSans = localFont({
  src: "./fonts/plus-jakarta-sans-latin-wght-normal.woff2",
  weight: "200 800",
  variable: "--font-jakarta",
  display: "swap",
});

const inter = localFont({
  src: "./fonts/inter-latin-wght-normal.woff2",
  weight: "100 900",
  variable: "--font-inter",
  display: "swap",
});

const META_TITLE =
  "Pala Dental Clinic & Implants | Best Dentist in Pala, Kottayam";
const META_DESCRIPTION =
  "ISO 9001:2015 certified dental clinic in Pala, Kottayam led by Dr. Jaya Mariam Samuel (MDS). Pain-free root canal, dental implants, clear aligners & NRI dental care. Call +91 8078353535.";

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#8C4A1C",
};

export const metadata: Metadata = {
  metadataBase: new URL(CLINIC_INFO.canonicalUrl),
  title: META_TITLE,
  description: META_DESCRIPTION,
  keywords: [
    "Pala Dental Clinic",
    "Porunnolil Pala Dental Clinic & Implants",
    "Best Dentist in Pala",
    "Dr. Jaya Mariam Samuel",
    "Dental Implants Pala Kottayam",
    "Pain-free Root Canal Pala",
    "Clear Aligners Invisalign Pala",
    "NRI Dental Care Kerala",
  ],
  alternates: {
    canonical: "https://paladentalclinic.com/",
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      "max-image-preview": "large",
      "max-snippet": -1,
    },
  },
  openGraph: {
    title: META_TITLE,
    description: META_DESCRIPTION,
    type: "website",
    locale: "en_IN",
    url: "https://paladentalclinic.com/",
    siteName: CLINIC_INFO.brandFull,
    images: [
      {
        url: "https://paladentalclinic.com/og-image.png",
        width: 1200,
        height: 630,
        alt: "Porunnolil Pala Dental Clinic & Implants — International-Standard Dental Care in Pala, Kottayam",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: META_TITLE,
    description: META_DESCRIPTION,
    images: ["https://paladentalclinic.com/og-image.png"],
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  const jsonLd = getClinicJsonLd();

  return (
    <html
      lang="en-IN"
      className={`${plusJakartaSans.variable} ${inter.variable}`}
    >
      <body className="min-h-screen bg-white text-[#2B1B12] antialiased selection:bg-[#8C4A1C] selection:text-white">
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(jsonLd) }}
        />
        {children}
      </body>
    </html>
  );
}
