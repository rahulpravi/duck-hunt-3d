import { ArrowRight, CheckCircle2, MessageCircle, Plane } from "lucide-react";
import { CLINIC_INFO } from "@/data/clinic";
import { BookingTriggerButton } from "./BookingTriggerButton";

const NRI_BENEFITS = [
  "Pre-arrival WhatsApp case review & X-ray planning before you fly",
  "Fast-track dental implant & ceramic crown schedules for 1–3 week trips",
  "Sterilization & materials matching USA, Europe, Australia & Singapore",
  "Transparent treatment estimates at accessible Indian dental pricing",
] as const;

export function NriBannerSection() {
  const nriWhatsappHref = `${CLINIC_INFO.whatsappBaseUrl}?text=${encodeURIComponent(
    "Hello Dr. Jaya Mariam Samuel, I am an NRI visiting Kerala and would like to plan fast-track dental treatment during my trip."
  )}`;

  return (
    <section
      id="nri-care"
      aria-labelledby="nri-heading"
      className="bg-white py-10 sm:py-14"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="relative overflow-hidden rounded-3xl border border-[#C69249]/40 bg-[#2B1B12] px-6 py-10 text-white shadow-xl sm:px-10 sm:py-12 lg:px-14 lg:py-14">
          <div
            aria-hidden="true"
            className="pointer-events-none absolute -top-24 -right-24 h-72 w-72 rounded-full bg-[#C69249]/15 blur-3xl"
          />
          <div className="relative grid grid-cols-1 items-center gap-8 lg:grid-cols-12">
            <div className="lg:col-span-7">
              <span className="inline-flex items-center gap-2 rounded-full border border-[#C69249]/45 bg-[#3D261A] px-3.5 py-1 text-xs font-semibold tracking-wide text-[#F3D7AD]">
                <Plane className="h-3.5 w-3.5 text-[#C69249]" aria-hidden="true" />
                NRI &amp; Dental Tourism Fast-Track Care
              </span>

              <h2
                id="nri-heading"
                className="mt-4 font-display text-2xl font-bold tracking-tight text-white sm:text-3xl lg:text-4xl"
              >
                Visiting Kerala on a Short Trip? Complete Your Dental Care in Pala
              </h2>

              <p className="mt-3.5 max-w-2xl text-sm leading-relaxed text-[#EFE4DA] sm:text-base">
                Patients traveling from the USA, UK, Europe, the Middle East,
                Australia, and Singapore choose Porunnolil Pala Dental Clinic
                &amp; Implants for international-grade care without multi-month
                waiting lists or overseas costs.
              </p>

              <div className="mt-6 flex flex-col gap-3 sm:flex-row sm:items-center">
                <BookingTriggerButton
                  serviceName="NRI Fast-Track Dental Plan"
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-xl bg-[#C69249] px-6 py-3 text-sm font-bold text-[#2B1B12] transition hover:bg-[#D4A45E]"
                >
                  <span>Plan NRI Fast-Track Visit</span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </BookingTriggerButton>

                <a
                  href={nriWhatsappHref}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-[48px] items-center justify-center gap-2 rounded-xl border border-[#C69249]/60 bg-[#3B2519] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#4A3022]"
                >
                  <MessageCircle className="h-4 w-4 text-[#C69249]" aria-hidden="true" />
                  <span>Share Travel Dates on WhatsApp</span>
                </a>
              </div>
            </div>

            <div className="lg:col-span-5">
              <ul className="space-y-3 rounded-2xl border border-[#4D3425] bg-[#362217]/90 p-5 sm:p-6">
                {NRI_BENEFITS.map((benefit) => (
                  <li
                    key={benefit}
                    className="flex items-start gap-3 text-sm leading-relaxed text-[#F7EFE8]"
                  >
                    <CheckCircle2
                      className="mt-0.5 h-4 w-4 shrink-0 text-[#C69249]"
                      aria-hidden="true"
                    />
                    <span>{benefit}</span>
                  </li>
                ))}
              </ul>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
