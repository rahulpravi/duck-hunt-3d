import { CheckCircle2, Globe2, MapPin, UserRound } from "lucide-react";
import { CLINIC_INFO, DOCTOR_PROFILE } from "@/data/clinic";
import { BookingTriggerButton } from "./BookingTriggerButton";

export function AboutDoctorSection() {
  return (
    <section
      id="about"
      aria-labelledby="about-doctor-heading"
      className="border-y border-[#EADFD5] bg-[#FAF7F4] py-16 sm:py-20 lg:py-24"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 items-center gap-10 lg:grid-cols-12 lg:gap-14">
          {/* Left Column: Clearly Marked Official Portrait Slot */}
          <div className="lg:col-span-5">
            <div className="relative mx-auto max-w-md overflow-hidden rounded-3xl border border-[#DECFC2] bg-white p-4 shadow-md shadow-[#2B1B12]/5">
              <div
                role="img"
                aria-label="Official portrait frame reserved for Dr. Jaya Mariam Samuel (BDS, MDS, MICOI)"
                className="relative flex aspect-[4/5] flex-col items-center justify-center rounded-2xl border-2 border-dashed border-[#C69249]/70 bg-gradient-to-b from-[#FAF7F4] to-[#F3ECE4] p-6 text-center"
              >
                <div className="flex h-24 w-24 items-center justify-center rounded-full border border-[#C69249]/50 bg-white shadow-sm">
                  <UserRound
                    className="h-12 w-12 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                </div>
                <span className="mt-5 inline-flex items-center rounded-full bg-[#EBF5F2] px-3 py-1 text-xs font-semibold text-[#135D54]">
                  Official Portrait Slot
                </span>
                <p className="mt-3 font-display text-lg font-bold text-[#2B1B12]">
                  {DOCTOR_PROFILE.name}
                </p>
                <p className="text-sm font-semibold text-[#8C4A1C]">
                  {DOCTOR_PROFILE.credentials}
                </p>
                <p className="mt-2 max-w-[240px] text-xs leading-relaxed text-[#574338]">
                  Ready for Dr. Jaya Mariam Samuel&apos;s verified clinic portrait
                  at Porunnolil Pala Dental Clinic &amp; Implants.
                </p>
              </div>

              <div className="mt-4 flex flex-wrap items-center justify-between gap-2 px-1 text-xs text-[#574338]">
                <span className="inline-flex items-center gap-1.5 font-semibold text-[#2B1B12]">
                  <MapPin className="h-3.5 w-3.5 text-[#8C4A1C]" aria-hidden="true" />
                  {CLINIC_INFO.address.shortLabel}
                </span>
                <span className="rounded-md bg-[#FAF7F4] px-2.5 py-1 font-medium text-[#733B14]">
                  {CLINIC_INFO.hoursCompact}
                </span>
              </div>
            </div>
          </div>

          {/* Right Column: Doctor Biography & Global Exposure */}
          <div className="lg:col-span-7">
            <p className="text-xs font-bold tracking-widest text-[#8C4A1C] uppercase">
              Lead Specialist &amp; Founder
            </p>
            <h2
              id="about-doctor-heading"
              className="mt-2 font-display text-2xl font-bold tracking-tight text-[#2B1B12] sm:text-4xl"
            >
              Meet {DOCTOR_PROFILE.name} ({DOCTOR_PROFILE.credentials})
            </h2>

            {/* Global Exposure Pills */}
            <div className="mt-4 flex flex-wrap items-center gap-2">
              <span className="inline-flex items-center gap-1.5 text-xs font-semibold text-[#574338]">
                <Globe2 className="h-4 w-4 text-[#8C4A1C]" aria-hidden="true" />
                Observed Global Dental Practices:
              </span>
              {DOCTOR_PROFILE.regions.map((region) => (
                <span
                  key={region}
                  className="rounded-full border border-[#DECFC2] bg-white px-3 py-1 text-xs font-semibold text-[#2B1B12]"
                >
                  {region}
                </span>
              ))}
            </div>

            <p className="mt-5 text-base leading-relaxed text-[#574338]">
              {DOCTOR_PROFILE.summary}
            </p>
            <p className="mt-3.5 text-base leading-relaxed text-[#574338]">
              {DOCTOR_PROFILE.story}
            </p>

            <ul className="mt-6 grid grid-cols-1 gap-3 sm:grid-cols-2">
              {DOCTOR_PROFILE.highlights.map((item) => (
                <li
                  key={item}
                  className="flex items-start gap-2.5 rounded-xl border border-[#EADFD5] bg-white p-3.5 text-sm font-medium text-[#2B1B12]"
                >
                  <CheckCircle2
                    className="mt-0.5 h-4 w-4 shrink-0 text-[#135D54]"
                    aria-hidden="true"
                  />
                  <span>{item}</span>
                </li>
              ))}
            </ul>

            <div className="mt-7 flex flex-wrap items-center gap-4">
              <BookingTriggerButton className="inline-flex min-h-[46px] items-center justify-center rounded-xl bg-[#8C4A1C] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#733B14]">
                Schedule with Dr. Jaya
              </BookingTriggerButton>
              <p className="text-xs font-medium text-[#574338] sm:text-sm">
                Accessibility: Ample parking, AC lounge &amp; wheelchair access
                for elderly patients.
              </p>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
