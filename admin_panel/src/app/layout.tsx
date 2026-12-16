import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'Exam Sathi Admin — West Bengal Govt Exam Portal',
  description: 'Admin Studio, AI Bilingual MCQ Generator & GitHub Release Manager',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="antialiased">{children}</body>
    </html>
  );
}
