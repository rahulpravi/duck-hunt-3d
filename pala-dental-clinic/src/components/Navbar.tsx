"use client";

import React, { useState } from "react";
import { CalendarCheck, Clock, MapPin, Menu, Phone, X } from "lucide-react";
import { CLINIC_INFO } from "@/data/clinic";
import { useBooking } from "./BookingContext";
import { ClinicLogo } from "./ClinicMark";

const NAV_LINKS = [
  { href: "#about", label: "About Dr. Jaya" },
  { href: "#treatments", label: "Treatments" },
  { href: "#nri-care", label: "NRI Care" },
  { href: "#process", label: "How It Works" },
  { href: "#testimonials", label: "Reviews" },
  { href: "#faq", label: "FAQ" },
  { href: "#location", label: "Location" },
];

export function Navbar() {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { openBooking } = useBooking();

  return (
    <header className="sticky top-0 z-40 w-full bg-white/95 backdrop-blur-md">
      {/* Desktop Top Utility Bar */}
      <div className="hidden border-b border-[#3F291D] bg-[#2B1B12] text-[#F5ECE4] md:block">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-4 py-2 text-xs sm:px-6 lg:px-8">
          <div className="flex flex-wrap items-center gap-x-5 gap-y-1">
            <a
              href={CLINIC_INFO.phoneHref}
              className="inline-flex items-center gap-1.5 font-medium text-white transition hover:text-[#E6C79C]"
            >
              <Phone className="h-3.5 w-3.5 text-[#C69249]" aria-hidden="true" />
              <span>{CLINIC_INFO.phoneDisplay}</span>
            </a>
            <span className="inline-flex items-center gap-1.5 text-[#EFE4DA]">
              <Clock className="h-3.5 w-3.5 text-[#C69249]" aria-hidden="true" />
              <span>{CLINIC_INFO.hoursCompact}</span>
            </span>
            <a
              href="#location"
              className="inline-flex items-center gap-1.5 text-[#EFE4DA] transition hover:text-white"
            >
              <MapPin className="h-3.5 w-3.5 text-[#C69249]" aria-hidden="true" />
              <span>{CLINIC_INFO.address.shortLabel}</span>
            </a>
          </div>
          <div className="hidden items-center gap-2 text-[#E6C79C] lg:flex">
            <span>ISO 9001:2015 Certified</span>
            <span aria-hidden="true">•</span>
            <span>Wheelchair Accessible &amp; Ample Parking</span>
          </div>
        </div>
      </div>

      {/* Main Sticky Navigation Bar */}
      <div className="border-b border-[#EADFD5]">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 sm:h-18 sm:px-6 lg:px-8">
          <a
            href="#top"
            className="shrink-0 rounded-lg focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#8C4A1C]"
            aria-label="Porunnolil Pala Dental Clinic & Implants Home"
          >
            <ClinicLogo />
          </a>

          <nav
            aria-label="Primary navigation"
            className="hidden items-center gap-1 lg:flex"
          >
            {NAV_LINKS.map((link) => (
              <a
                key={link.href}
                href={link.href}
                className="rounded-lg px-3 py-2 text-sm font-medium text-[#3D291E] transition hover:bg-[#FAF7F4] hover:text-[#8C4A1C]"
              >
                {link.label}
              </a>
            ))}
          </nav>

          <div className="flex items-center gap-2.5">
            <a
              href={CLINIC_INFO.phoneHref}
              className="hidden min-h-[40px] items-center gap-1.5 rounded-xl border border-[#DECFC2] bg-[#FAF7F4] px-3.5 py-2 text-xs font-semibold text-[#2B1B12] transition hover:border-[#8C4A1C] sm:inline-flex xl:text-sm"
            >
              <Phone className="h-3.5 w-3.5 text-[#8C4A1C]" aria-hidden="true" />
              <span>Call Clinic</span>
            </a>

            <button
              type="button"
              onClick={() => openBooking()}
              className="hidden min-h-[42px] items-center gap-2 rounded-xl bg-[#8C4A1C] px-4 py-2 text-sm font-semibold text-white shadow-xs transition hover:bg-[#733B14] sm:inline-flex"
            >
              <CalendarCheck className="h-4 w-4" aria-hidden="true" />
              <span>Book Appointment</span>
            </button>

            <button
              type="button"
              onClick={() => setMobileMenuOpen((prev) => !prev)}
              aria-expanded={mobileMenuOpen}
              aria-controls="mobile-navigation-drawer"
              aria-label={
                mobileMenuOpen
                  ? "Close navigation menu"
                  : "Open navigation menu"
              }
              className="inline-flex h-11 w-11 items-center justify-center rounded-xl border border-[#DECFC2] bg-[#FAF7F4] text-[#2B1B12] transition hover:bg-[#F2EAE2] lg:hidden"
            >
              {mobileMenuOpen ? (
                <X className="h-5 w-5" aria-hidden="true" />
              ) : (
                <Menu className="h-5 w-5" aria-hidden="true" />
              )}
            </button>
          </div>
        </div>

        {/* Single Clean Mobile Drawer */}
        {mobileMenuOpen ? (
          <div
            id="mobile-navigation-drawer"
            className="border-t border-[#EADFD5] bg-white px-4 py-4 shadow-lg lg:hidden"
          >
            <nav
              aria-label="Mobile navigation"
              className="flex flex-col space-y-1"
            >
              {NAV_LINKS.map((link) => (
                <a
                  key={link.href}
                  href={link.href}
                  onClick={() => setMobileMenuOpen(false)}
                  className="flex min-h-[44px] items-center rounded-xl px-3.5 py-2.5 text-base font-medium text-[#2B1B12] transition hover:bg-[#FAF7F4] hover:text-[#8C4A1C]"
                >
                  {link.label}
                </a>
              ))}
            </nav>

            <div className="mt-4 space-y-2.5 border-t border-[#EADFD5] pt-4 text-xs text-[#574338]">
              <p className="flex items-center gap-2 font-medium text-[#2B1B12]">
                <Clock className="h-4 w-4 text-[#8C4A1C]" aria-hidden="true" />
                {CLINIC_INFO.hoursDisplay}
              </p>
              <p className="flex items-center gap-2">
                <MapPin className="h-4 w-4 text-[#8C4A1C]" aria-hidden="true" />
                {CLINIC_INFO.address.building}, {CLINIC_INFO.address.shortLabel}
              </p>
              <div className="grid grid-cols-2 gap-2.5 pt-1">
                <a
                  href={CLINIC_INFO.phoneHref}
                  className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-xl border border-[#8C4A1C] bg-white px-3 py-2 text-sm font-semibold text-[#8C4A1C]"
                >
                  <Phone className="h-4 w-4" aria-hidden="true" />
                  Call Now
                </a>
                <button
                  type="button"
                  onClick={() => {
                    setMobileMenuOpen(false);
                    openBooking();
                  }}
                  className="inline-flex min-h-[44px] items-center justify-center gap-2 rounded-xl bg-[#8C4A1C] px-3 py-2 text-sm font-semibold text-white"
                >
                  Book Slot
                </button>
              </div>
            </div>
          </div>
        ) : null}
      </div>
    </header>
  );
}
