import Image from "next/image";
import {
  Accessibility,
  ArrowRight,
  Car,
  Globe,
  MessageCircle,
  Plane,
  ShieldCheck,
  UserRound,
} from "lucide-react";
import { CLINIC_INFO, DOCTOR_PROFILE } from "@/data/clinic";
import { BookingTriggerButton } from "./BookingTriggerButton";
import { IsoTrustPill } from "./ClinicMark";

const HERO_STATS = [
  {
    icon: ShieldCheck,
    title: "ISO 9001:2015",
    subtitle: "Certified Sterilization",
  },
  {
    icon: Accessibility,
    title: "Wheelchair Friendly",
    subtitle: "Senior-Accessible Clinic",
  },
  {
    icon: Car,
    title: "Ample Parking",
    subtitle: "Air-Conditioned Lounge",
  },
  {
    icon: Plane,
    title: "NRI Fast-Track",
    subtitle: "Short-Visit Implants",
  },
] as const;

export function HeroSection() {
  const whatsappUrl = `${CLINIC_INFO.whatsappBaseUrl}?text=${encodeURIComponent(
    "Hello Dr. Jaya Mariam Samuel & Team, I would like a dental consultation at Porunnolil Pala Dental Clinic & Implants."
  )}`;

  return (
    <section
      id="top"
      aria-labelledby="hero-heading"
      className="relative overflow-hidden bg-gradient-to-b from-[#FAF7F4] via-white to-white pt-8 pb-14 sm:pt-12 sm:pb-20 lg:pt-16 lg:pb-24"
    >
      <div
        aria-hidden="true"
        className="pointer-events-none absolute -top-24 right-0 h-80 w-80 rounded-full bg-[#C69249]/10 blur-3xl"
      />
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 items-center gap-10 lg:grid-cols-12 lg:gap-12">
          {/* Hero Content Column (Immediate SSR LCP paint, zero opacity delay) */}
          <div className="lg:col-span-7">
            <IsoTrustPill />

            <h1
              id="hero-heading"
              className="mt-5 font-display text-3xl font-extrabold tracking-tight text-[#2B1B12] sm:text-5xl sm:leading-[1.12] lg:text-[3.25rem]"
            >
              International-Standard Dental Care &amp; Implants in Pala
            </h1>

            <p className="mt-4 max-w-2xl text-base leading-relaxed text-[#574338] sm:mt-5 sm:text-lg">
              Led by{" "}
              <strong className="font-semibold text-[#2B1B12]">
                {DOCTOR_PROFILE.name} ({DOCTOR_PROFILE.credentials})
              </strong>
              —bringing clinical standards observed across the USA, South
              America, Europe, Australia, and Singapore to{" "}
              <span className="font-medium text-[#2B1B12]">
                Puthenpallikunnu, Pala
              </span>
              . Calm, pain-free treatments with transparent care for families
              and visiting NRIs.
            </p>

            {/* Primary & Secondary CTAs */}
            <div className="mt-7 flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-center">
              <BookingTriggerButton className="inline-flex min-h-[50px] items-center justify-center gap-2 rounded-xl bg-[#8C4A1C] px-6 py-3.5 text-sm font-semibold text-white shadow-sm transition hover:bg-[#733B14] sm:text-base">
                <span>Book Appointment</span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </BookingTriggerButton>

              <a
                href={whatsappUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex min-h-[50px] items-center justify-center gap-2 rounded-xl border border-[#135D54] bg-[#EBF5F2] px-6 py-3.5 text-sm font-semibold text-[#135D54] transition hover:bg-[#DCF0EA] sm:text-base"
              >
                <MessageCircle className="h-4 w-4" aria-hidden="true" />
                <span>WhatsApp Consultation</span>
              </a>
            </div>

            {/* Quick Clinic Trust Stats */}
            <dl className="mt-8 grid grid-cols-2 gap-3 sm:mt-10 sm:grid-cols-4">
              {HERO_STATS.map((stat) => {
                const Icon = stat.icon;
                return (
                  <div
                    key={stat.title}
                    className="rounded-2xl border border-[#EADFD5] bg-[#FAF7F4]/90 p-3.5"
                  >
                    <div className="flex items-center gap-2">
                      <Icon
                        className="h-4 w-4 shrink-0 text-[#8C4A1C]"
                        aria-hidden="true"
                      />
                      <dt className="text-xs font-bold text-[#2B1B12] sm:text-[13px]">
                        {stat.title}
                      </dt>
                    </div>
                    <dd className="mt-1 text-xs text-[#574338]">
                      {stat.subtitle}
                    </dd>
                  </div>
                );
              })}
            </dl>
          </div>

          {/* Hero Visual Column */}
          <div className="lg:col-span-5">
            <div className="relative overflow-hidden rounded-3xl border border-[#DECFC2] bg-[#FAF7F4] p-2.5 shadow-xl shadow-[#2B1B12]/8">
              <div className="relative aspect-[4/3] overflow-hidden rounded-2xl bg-[#EFE7DF]">
                <Image
                  src="/images/hero-clinic.webp"
                  alt="Modern sunlit dental treatment suite at Porunnolil Pala Dental Clinic & Implants in Pala, Kottayam"
                  width={1200}
                  height={900}
                  priority
                  fetchPriority="high"
                  sizes="(max-width: 1024px) 100vw, 480px"
                  className="h-full w-full object-cover"
                />
              </div>

              {/* Lead Doctor Card & Clearly Marked Portrait Slot */}
              <div className="mt-3 flex items-center gap-3.5 rounded-2xl border border-[#EADFD5] bg-white p-3.5">
                <div
                  className="flex h-14 w-14 shrink-0 flex-col items-center justify-center rounded-xl border border-dashed border-[#8C4A1C]/50 bg-[#FAF7F4] text-center"
                  role="img"
                  aria-label="Reserved portrait slot for Dr. Jaya Mariam Samuel's photograph"
                >
                  <UserRound
                    className="h-5 w-5 text-[#8C4A1C]"
                    aria-hidden="true"
                  />
                  <span className="mt-0.5 text-[9px] font-bold tracking-wider text-[#733B14] uppercase">
                    Dr. Photo
                  </span>
                </div>
                <div className="min-w-0 flex-1">
                  <p className="truncate font-display text-sm font-bold text-[#2B1B12]">
                    {DOCTOR_PROFILE.name}
                  </p>
                  <p className="text-xs font-semibold text-[#8C4A1C]">
                    {DOCTOR_PROFILE.credentials} • Chief Dental Surgeon
                  </p>
                  <p className="mt-0.5 flex items-center gap-1 text-[11px] text-[#574338]">
                    <Globe
                      className="h-3 w-3 shrink-0 text-[#135D54]"
                      aria-hidden="true"
                    />
                    <span className="truncate">
                      Global exposure: USA, Europe, Australia, Singapore
                    </span>
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
