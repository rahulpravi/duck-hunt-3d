import { AboutDoctorSection } from "@/components/AboutDoctorSection";
import { AppointmentSection } from "@/components/AppointmentSection";
import { BookingProvider } from "@/components/BookingContext";
import { FaqSection } from "@/components/FaqSection";
import { HeroSection } from "@/components/HeroSection";
import { LocationFooter } from "@/components/LocationFooter";
import { MobileBottomBar } from "@/components/MobileBottomBar";
import { Navbar } from "@/components/Navbar";
import { NriBannerSection } from "@/components/NriBannerSection";
import { ProcessSection } from "@/components/ProcessSection";
import { TestimonialsSection } from "@/components/TestimonialsSection";
import { TreatmentsSection } from "@/components/TreatmentsSection";

export default function HomePage() {
  return (
    <BookingProvider>
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:rounded-xl focus:bg-[#2B1B12] focus:px-4 focus:py-2.5 focus:text-sm focus:font-semibold focus:text-white focus:shadow-lg"
      >
        Skip to main content
      </a>

      <Navbar />

      <main id="main-content">
        <HeroSection />
        <AboutDoctorSection />
        <TreatmentsSection />
        <NriBannerSection />
        <ProcessSection />
        <TestimonialsSection />
        <FaqSection />
        <AppointmentSection />
      </main>

      <LocationFooter />
      <MobileBottomBar />
    </BookingProvider>
  );
}
